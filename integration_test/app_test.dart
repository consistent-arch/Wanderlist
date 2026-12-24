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
      final repository = _HangingTripsRepository();
      await tester.pumpWidget(_app(repository));
      
      await tester.pump(Duration(seconds: 2));
      
      expect(find.byType(Shimmer), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
      
      await tester.pump(const Duration(seconds: 2));

      expect(find.byType(Shimmer), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
      
      repository.complete();
      await tester.pumpAndSettle();

      expect(find.byType(Shimmer), findsNothing);
      expect(find.byType(ListTile), findsNWidgets(sampleTrips.length));
    });

    testWidgets('loads trips, opens a trip and saves it', (tester) async {
      await tester.pumpWidget(DemoApp());
      
      await tester.pumpAndSettle();
      
      expect(find.byType(ListTile), findsNWidgets(sampleTrips.length));
      for(final trip in sampleTrips){
        expect(find.text(trip.title), findsOneWidget);
      }
      
      await tester.tap(find.widgetWithText(ListTile, 'Kyoto'));
      await tester.pumpAndSettle();
      
      expect(find.byType(TripSheet), findsOneWidget);
      expect(find.text(sampleTrips.first.note), findsOneWidget);
      
      await tester.tap(find.text('Save'));
      // Don't use pumpAndSettle here: on iOS the confirmation is a dialog that
      // dismisses itself after 1200ms, and on a slow runner settling can take
      // longer than that, so the dialog would be gone before we assert on it.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(TripSheet), findsNothing);
      expect(find.text('Kyoto saved'), findsOneWidget);
    });

    testWidgets('shows an error and recovers on retry', (tester) async {
      final repository = _FlakyTripsRepository();
      await tester.pumpWidget(_app(repository));
      
      await tester.pumpAndSettle();
      
      expect(find.text('Couldn\'t load your trips'), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
      
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Couldn\'t load your trips'), findsNothing);
      expect(find.byType(ListTile), findsNWidgets(sampleTrips.length));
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