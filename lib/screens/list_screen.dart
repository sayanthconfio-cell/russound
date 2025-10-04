import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rio/controller/zone_controller.dart';
import 'zone_detail_screen.dart';
import 'dart:convert';


class ZoneListScreen extends StatelessWidget {
  const ZoneListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctl = Provider.of<ZoneController>(context);
    final zones = ctl.zones.values.toList()..sort((a,b)=>a.id.compareTo(b.id));

for (var zone in zones) {
  log(jsonEncode({
    'id': zone.id,
    'name': zone.name,
    'isOn': zone.isOn,
    'currentSource': zone.currentSource,
    'volume': zone.volume,
    'bass': zone.bass,
    'treble': zone.treble,
    'balance': zone.balance,
    'loudness': zone.loudness,
  }));
}

    return Scaffold(
      appBar: AppBar(
        title: Text('Zones'),
        actions: [
          IconButton(
            icon: Icon(Icons.settings_power),
            onPressed: () {
              // simple disconnect
              ctl.disconnect();
              Navigator.of(context).pushReplacementNamed('/');
            },
          )
        ],
      ),
      body: ListView.builder(
        itemCount: zones.length,
        itemBuilder: (context, idx) {
          final z = zones[idx];
          return ListTile(
            title: Text('${z.name}'),
            subtitle: Text('Source: ${z.currentSource ?? '-'}  Volume: ${z.volume}'),
            trailing: Switch(
              value: z.isOn,
              onChanged: (v) {
                ctl.setZonePower(z.id, v);
              },
            ),
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => ZoneDetailScreen(zoneId: z.id)));
            },
          );
        },
      ),
    );
  }
}
