import 'package:flutter/material.dart';

import '../models/trip.dart';

abstract interface class TripsRepository {
  Future<List<Trip>> fetchTrips();
}

/// Serves a fixed list of trips after [delay], standing in for a real backend.
class InMemoryTripsRepository implements TripsRepository {
  const InMemoryTripsRepository({this.delay = const Duration(seconds: 2)});

  final Duration delay;

  @override
  Future<List<Trip>> fetchTrips() async {
    await Future<void>.delayed(delay);
    return sampleTrips;
  }
}

const sampleTrips = [
  Trip(
    'Kyoto',
    'Japan',
    'Mar 3 – 10',
    Icons.temple_buddhist_outlined,
    'Cherry blossoms, tea houses and quiet temple mornings.',
  ),
  Trip(
    'Reykjavík',
    'Iceland',
    'Apr 14 – 19',
    Icons.landscape_outlined,
    'Hot springs, black sand beaches and a shot at the aurora.',
  ),
  Trip(
    'Lisbon',
    'Portugal',
    'Jun 2 – 8',
    Icons.tram_outlined,
    'Tiled streets, yellow trams and pastéis de nata.',
  ),
  Trip(
    'Cape Town',
    'South Africa',
    'Sep 21 – 28',
    Icons.terrain_outlined,
    'Table Mountain hikes and coastal drives along Chapman\'s Peak.',
  ),
];
