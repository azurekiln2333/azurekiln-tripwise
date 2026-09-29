import 'package:flutter/material.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../services/petal_map_service.dart';
import '../widgets/petal_places_map_panel.dart';

class PetalPlacePickerPage extends StatelessWidget {
  const PetalPlacePickerPage({this.initialQuery = '', super.key});

  final String initialQuery;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.mapPickPlaceTitle)),
      body: SafeArea(
        child: PetalPlacesMapPanel(
          initialQuery: initialQuery,
          onPlaceSelected: (PetalMapPlace place) =>
              Navigator.of(context).pop(place),
        ),
      ),
    );
  }
}
