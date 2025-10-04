import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

typedef MessageHandler = void Function(Uint8List data);
typedef ErrorHandler = void Function(Object error);

class RioClient {
  final String ip;
  final int port;
  Socket? _socket;
  StreamSubscription<Uint8List>? _sub;
  MessageHandler? onMessage;
  ErrorHandler? onError;
  VoidCallback? onDisconnected;

  bool get isConnected => _socket != null;

  RioClient({required this.ip, required this.port});

  Future<void> connect() async {
    await disconnect(); // ensure fresh
    try {
      _socket = await Socket.connect(ip, port, timeout: Duration(seconds: 5));
      // Listen to raw bytes
      _sub = _socket!.cast<Uint8List>().listen((data) {
        onMessage?.call(data);
      }, onError: (err) {
        onError?.call(err);
        _handleDisconnect();
      }, onDone: () {
        _handleDisconnect();
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> disconnect() async {
    try {
      await _sub?.cancel();
    } catch (_) {}
    try {
      _socket?.destroy();
    } catch (_) {}
    _socket = null;
  }

  void _handleDisconnect() {
    _socket = null;
    onDisconnected?.call();
  }

  Future<void> sendBytes(Uint8List data) async {
    if (_socket == null) {
      throw Exception('Not connected');
    }
    _socket!.add(data);
    await _socket!.flush();
  }

  Future<void> sendString(String s) async {
    // default: send as UTF8 bytes
    await sendBytes(Uint8List.fromList(List.from(s.codeUnits)));
  }
}
