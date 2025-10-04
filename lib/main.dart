import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rio/controller/zone_controller.dart';
import 'package:rio/screens/connection_screens.dart';
import 'package:rio/screens/list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ZoneController>(
      create: (_) => ZoneController(),
      child: MaterialApp(
        title: 'Russound Controller',
        theme: ThemeData(primarySwatch: Colors.blue),
        initialRoute: '/',
        routes: {
          '/': (context) => ConnectionScreen(),
          '/zones': (context) => ZoneListScreen(),
        },
      ),
    );
  }
}
