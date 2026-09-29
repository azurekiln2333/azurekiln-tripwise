import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/services/transport_schedule_service.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('zh');
  });

  final AppLocalizations english = lookupAppLocalizations(const Locale('en'));
  final AppLocalizations chinese = lookupAppLocalizations(const Locale('zh'));

  test(
    'overnight activity is the same original on both days with separate endpoints',
    () {
      final Activity train = _train();
      final Activity visit = Activity(
        id: 'visit',
        dayIndex: 1,
        title: 'Museum',
        time: '10:00',
      );
      final Trip trip = _trip(<Activity>[train, visit]);
      expect(TransportScheduleService.activitiesForDay(trip, 0), <Activity>[
        train,
      ]);
      expect(TransportScheduleService.activitiesForDay(trip, 1), <Activity>[
        train,
        visit,
      ]);
      expect(
        identical(
          TransportScheduleService.activitiesForDay(trip, 1).first,
          train,
        ),
        isTrue,
      );
      expect(
        TransportScheduleService.formatForDay(trip, train, 0, l10n: english),
        'Departs at 10/1/2026 22:00',
      );
      expect(
        TransportScheduleService.formatForDay(trip, train, 1, l10n: english),
        'Arrives at 10/2/2026 06:00',
      );
      expect(
        TransportScheduleService.formatForDay(trip, visit, 1, l10n: english),
        '10:00',
      );
      expect(train.dayIndex, 0);
      expect(trip.activities, hasLength(2));
    },
  );

  test(
    'multi-night activity covers inclusive dates and full intermediate days',
    () {
      final Activity train = _train()..arrivalDate = DateTime(2026, 10, 4);
      final Trip trip = _trip(<Activity>[train]);
      for (int day = 0; day < 4; day++) {
        expect(TransportScheduleService.activitiesForDay(trip, day), <Activity>[
          train,
        ]);
      }
      expect(TransportScheduleService.activitiesForDay(trip, 4), isEmpty);
      expect(
        TransportScheduleService.formatForDay(trip, train, 1, l10n: english),
        'In transit · 00:00 - 24:00',
      );
      expect(
        TransportScheduleService.formatForDay(trip, train, 2, l10n: chinese),
        '在途 · 00:00 - 24:00',
      );
      expect(
        TransportScheduleService.formatForDay(trip, train, 3, l10n: english),
        'Arrives at 10/4/2026 06:00',
      );
      expect(
        TransportScheduleService.formatForDay(trip, train, 4, l10n: english),
        '',
      );
    },
  );

  test(
    'actual departure independently determines daily presence and trip boundaries',
    () {
      final Activity train = _train()
        ..departureDate = DateTime(2026, 9, 30)
        ..arrivalDate = DateTime(2026, 10, 2)
        ..dayIndex = 3;
      final Trip trip = _trip(<Activity>[train]);
      expect(TransportScheduleService.activitiesForDay(trip, -1), isEmpty);
      expect(
        TransportScheduleService.activitiesForDay(trip, trip.dayCount),
        isEmpty,
      );
      expect(TransportScheduleService.activitiesForDay(trip, 0), <Activity>[
        train,
      ]);
      expect(TransportScheduleService.activitiesForDay(trip, 1), <Activity>[
        train,
      ]);
      expect(TransportScheduleService.activitiesForDay(trip, 3), isEmpty);
      expect(
        TransportScheduleService.formatForDay(trip, train, 0, l10n: english),
        'In transit · 00:00 - 24:00',
      );
      train.departureDate = DateTime(2026, 10, 2);
      train.arrivalDate = DateTime(2026, 10, 3);
      expect(TransportScheduleService.activitiesForDay(trip, 0), isEmpty);
      expect(TransportScheduleService.activitiesForDay(trip, 1), <Activity>[
        train,
      ]);
      expect(TransportScheduleService.activitiesForDay(trip, 2), <Activity>[
        train,
      ]);
      expect(TransportScheduleService.activitiesForDay(trip, 3), isEmpty);
    },
  );

  test(
    'legacy and same-day timing stay on their day with generic time fallback',
    () {
      final Activity train = _train()
        ..departureDate = null
        ..arrivalDate = null
        ..dayIndex = 1
        ..departureTime = '07:00'
        ..arrivalTime = '09:00';
      final Trip trip = _trip(<Activity>[train]);
      expect(TransportScheduleService.activitiesForDay(trip, 0), isEmpty);
      expect(TransportScheduleService.activitiesForDay(trip, 1), <Activity>[
        train,
      ]);
      expect(
        TransportScheduleService.formatForDay(trip, train, 1, l10n: english),
        '07:00 - 09:00',
      );
      train.departureTime = null;
      train.arrivalTime = ' ';
      train.time = 'Morning';
      expect(
        TransportScheduleService.formatForDay(trip, train, 1, l10n: english),
        'Morning',
      );
      train.departureDate = DateTime(2026, 10, 2);
      train.arrivalDate = DateTime(2026, 10, 2);
      train.departureTime = '07:00';
      train.arrivalTime = '09:00';
      expect(
        TransportScheduleService.formatForDay(trip, train, 1, l10n: english),
        '07:00 - 09:00',
      );
      expect(TransportScheduleService.activitiesForDay(trip, 2), isEmpty);
    },
  );

  test('backwards imported dates use a safe owner-day fallback', () {
    final Activity train = _train()
      ..departureDate = DateTime(2026, 10, 3)
      ..arrivalDate = DateTime(2026, 10, 1)
      ..dayIndex = 1;
    final Trip trip = _trip(<Activity>[train]);
    expect(TransportScheduleService.activitiesForDay(trip, 0), isEmpty);
    expect(TransportScheduleService.activitiesForDay(trip, 1), <Activity>[
      train,
    ]);
    expect(TransportScheduleService.activitiesForDay(trip, 2), isEmpty);
    expect(
      TransportScheduleService.formatForDay(trip, train, 1, l10n: english),
      '10/3/2026 22:00 - 10/1/2026 06:00',
    );
  });

  test(
    'editing, deletion and repeated projection never create daily duplicates',
    () {
      final Activity train = _train();
      final Trip trip = _trip(<Activity>[train]);
      final List<Activity> first = TransportScheduleService.activitiesForDay(
        trip,
        1,
      );
      expect(first, hasLength(1));
      first.clear();
      expect(trip.activities, <Activity>[train]);
      train.arrivalDate = DateTime(2026, 10, 3);
      train.arrivalTime = '10:30';
      expect(TransportScheduleService.activitiesForDay(trip, 2), <Activity>[
        train,
      ]);
      expect(
        TransportScheduleService.formatForDay(trip, train, 2, l10n: english),
        'Arrives at 10/3/2026 10:30',
      );
      for (int day = 0; day < 3; day++) {
        expect(
          TransportScheduleService.activitiesForDay(trip, day).single.id,
          'train',
        );
      }
      expect(trip.activities, hasLength(1));
      trip.activities.clear();
      for (int day = 0; day < 3; day++) {
        expect(TransportScheduleService.activitiesForDay(trip, day), isEmpty);
      }
    },
  );
}

Activity _train() => Activity(
  id: 'train',
  title: 'Night train',
  dayIndex: 0,
  type: ActivityType.transport,
  departureDate: DateTime(2026, 10, 1),
  arrivalDate: DateTime(2026, 10, 2),
  departureTime: '22:00',
  arrivalTime: '06:00',
);

Trip _trip(List<Activity> activities) => Trip(
  id: 'trip',
  title: 'Journey',
  destination: 'City',
  startDate: DateTime(2026, 10, 1),
  endDate: DateTime(2026, 10, 5),
  activities: activities,
);
