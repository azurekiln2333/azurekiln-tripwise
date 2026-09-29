import 'package:flutter/material.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../models/models.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';
import 'destination_detail_page.dart';
import 'trip_detail_page.dart';

class TripSearchPage extends StatelessWidget {
  const TripSearchPage({required this.query, super.key});

  final String query;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final List<Destination> destinations = repo.searchDestinations(query);
    final List<Trip> trips = repo.searchTrips(query);
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeSearchResults(query))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Text(
            l10n.homeSearchTripCount(trips.length),
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (trips.isEmpty)
            Text(l10n.homeSearchNoTrips, style: text.bodySmall)
          else
            ...trips.map(
              (Trip trip) => Card(
                child: ListTile(
                  leading: const Icon(Icons.luggage_outlined),
                  title: Text(trip.title),
                  subtitle: Text(
                    '${trip.destination} · ${tripDateRange(trip, localeName: l10n.localeName)}',
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TripDetailPage(tripId: trip.id),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),
          Text(
            l10n.homeSearchDestinationCount(destinations.length),
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (destinations.isEmpty)
            Text(l10n.homeSearchNoDestinations, style: text.bodySmall)
          else
            ...destinations.map(
              (Destination destination) => Card(
                child: ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(destination.name),
                  subtitle: Text(
                    l10n.homeSearchDestinationSubtitle(
                      destination.region,
                      destination.suggestedDays,
                    ),
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          DestinationDetailPage(destinationId: destination.id),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
