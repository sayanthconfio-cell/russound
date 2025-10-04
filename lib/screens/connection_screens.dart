import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rio/controller/zone_controller.dart';

class ConnectionScreen extends StatefulWidget {
  const ConnectionScreen({super.key});

  @override
  ConnectionScreenState createState() => ConnectionScreenState();
}

class ConnectionScreenState extends State<ConnectionScreen> {
  final _ipController = TextEditingController(text: '172.16.74.6');
  final _portController = TextEditingController(text: '9621');

  @override
  Widget build(BuildContext context) {
    final ctl = Provider.of<ZoneController>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Connect to Russound MBX-AMP'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _ipController,
              decoration: InputDecoration(
                labelText: 'Controller IP',
                hintText: '172.16.74.6'
              ),
            ),
            TextField(
              controller: _portController,
              decoration: InputDecoration(
                labelText: 'Port',
                hintText: '9621'
              ),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: ctl.connecting
                  ? null
                  : () async {
                      final ip = _ipController.text.trim();
                      final port = int.tryParse(_portController.text) ?? 9621;
                      await ctl.connect(ip, port);
                      if (ctl.connected) {
                        Navigator.of(context).pushReplacementNamed('/zones');
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(ctl.statusMessage)),
                        );
                        log(ctl.statusMessage);
                      }
                    },
              child: ctl.connecting 
                  ? CircularProgressIndicator() 
                  : Text('Connect to Russound'),
            ),
            SizedBox(height: 12),
           
            Text('Status: ${ctl.statusMessage}'),
            Spacer(),
            if (ctl.controllerConfig != null)
              ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Loaded config: ${ctl.controllerConfig!.name}'),
                subtitle: Text('${ctl.controllerConfig!.zones.length} zones, ${ctl.controllerConfig!.sources.length} sources'),
              ),
          ],
        ),
      ),
    );
  }
}