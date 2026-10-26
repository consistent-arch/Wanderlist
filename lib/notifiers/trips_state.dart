import 'package:equatable/equatable.dart';

import '../models/trip.dart';

sealed class TripsState extends Equatable {
  const TripsState();

  @override
  List<Object?> get props => [];
}

class TripsLoading extends TripsState {
  const TripsLoading();
}

class TripsError extends TripsState {
  const TripsError(this.error);

  final Object error;

  @override
  List<Object?> get props => [error];
}

class TripsSuccess extends TripsState {
  const TripsSuccess(this.trips);

  final List<Trip> trips;

  @override
  List<Object?> get props => [trips];
}
