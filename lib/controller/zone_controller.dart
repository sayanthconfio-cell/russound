import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../model/controler_config.dart';
import '../services/rio_client.dart';
import '../services/rio_protocol.dart';

class ZoneController extends ChangeNotifier {
  ControllerConfig? controllerConfig;
  late RioClient rioClient;
  bool connecting = false;
  bool connected = false;
  String statusMessage = '';

  final Map<int, ZoneModel> zones = {};
  final List<SourceModel> sources = [];
  final Map<int, SourceInfo> sourceInfo = {};

  StreamController<void> stateChangeController = StreamController.broadcast();

  ZoneController() {
    _loadSampleConfig();
  }

  Future<void> _loadSampleConfig() async {
    final s = await rootBundle.loadString('assets/sample_config.json');
    final j = jsonDecode(s);
    if (j['controllers'] != null && j['controllers'].isNotEmpty) {
      controllerConfig = ControllerConfig.fromJson(j['controllers'][0]);
      for (var z in controllerConfig!.zones) {
        zones[z.id] = z;
      }
      for (var src in controllerConfig!.sources) {
        sources.add(src);
      }
      notifyListeners();
    }
  }

  Future<void> connect(String ip, int port) async {
    if (connecting) return;
    connecting = true;
    statusMessage = 'Connecting...';
    notifyListeners();
    
    rioClient = RioClient(ip: ip, port: port);
    rioClient.onMessage = _onRawMessage;
    rioClient.onError = (e) {
      statusMessage = 'Error: $e';
      notifyListeners();
    };
    rioClient.onDisconnected = () {
      connected = false;
      statusMessage = 'Disconnected';
      notifyListeners();
    };

    try {
      await rioClient.connect();
      connected = true;
      statusMessage = 'Connected to $ip:$port';
      notifyListeners();
      
      // Request initial status for all zones
      _requestAllZoneStatus();
    } catch (e) {
      connected = false;
      statusMessage = 'Failed to connect: $e';
      notifyListeners();
    } finally {
      connecting = false;
      notifyListeners();
    }
  }

  Future<void> disconnect() async {
    try {
      await rioClient.disconnect();
    } catch (_) {}
    connected = false;
    statusMessage = 'Disconnected';
    notifyListeners();
  }

  void _requestAllZoneStatus() {
    if (controllerConfig == null) return;
    
    // Send WATCH command for each zone to get status
    for (var zone in zones.values) {
      final cmd = encodeWatchZone(controllerConfig!.id, zone.id);
      rioClient.sendBytes(cmd).catchError((e) {
        debugPrint('Error requesting status for zone ${zone.id}: $e');
      });
    }
  }

  void _onRawMessage(Uint8List raw) {
    final msgs = parseMessages(raw);
    for (final m in msgs) {
      switch (m['type']) {
        case 'zone_status':
          _handleZoneStatus(m);
          break;
        case 'source_info':
          _handleSourceInfo(m);
          break;
        case 'success':
          debugPrint('Command success: ${m['message']}');
          break;
        case 'error':
          debugPrint('Command error: ${m['message']}');
          break;
        default:
          debugPrint('Raw message: ${m['text']}');
      }
    }
    notifyListeners();
  }

  void _handleZoneStatus(Map<String, dynamic> status) {
    final zoneId = status['zoneId'] as int;
    final property = status['property'] as String;
    final value = status['value'] as String;
    final zone = zones[zoneId];

    if (zone != null) {
      switch (property) {
        case 'status':
          zone.isOn = value == 'ON';
          break;
        case 'volume':
          zone.volume = int.tryParse(value) ?? zone.volume;
          break;
        case 'currentSource':
          zone.currentSource = int.tryParse(value);
          break;
        case 'bass':
          zone.bass = int.tryParse(value) ?? zone.bass;
          break;
        case 'treble':
          zone.treble = int.tryParse(value) ?? zone.treble;
          break;
        case 'balance':
          zone.balance = int.tryParse(value) ?? zone.balance;
          break;
        case 'loudness':
          zone.loudness = value == 'ON';
          break;
      }
      stateChangeController.add(null);
    }
  }

  void _handleSourceInfo(Map<String, dynamic> info) {
    final sourceId = info['sourceId'] as int;
    final property = info['property'] as String;
    final value = info['value'] as String;

    if (!sourceInfo.containsKey(sourceId)) {
      sourceInfo[sourceId] = SourceInfo();
    }

    switch (property) {
      case 'artistName':
        sourceInfo[sourceId]!.artistName = value;
        break;
      case 'albumName':
        sourceInfo[sourceId]!.albumName = value;
        break;
      case 'songName':
        sourceInfo[sourceId]!.songName = value;
        break;
    }
  }

  // Command methods
  Future<void> setZonePower(int zoneId, bool on) async {
    if (controllerConfig == null) return;
    
    final cmd = on 
        ? encodeZonePowerOn(controllerConfig!.id, zoneId)
        : encodeZonePowerOff(controllerConfig!.id, zoneId);
    
    await rioClient.sendBytes(cmd);
    final zone = zones[zoneId];
    if (zone != null) {
      zone.isOn = on;
      notifyListeners();
    }
  }

  Future<void> setZoneSource(int zoneId, int sourceId) async {
    if (controllerConfig == null) return;
    
    final cmd = encodeSetZoneSource(controllerConfig!.id, zoneId, sourceId);
    await rioClient.sendBytes(cmd);
    final zone = zones[zoneId];
    if (zone != null) {
      zone.currentSource = sourceId;
      notifyListeners();
    }
  }

  Future<void> setVolume(int zoneId, int volume) async {
    if (controllerConfig == null) return;
    
    final v = volume.clamp(0, 100);
    final cmd = encodeSetVolume(controllerConfig!.id, zoneId, v);
    await rioClient.sendBytes(cmd);
    final zone = zones[zoneId];
    if (zone != null) {
      zone.volume = v;
      notifyListeners();
    }
  }

  // Transport controls
  Future<void> play(int zoneId) async {
    if (controllerConfig == null) return;
    final cmd = encodePlay(controllerConfig!.id, zoneId);
    await rioClient.sendBytes(cmd);
  }

  Future<void> pause(int zoneId) async {
    if (controllerConfig == null) return;
    final cmd = encodePause(controllerConfig!.id, zoneId);
    await rioClient.sendBytes(cmd);
  }

  Future<void> stop(int zoneId) async {
    if (controllerConfig == null) return;
    final cmd = encodeStop(controllerConfig!.id, zoneId);
    await rioClient.sendBytes(cmd);
  }

  Future<void> next(int zoneId) async {
    if (controllerConfig == null) return;
    final cmd = encodeNext(controllerConfig!.id, zoneId);
    await rioClient.sendBytes(cmd);
  }

  Future<void> previous(int zoneId) async {
    if (controllerConfig == null) return;
    final cmd = encodePrevious(controllerConfig!.id, zoneId);
    await rioClient.sendBytes(cmd);
  }

  Future<void> repeat(int zoneId) async {
    if (controllerConfig == null) return;
    final cmd = encodeRepeat(controllerConfig!.id, zoneId);
    await rioClient.sendBytes(cmd);
  }

  Future<void> shuffle(int zoneId) async {
    if (controllerConfig == null) return;
    final cmd = encodeShuffle(controllerConfig!.id, zoneId);
    await rioClient.sendBytes(cmd);
  }

  @override
  void dispose() {
    stateChangeController.close();
    super.dispose();
  }
}