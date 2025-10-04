import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rio/controller/zone_controller.dart';
import 'package:rio/model/controler_config.dart';

class ZoneDetailScreen extends StatelessWidget {
  final int zoneId;
  const ZoneDetailScreen({super.key, required this.zoneId});

  @override
  Widget build(BuildContext context) {
    final ctl = Provider.of<ZoneController>(context);
    final zone = ctl.zones[zoneId];
    final sources = ctl.sources;
    
    if (zone == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Zone')),
        body: Center(child: Text('Zone not found')),
      );
    }

    // Get current source info
    SourceInfo? currentSourceInfo;
    if (zone.currentSource != null) {
      currentSourceInfo = ctl.sourceInfo[zone.currentSource!];
    }

    return Scaffold(
      appBar: AppBar(title: Text(zone.name)),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Power and Volume
            Row(
              children: [
                Text('Power: '),
                Switch(
                  value: zone.isOn, 
                  onChanged: (v) => ctl.setZonePower(zoneId, v)
                ),
                Spacer(),
                Text('Volume: ${zone.volume}'),
              ],
            ),
            Slider(
              min: 0,
              max: 100,
              value: zone.volume.toDouble(),
              onChanged: (v) => ctl.setVolume(zoneId, v.toInt()),
            ),
            
            // Transport Controls
            if (zone.isOn && zone.currentSource != null) ...[
              Divider(),
              Text('Transport Controls', style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(Icons.skip_previous),
                    onPressed: () => ctl.previous(zoneId),
                  ),
                  IconButton(
                    icon: Icon(Icons.play_arrow),
                    onPressed: () => ctl.play(zoneId),
                  ),
                  IconButton(
                    icon: Icon(Icons.pause),
                    onPressed: () => ctl.pause(zoneId),
                  ),
                  IconButton(
                    icon: Icon(Icons.stop),
                    onPressed: () => ctl.stop(zoneId),
                  ),
                  IconButton(
                    icon: Icon(Icons.skip_next),
                    onPressed: () => ctl.next(zoneId),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: Icon(Icons.repeat),
                    onPressed: () => ctl.repeat(zoneId),
                  ),
                  IconButton(
                    icon: Icon(Icons.shuffle),
                    onPressed: () => ctl.shuffle(zoneId),
                  ),
                ],
              ),
            ],
            
            // Current playing info
            if (currentSourceInfo != null && currentSourceInfo.songName.isNotEmpty) ...[
              Divider(),
              Text('Now Playing', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Song: ${currentSourceInfo.songName}'),
              Text('Artist: ${currentSourceInfo.artistName}'),
              Text('Album: ${currentSourceInfo.albumName}'),
            ],
            
            Divider(),
            Text('Sources', style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: sources.length,
                itemBuilder: (context, idx) {
                  final s = sources[idx];
                  final selected = zone.currentSource == s.id;
                  return ListTile(
                    title: Text(s.name),
                    trailing: selected ? Icon(Icons.radio_button_checked) : Icon(Icons.radio_button_unchecked),
                    onTap: () => ctl.setZoneSource(zoneId, s.id),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}