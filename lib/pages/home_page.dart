import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../adaptive/adaptive.dart';
import '../models/trip.dart';
import '../notifiers/trips_scope.dart';
import '../notifiers/trips_state.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _showTrip(BuildContext context, Trip trip) async {
    final saved = await showAdaptiveSheet<bool>(
      context: context,
      builder: (_) => TripSheet(trip: trip),
    );
    if (saved == true && context.mounted) {
      showAdaptiveMessage(context, '${trip.title} saved');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AdaptiveAppBar(title: 'Upcoming trips'),
      body: Builder(
        builder: (context) {
          final notifier = context.tripsNotifier;
          return switch (notifier.state) {
            TripsLoading() => const _TripsLoading(),
            TripsError() => Center(
              child: Column(
                mainAxisSize: .min,
                children: [
                  const Text('Couldn\'t load your trips'),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: notifier.fetchTrips, child: const Text('Retry')),
                ],
              ),
            ),
            TripsSuccess(:final trips) => ListView.separated(
              itemCount: trips.length,
              separatorBuilder: (_, _) => const Divider(indent: 72, height: 1),
              itemBuilder: (context, i) {
                final trip = trips[i];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: Icon(trip.icon),
                  ),
                  title: Text(trip.title),
                  subtitle: Text('${trip.place} · ${trip.dates}'),
                  trailing: const Icon(Icons.keyboard_arrow_up),
                  onTap: () => _showTrip(context, trip),
                );
              },
            ),
          };
        },
      ),
    );
  }
}

class _TripsLoading extends StatelessWidget {
  const _TripsLoading();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: colors.surfaceContainerHighest,
      highlightColor: colors.surface,
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        separatorBuilder: (_, _) => const Divider(indent: 72, height: 1),
        itemBuilder: (context, _) => const _TripPlaceholder(),
      ),
    );
  }
}

/// Mirrors the layout of a trip [ListTile] with plain blocks to shimmer.
class _TripPlaceholder extends StatelessWidget {
  const _TripPlaceholder();

  static Widget _bar(double width, double height) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(color: Colors.white, borderRadius: .circular(4)),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          const CircleAvatar(backgroundColor: Colors.white),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: .start,
            children: [_bar(120, 14), const SizedBox(height: 8), _bar(180, 12)],
          ),
        ],
      ),
    );
  }
}

class TripSheet extends StatelessWidget {
  const TripSheet({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const .fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              Icon(trip.icon, size: 32, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(trip.title, style: theme.textTheme.headlineSmall),
                    Text(
                      '${trip.place} · ${trip.dates}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(trip.note, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: AdaptiveSecondaryButton(
                  onPressed: () => Navigator.pop(context),
                  label: 'Close',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AdaptiveFilledButton(
                  icon: Icons.bookmark_add_outlined,
                  label: 'Save',
                  onPressed: () => Navigator.pop(context, true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
