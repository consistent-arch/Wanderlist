import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' as test;
import 'package:mocktail/mocktail.dart';
import 'package:wanderlist/models/trip.dart';
import 'package:wanderlist/notifiers/trips_notifier.dart';
import 'package:wanderlist/notifiers/trips_scope.dart';
import 'package:wanderlist/pages/home_page.dart';
import 'package:wanderlist/repositories/trips_repository.dart';

import 'golden_test_setup.dart';

void main() {
  test.group('Trips HomePage', () {
    for (int i = 0; i < 2; i++) {
      final platform = i.isEven ? TargetPlatform.android : TargetPlatform.iOS;

      appGoldenTest(
        'loading (${platform.name})',
        fileName: 'trips_home_loading_${platform.name}',
        builder: (_) => _homePage((repository) {
          when(repository.fetchTrips).thenAnswer((_) => Completer<List<Trip>>().future);
        }),
        // The spinner animates forever, so settling would time out.
        pumpBeforeTest: (tester) => tester.pump(),
        platform: platform,
      );

      appGoldenTest(
        'success (${platform.name})',
        fileName: 'trips_home_success_${platform.name}',
        builder: (_) => _homePage((repository) {
          when(repository.fetchTrips).thenAnswer((_) async => sampleTrips);
        }),
        platform: platform,
      );

      appGoldenTest(
        'failure (${platform.name})',
        fileName: 'trips_home_failure_${platform.name}',
        builder: (_) => _homePage((repository) {
          when(repository.fetchTrips).thenAnswer((_) => Future.error(Exception('offline')));
        }),
        platform: platform,
      );

      appGoldenTest(
        'success and trip tapped (${platform.name})',
        fileName: 'trips_home_trip_tapped_${platform.name}',
        builder: (_) => _homePage((repository) {
          when(repository.fetchTrips).thenAnswer((_) async => sampleTrips);
        }),
        whilePerforming: (tester) async {
          await tester.pumpAndSettle();
          // Each scenario has its own app, so tap Kyoto's tile in all of them.
          final tile = test.find.widgetWithText(ListTile, 'Kyoto');
          for (var i = 0; i < tile.evaluate().length; i++) {
            await tester.tap(tile.at(i));
          }
          // The golden runner does not pump after an interaction.
          await tester.pumpAndSettle();
          return null;
        },
        platform: platform,
      );
    }
  });
}

class _MockTripsRepository extends Mock implements TripsRepository {}

/// Builds the home page with a fresh mock repository (one per scenario).
Widget _homePage(void Function(_MockTripsRepository repository) stub) => TripsScope(
  builder: (_) {
    final repository = _MockTripsRepository();
    stub(repository);
    return TripsNotifier(repository)..fetchTrips();
  },
  child: const HomePage(),
);
