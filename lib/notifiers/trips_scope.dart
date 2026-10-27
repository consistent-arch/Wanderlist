import 'package:flutter/widgets.dart';

import 'trips_notifier.dart';

/// Builds the [TripsNotifier] with [builder], owns it (disposes it) and exposes
/// it to the subtree. Starting the first fetch is up to [builder]. Read it with `context.tripsNotifier` (rebuilds on change) or
/// `context.readTripsNotifier` (no subscription, e.g. in callbacks).
class TripsScope extends StatefulWidget {
  const TripsScope({super.key, required this.builder, required this.child});

  final TripsNotifier Function(BuildContext context) builder;
  final Widget child;

  @override
  State<TripsScope> createState() => _TripsScopeState();
}

class _TripsScopeState extends State<TripsScope> {
  late final TripsNotifier _notifier;

  @override
  void initState() {
    super.initState();
    _notifier = widget.builder(context);
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedTrips(notifier: _notifier, child: widget.child);
  }
}

class _InheritedTrips extends InheritedNotifier<TripsNotifier> {
  const _InheritedTrips({required TripsNotifier super.notifier, required super.child});
}

extension TripsNotifierContext on BuildContext {
  /// The nearest [TripsNotifier]; the calling widget rebuilds when it changes.
  TripsNotifier get tripsNotifier {
    final inherited = dependOnInheritedWidgetOfExactType<_InheritedTrips>();
    assert(inherited != null, 'No TripsScope found in context');
    return inherited!.notifier!;
  }

  /// The nearest [TripsNotifier] without subscribing to changes.
  TripsNotifier get readTripsNotifier {
    final inherited = getInheritedWidgetOfExactType<_InheritedTrips>();
    assert(inherited != null, 'No TripsScope found in context');
    return inherited!.notifier!;
  }
}
