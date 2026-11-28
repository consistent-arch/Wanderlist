import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wanderlist/main.dart';
import 'package:wanderlist/models/trip.dart';
import 'package:wanderlist/notifiers/trips_notifier.dart';
import 'package:wanderlist/notifiers/trips_scope.dart';
import 'package:wanderlist/pages/home_page.dart';
import 'package:shimmer/shimmer.dart';
import 'package:wanderlist/repositories/trips_repository.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Wanderlist app', () {
    testWidgets('shows shimmer at app start up until data is loaded', (tester) async {
      // TODO: Implement test case
    });

    testWidgets('loads trips, opens a trip and saves it', (tester) async {
      // TODO: Implement test case
    });

    testWidgets('shows an error and recovers on retry', (tester) async {
      // TODO: Implement test case
    });

    testWidgets('respects the system back button on the sheet', (tester) async {
      // TODO: Implement test case
    });
  });
}

Widget _app(TripsRepository repository) => TripsScope(
  builder: (_) => TripsNotifier(repository)..fetchTrips(),
  child: const MaterialApp(home: HomePage()),
);

/// Fails the first [failures] fetches, then serves [sampleTrips].
class _FlakyTripsRepository implements TripsRepository {
  _FlakyTripsRepository({this.failures = 1});

  final int failures;
  int calls = 0;

  @override
  Future<List<Trip>> fetchTrips() async {
    if (calls++ < failures) throw Exception('offline');
    return sampleTrips;
  }
}

/// Never answers until [complete] is called, simulating a stuck request.
class _HangingTripsRepository implements TripsRepository {
  final _completer = Completer<List<Trip>>();

  void complete() => _completer.complete(sampleTrips);

  @override
  Future<List<Trip>> fetchTrips() => _completer.future;
}