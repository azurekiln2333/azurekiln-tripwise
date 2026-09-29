import '../models/models.dart';
import 'app_localizations.dart';

String activityTypeLabel(AppLocalizations l10n, ActivityType type) =>
    switch (type) {
      ActivityType.location => l10n.routeTypeLocation,
      ActivityType.sightseeing => l10n.routeTypeSightseeing,
      ActivityType.transport => l10n.routeTypeTransportShort,
      ActivityType.food => l10n.routeTypeFood,
      ActivityType.hotel => l10n.routeTypeAccommodationShort,
      ActivityType.shopping => l10n.routeTypeShopping,
      ActivityType.free => l10n.routeTypeFreeTime,
    };

String? locationTagValue(String? value) {
  final String? normalized = value?.trim();
  return switch (normalized) {
    null || '' => null,
    '高铁站' || 'highSpeedRail' => 'highSpeedRail',
    '火车站' || 'railStation' => 'railStation',
    '地铁站' || 'metroStation' => 'metroStation',
    '机场' || 'airport' => 'airport',
    '公交站' || 'busStop' => 'busStop',
    '客运站' || 'coachStation' => 'coachStation',
    '码头' || 'ferryTerminal' => 'ferryTerminal',
    '其他' || 'other' => 'other',
    _ => normalized,
  };
}

String locationTagLabel(AppLocalizations l10n, String? value) =>
    switch (locationTagValue(value)) {
      'highSpeedRail' => l10n.locationTagHighSpeedRail,
      'railStation' => l10n.locationTagRailStation,
      'metroStation' => l10n.locationTagMetroStation,
      'airport' => l10n.locationTagAirport,
      'busStop' => l10n.locationTagBusStop,
      'coachStation' => l10n.locationTagCoachStation,
      'ferryTerminal' => l10n.locationTagFerryTerminal,
      'other' => l10n.locationTagOther,
      _ => value ?? '',
    };

String petalMapErrorLabel(AppLocalizations l10n, String code) => switch (code) {
  'MAP_AUTH_FAILED' => l10n.mapErrorAuthFailed,
  'MAP_NOT_ENABLED' => l10n.mapErrorNotEnabled,
  'MAP_NETWORK_UNAVAILABLE' => l10n.mapErrorNetworkUnavailable,
  'MAP_NO_RESULT' => l10n.mapErrorNoResult,
  'MAP_ROUTE_FAILED' => l10n.mapErrorRouteFailed,
  'MAP_UNSUPPORTED_MODE' => l10n.mapErrorUnsupportedMode,
  'INVALID_ARGUMENT' || 'INVALID_RESPONSE' => l10n.mapErrorInvalidData,
  _ => l10n.mapErrorUnavailable,
};
