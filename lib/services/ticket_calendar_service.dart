import 'package:flutter/services.dart';

enum TicketCalendarStatus {
  saved,
  cancelled,
  unsupported,
  invalidArgument,
  permissionDenied,
  failed,
}

class TicketCalendarResult {
  const TicketCalendarResult({
    required this.status,
    this.eventId,
    this.errorCode,
  });

  final TicketCalendarStatus status;
  final int? eventId;
  final String? errorCode;

  bool get isSaved => status == TicketCalendarStatus.saved;
}

class TicketCalendarService {
  TicketCalendarService._();

  static final TicketCalendarService instance = TicketCalendarService._();

  static const MethodChannel _channel = MethodChannel('tripwise/calendar');

  Future<TicketCalendarResult> addTicketReminder({
    required String title,
    required String description,
    required String location,
    required int startTimeMs,
    required int endTimeMs,
    required bool isAllDay,
    required List<int> reminderMinutes,
  }) async {
    if (title.trim().isEmpty ||
        startTimeMs < 1000000000000 ||
        startTimeMs > 9999999999999 ||
        endTimeMs <= startTimeMs ||
        endTimeMs > 9999999999999 ||
        reminderMinutes.any((int minutes) => minutes < 0)) {
      return const TicketCalendarResult(
        status: TicketCalendarStatus.invalidArgument,
        errorCode: 'INVALID_ARGUMENT',
      );
    }

    try {
      final Object? response = await _channel
          .invokeMethod<Object?>('addTicketReminder', <String, Object>{
            'title': title,
            'description': description,
            'location': location,
            'startTimeMs': startTimeMs,
            'endTimeMs': endTimeMs,
            'isAllDay': isAllDay,
            'reminderMinutes': reminderMinutes,
          });
      if (response is! Map) {
        return const TicketCalendarResult(status: TicketCalendarStatus.failed);
      }

      final Object? rawStatus = response['status'];
      if (rawStatus == 'cancelled') {
        return const TicketCalendarResult(
          status: TicketCalendarStatus.cancelled,
        );
      }
      if (rawStatus == 'saved') {
        final Object? rawEventId = response['eventId'];
        if (rawEventId is int && rawEventId > 0) {
          return TicketCalendarResult(
            status: TicketCalendarStatus.saved,
            eventId: rawEventId,
          );
        }
      }
      return const TicketCalendarResult(status: TicketCalendarStatus.failed);
    } on MissingPluginException {
      return const TicketCalendarResult(
        status: TicketCalendarStatus.unsupported,
        errorCode: 'CALENDAR_UNSUPPORTED',
      );
    } on PlatformException catch (error) {
      return _fromErrorCode(error.code);
    }
  }

  TicketCalendarResult _fromErrorCode(String code) {
    switch (code) {
      case 'CALENDAR_UNSUPPORTED':
        return TicketCalendarResult(
          status: TicketCalendarStatus.unsupported,
          errorCode: code,
        );
      case 'INVALID_ARGUMENT':
        return TicketCalendarResult(
          status: TicketCalendarStatus.invalidArgument,
          errorCode: code,
        );
      case 'PERMISSION_DENIED':
        return TicketCalendarResult(
          status: TicketCalendarStatus.permissionDenied,
          errorCode: code,
        );
      default:
        return TicketCalendarResult(
          status: TicketCalendarStatus.failed,
          errorCode: code,
        );
    }
  }
}
