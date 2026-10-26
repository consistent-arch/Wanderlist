import 'package:flutter/widgets.dart';

import 'trips_notifier.dart';

/// Creates the [TripsNotifier], starts the first fetch and exposes it to the
/// subtree. Read it with `context.tripsNotifier` (rebuilds on change) or
/// `context.readTripsNotifier` (no subscription, e.g. in callbacks).
class TripsScope extends StatefulWidget {
  const TripsScope({super.key, required this.child});

  final Widget child;

  @override
  State<TripsScope> createState() => _TripsScopeState();
}

class _TripsScopeState extends State<TripsScope> {
  final _notifier = TripsNotifier();

  @override
  void initState() {
    super.initState();
    _notifier.fetchTrips();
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
