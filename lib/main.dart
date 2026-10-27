import 'package:flutter/material.dart';

import 'notifiers/trips_notifier.dart';
import 'notifiers/trips_scope.dart';
import 'repositories/trips_repository.dart';
import 'pages/home_page.dart';

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return TripsScope(
      builder: (_) => TripsNotifier(const InMemoryTripsRepository())..fetchTrips(),
      child: MaterialApp(
        title: 'Wanderlist',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
        darkTheme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo, brightness: .dark),
        home: const HomePage(),
      ),
    );
  }
}
