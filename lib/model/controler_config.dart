class ControllerConfig {
  final int id;
  final String name;
  final String ip;
  final int port;
  final List<ZoneModel> zones;
  final List<SourceModel> sources;

  ControllerConfig({
    this.id = 1,
    required this.name,
    required this.ip,
    required this.port,
    required this.zones,
    required this.sources,
  });

  factory ControllerConfig.fromJson(Map<String, dynamic> j) {
    return ControllerConfig(
      id: j['id'] ?? 1,
      name: j['name'],
      ip: j['ip'],
      port: j['port'],
      zones: (j['zones'] as List).map((e) => ZoneModel.fromJson(e)).toList(),
      sources: (j['sources'] as List).map((e) => SourceModel.fromJson(e)).toList(),
    );
  }
}

class ZoneModel {
  final int id;
  final String name;
  bool isOn;
  int? currentSource;
  int volume;
  int bass;
  int treble;
  int balance;
  bool loudness;

  ZoneModel({
    required this.id,
    required this.name,
    this.isOn = false,
    this.currentSource,
    this.volume = 50,
    this.bass = 0,
    this.treble = 0,
    this.balance = 0,
    this.loudness = false,
  });

  factory ZoneModel.fromJson(Map<String, dynamic> j) {
    return ZoneModel(
      id: j['id'], 
      name: j['name']
    );
  }
}

class SourceModel {
  final int id;
  final String name;

  SourceModel({required this.id, required this.name});

  factory SourceModel.fromJson(Map<String, dynamic> j) {
    return SourceModel(id: j['id'], name: j['name']);
  }
}

class SourceInfo {
  String artistName = '';
  String albumName = '';
  String songName = '';
}