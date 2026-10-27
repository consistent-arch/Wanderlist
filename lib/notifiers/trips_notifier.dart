import 'package:flutter/material.dart';

import '../repositories/trips_repository.dart';
import 'trips_state.dart';

class TripsNotifier extends ChangeNotifier {
  TripsNotifier(this._repository);

  final TripsRepository _repository;

  TripsState _state = const TripsLoading();
  bool _disposed = false;

  TripsState get state => _state;

  Future<void> fetchTrips() async {
    _emit(const TripsLoading());

    try {
      _emit(TripsSuccess(await _repository.fetchTrips()));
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
