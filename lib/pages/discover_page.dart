import 'package:flutter/material.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../widgets/petal_places_map_panel.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.discoverTitle)),
      body: SafeArea(
        bottom: false,
        child: PetalPlacesMapPanel(nearbyOnOpen: true),
      ),
    );
  }
}
