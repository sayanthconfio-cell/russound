import 'dart:typed_data';

/// Russound MBX-AMP RIO Protocol Implementation
/// Updated based on the exact command structure from Excel sheet

// Encode power on command for a zone
Uint8List encodeZonePowerOn(int controllerId, int zoneId) {
  final command = 'EVENT C[$controllerId].Z[$zoneId]!ZoneOn\n';
  return Uint8List.fromList(command.codeUnits);
}

// Encode power off command for a zone
Uint8List encodeZonePowerOff(int controllerId, int zoneId) {
  final command = 'EVENT C[$controllerId].Z[$zoneId]!ZoneOff\n';
  return Uint8List.fromList(command.codeUnits);
}

// Encode source selection command
Uint8List encodeSetZoneSource(int controllerId, int zoneId, int sourceId) {
  final command = 'EVENT C[$controllerId].Z[$zoneId]!selectSource $sourceId\n';
  return Uint8List.fromList(command.codeUnits);
}

// Encode transport controls - Fixed to match Excel exactly
Uint8List encodePlay(int controllerId, int zoneId) {
  final command = 'EVENT C[$controllerId].Z[$zoneId]!KeyRelease Play\n';
  return Uint8List.fromList(command.codeUnits);
}

Uint8List encodePause(int controllerId, int zoneId) {
  final command = 'EVENT C[$controllerId].Z[$zoneId]!KeyRelease Pause\n';
  return Uint8List.fromList(command.codeUnits);
}

Uint8List encodeStop(int controllerId, int zoneId) {
  final command = 'EVENT C[$controllerId].Z[$zoneId]!KeyRelease Stop\n';
  return Uint8List.fromList(command.codeUnits);
}

Uint8List encodeNext(int controllerId, int zoneId) {
  final command = 'EVENT C[$controllerId].Z[$zoneId]!KeyRelease Next\n';
  return Uint8List.fromList(command.codeUnits);
}

Uint8List encodePrevious(int controllerId, int zoneId) {
  final command = 'EVENT C[$controllerId].Z[$zoneId]!KeyRelease Previous\n';
  return Uint8List.fromList(command.codeUnits);
}

Uint8List encodeRepeat(int controllerId, int zoneId) {
  final command = 'EVENT C[$controllerId].Z[$zoneId]!KeyRelease Repeat\n';
  return Uint8List.fromList(command.codeUnits);
}

Uint8List encodeShuffle(int controllerId, int zoneId) {
  // Fixed typo: was "Shuffley" in Excel, but likely should be "Shuffle"
  final command = 'EVENT C[$controllerId].Z[$zoneId]!KeyRelease Shuffle\n';
  return Uint8List.fromList(command.codeUnits);
}

// Encode WATCH command to get zone status (feedback)
Uint8List encodeWatchZone(int controllerId, int zoneId) {
  final command = 'WATCH C[$controllerId].Z[$zoneId] ON\n';
  return Uint8List.fromList(command.codeUnits);
}

// Encode volume control (assuming similar structure - not in Excel but needed)
Uint8List encodeSetVolume(int controllerId, int zoneId, int volume) {
  final command = 'EVENT C[$controllerId].Z[$zoneId]!Volume $volume\n';
  return Uint8List.fromList(command.codeUnits);
}

// Parse messages from Russound controller
List<Map<String, dynamic>> parseMessages(Uint8List raw) {
  final text = String.fromCharCodes(raw);
  final lines = text.split(RegExp(r'[\r\n]+')).where((l) => l.trim().isNotEmpty);
  final out = <Map<String, dynamic>>[];

  for (final line in lines) {
    if (line.startsWith('S')) {
      // Success response
      out.add({'type': 'success', 'message': line});
    } else if (line.startsWith('N')) {
      // Notification/status update
      _parseNotification(line, out);
    } else if (line.startsWith('E')) {
      // Error response
      out.add({'type': 'error', 'message': line});
    } else {
      // Raw message
      out.add({'type': 'raw', 'text': line});
    }
  }
  return out;
}

void _parseNotification(String line, List<Map<String, dynamic>> out) {
  // Parse notification format: N C[1].Z[1].status="ON"
  final regex = RegExp(r'N C\[(\d+)\]\.Z\[(\d+)\]\.(\w+)="?([^"]*)"?');
  final match = regex.firstMatch(line);

  if (match != null) {
    final controllerId = int.parse(match.group(1)!);
    final zoneId = int.parse(match.group(2)!);
    final property = match.group(3)!;
    final value = match.group(4)!;

    out.add({
      'type': 'zone_status',
      'controllerId': controllerId,
      'zoneId': zoneId,
      'property': property,
      'value': value,
    });
  }

  // Parse source info: N S[2].artistName="The Beatles"
  final sourceRegex = RegExp(r'N S\[(\d+)\]\.(\w+)="?([^"]*)"?');
  final sourceMatch = sourceRegex.firstMatch(line);

  if (sourceMatch != null) {
    final sourceId = int.parse(sourceMatch.group(1)!);
    final property = sourceMatch.group(2)!;
    final value = sourceMatch.group(3)!;

    out.add({
      'type': 'source_info',
      'sourceId': sourceId,
      'property': property,
      'value': value,
    });
  }
}