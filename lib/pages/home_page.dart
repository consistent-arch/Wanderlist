import 'package:flutter/material.dart';

import '../adaptive/adaptive.dart';
import '../models/trip.dart';
import '../notifiers/trips_notifier.dart';
import '../notifiers/trips_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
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
      body: ListenableBuilder(
        listenable: _notifier,
        builder: (context, _) {
          return switch (_notifier.state) {
            TripsLoading() => const Center(child: CircularProgressIndicator()),
            TripsError() => Center(
              child: Column(
                mainAxisSize: .min,
                children: [
                  const Text('Couldn\'t load your trips'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _notifier.fetchTrips,
                    child: const Text('Retry'),
                  ),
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
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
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

class TripSheet extends StatelessWidget {
  const TripSheet({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(trip.icon, size: 32, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
