import 'package:flutter/material.dart';

import 'adaptive/adaptive.dart';

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wanderlist',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: const HomePage(),
    );
  }
}

class Trip {
  const Trip(this.title, this.place, this.dates, this.icon, this.note);

  final String title;
  final String place;
  final String dates;
  final IconData icon;
  final String note;
}

const trips = [
  Trip('Kyoto', 'Japan', 'Mar 3 – 10', Icons.temple_buddhist_outlined,
      'Cherry blossoms, tea houses and quiet temple mornings.'),
  Trip('Reykjavík', 'Iceland', 'Apr 14 – 19', Icons.landscape_outlined,
      'Hot springs, black sand beaches and a shot at the aurora.'),
  Trip('Lisbon', 'Portugal', 'Jun 2 – 8', Icons.tram_outlined,
      'Tiled streets, yellow trams and pastéis de nata.'),
  Trip('Cape Town', 'South Africa', 'Sep 21 – 28', Icons.terrain_outlined,
      'Table Mountain hikes and coastal drives along Chapman\'s Peak.'),
];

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
      appBar: AppBar(title: const Text('Upcoming trips')),
      body: ListView.separated(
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
