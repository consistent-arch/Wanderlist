import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wanderlist/models/trip.dart';
import 'package:wanderlist/notifiers/trips_notifier.dart';
import 'package:wanderlist/notifiers/trips_scope.dart';
import 'package:wanderlist/pages/home_page.dart';
import 'package:wanderlist/repositories/trips_repository.dart';

import 'golden_test_setup.dart';

void main() {
  group('Trips HomePage', () {
    for (int i = 0; i < 2; i++) {
      final platform = i.isEven ? TargetPlatform.android : TargetPlatform.iOS;

      // Loading state
      appGoldenTest(
        'Trip loading (${platform.name})',
        fileName: 'trips_home_loading_${platform.name}',
        builder: (_) => _homePage(
          (respository) =>
              when(respository.fetchTrips).thenAnswer((_) => Completer<List<Trip>>().future),
        ),
        pumpBeforeTest: (tester) => tester.pump(),
        platform: platform,
      );

      // Success State
      appGoldenTest(
        'Trip success (${platform.name})',
        fileName: 'trips_home_success_${platform.name}',
        builder: (_) => _homePage(
          (respository) => when(respository.fetchTrips).thenAnswer((_) async => sampleTrips),
        ),
        platform: platform,
      );

      // Error State
      appGoldenTest(
        'Trip failure (${platform.name})',
        fileName: 'trips_home_failure_${platform.name}',
        builder: (_) => _homePage(
          (respository) =>
              when(respository.fetchTrips)
                  .thenAnswer((_) async => Future.error(Exception('offline'))),
        ),
        platform: platform,
      );

      // Success and trip item tapped
      appGoldenTest(
        'Trip success and trip tapped (${platform.name})',
        fileName: 'trips_home_success_tile_tapped_${platform.name}',
        builder: (_) => _homePage(
          (respository) => when(respository.fetchTrips).thenAnswer((_) async => sampleTrips),
        ),
        whilePerforming: (tester) async {
          await tester.pumpAndSettle();

          final tile = find.widgetWithText(ListTile, 'Kyoto');
          for (var i = 0; i < tile.evaluate().length; i++) {
            await tester.tap(tile.at(i));
          }

          await tester.pumpAndSettle();
          return null;
        },
        platform: platform,
      );
    }
  });
}

class _MockTripsRepository extends Mock implements TripsRepository {}

Widget _homePage(void Function(_MockTripsRepository respository) stub) => TripsScope(
  builder: (_) {
    final repository = _MockTripsRepository();
    stub(repository);
    return TripsNotifier(repository)..fetchTrips();
  },
  child: HomePage(),
);
