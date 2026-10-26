import 'package:flutter/material.dart';

import '../models/trip.dart';
import 'trips_state.dart';

const _sampleTrips = [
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

class TripsNotifier extends ChangeNotifier {
  TripsState _state = const TripsLoading();
  bool _disposed = false;

  TripsState get state => _state;

  Future<void> fetchTrips() async {
    _emit(const TripsLoading());

    try {
      await Future<void>.delayed(const Duration(seconds: 2));

      _emit(const TripsSuccess(_sampleTrips));
    } catch (e) {
      _emit(TripsError(e));
    }
  }

  void _emit(TripsState state) {
    if (_disposed || _state == state) return;
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
