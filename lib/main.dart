import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';
import 'pages/discover_page.dart';
import 'pages/home_page.dart';
import 'pages/profile_page.dart';
import 'pages/trips_page.dart';
import 'services/auth_service.dart';
import 'services/native_startup.dart';
import 'widgets/app_scope.dart';

void main() {
  runApp(const TripwiseApp());
}

class TripwiseApp extends StatefulWidget {
  const TripwiseApp({super.key});

  @override
  State<TripwiseApp> createState() => _TripwiseAppState();
}

class _TripwiseAppState extends State<TripwiseApp> {
  final AppRepository _repository = AppRepository();

  @override
  void initState() {
    super.initState();
    NativeStartup.load(
      loadTrips: _repository.load,
      loadAccount: AuthService.instance.load,
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primary = Color(0xFF2563EB);
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
      primary: primary,
    );

    return AppScope(
      repository: _repository,
      child: MaterialApp(
        onGenerateTitle: (BuildContext context) =>
            AppLocalizations.of(context).appTitle,
        debugShowCheckedModeBanner: false,
        supportedLocales: AppLocalizations.supportedLocales,
        localeListResolutionCallback:
            (List<Locale>? locales, Iterable<Locale> supportedLocales) {
              for (final Locale requestedLocale
                  in locales ?? const <Locale>[]) {
                for (final Locale supportedLocale in supportedLocales) {
                  if (requestedLocale.languageCode ==
                          supportedLocale.languageCode &&
                      requestedLocale.countryCode ==
                          supportedLocale.countryCode) {
                    return supportedLocale;
                  }
                }
                for (final Locale supportedLocale in supportedLocales) {
                  if (requestedLocale.languageCode ==
                      supportedLocale.languageCode) {
                    return supportedLocale;
                  }
                }
              }
              return const Locale('zh', 'CN');
            },
        localizationsDelegates: <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: scheme,
          scaffoldBackgroundColor: scheme.surface,
          cardTheme: CardThemeData(
            elevation: 0,
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: scheme.surfaceContainerHighest,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: scheme.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
        home: const HomeShell(),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  bool _discoverVisited = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            HomePage(
              onOpenDiscover: () => _switchTab(2),
              onOpenTrips: () => _switchTab(1),
              onAction: (String message) => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(message))),
            ),
            const TripsPage(),
            _discoverVisited ? const DiscoverPage() : const SizedBox.shrink(),
            const ProfilePage(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _switchTab,
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.homeTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: l10n.tripsTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: const Icon(Icons.explore),
            label: l10n.discoverTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n.profileTab,
          ),
        ],
      ),
    );
  }

  void _switchTab(int index) => setState(() {
    _selectedIndex = index;
    if (index == 2) _discoverVisited = true;
  });
}
