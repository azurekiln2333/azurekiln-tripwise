import '../models/models.dart';
import 'api_client.dart';

typedef AiGetRequest =
    Future<ApiResponse?> Function(
      String path, {
      String? bearer,
      Duration? timeout,
    });

typedef AiPostRequest =
    Future<ApiResponse?> Function(
      String path,
      Map<String, dynamic> body, {
      String? bearer,
      Duration? timeout,
    });

const Duration kAiRequestTimeout = Duration(seconds: 70);
const Set<String> _supportedActivityTypes = <String>{
  'sightseeing',
  'transport',
  'food',
  'hotel',
  'shopping',
  'free',
};

class AiStatus {
  const AiStatus({required this.configured, this.model});

  final bool configured;
  final String? model;
}

class AiChatResult {
  const AiChatResult({required this.reply, required this.model});

  final String reply;
  final String model;
}

class GeneratedActivity {
  const GeneratedActivity({
    required this.title,
    required this.type,
    this.time,
    this.note,
  });

  final String title;
  final ActivityType type;
  final String? time;
  final String? note;

  bool get isValid =>
      _validText(title, 120) &&
      _supportedActivityTypes.contains(type.name) &&
      (time == null || _isValidTime(time!)) &&
      (note == null || note!.length <= 300);

  factory GeneratedActivity.fromJson(Map<String, dynamic> json) {
    final String? title = _readText(json['title'], 120);
    final String? typeName = json['type'] is String
        ? (json['type'] as String).trim()
        : null;
    final String? time = json['time'] == null
        ? null
        : _readText(json['time'], 5);
    final String? note = json['note'] == null
        ? null
        : _readText(json['note'], 300, allowEmpty: true);
    if (title == null ||
        typeName == null ||
        !_supportedActivityTypes.contains(typeName) ||
        (json['time'] != null && time == null) ||
        (json['note'] != null && note == null) ||
        (time != null && !_isValidTime(time))) {
      throw const FormatException('Invalid generated activity');
    }
    return GeneratedActivity(
      title: title,
      type: ActivityType.values.byName(typeName),
      time: time,
      note: note?.isEmpty == true ? null : note,
    );
  }
}

class GeneratedItineraryDay {
  GeneratedItineraryDay({
    required this.dayIndex,
    required List<GeneratedActivity> activities,
  }) : activities = List<GeneratedActivity>.unmodifiable(activities);

  final int dayIndex;
  final List<GeneratedActivity> activities;
}

class GeneratedItinerary {
  GeneratedItinerary({
    required this.destination,
    required this.title,
    required this.overview,
    required List<GeneratedItineraryDay> days,
    required this.model,
  }) : days = List<GeneratedItineraryDay>.unmodifiable(days);

  final String destination;
  final String title;
  final String overview;
  final List<GeneratedItineraryDay> days;
  final String model;

  bool get isValid {
    if (!_validText(destination, 120) ||
        !_validText(title, 120) ||
        !_validText(overview, 1000) ||
        !_validText(model, 120) ||
        days.isEmpty ||
        days.length > 14) {
      return false;
    }
    int totalActivities = 0;
    for (int index = 0; index < days.length; index++) {
      final GeneratedItineraryDay day = days[index];
      if (day.dayIndex != index ||
          day.activities.isEmpty ||
          day.activities.length > 8 ||
          day.activities.any((GeneratedActivity item) => !item.isValid)) {
        return false;
      }
      totalActivities += day.activities.length;
    }
    return totalActivities <= 60;
  }

  factory GeneratedItinerary.fromJson(
    Map<String, dynamic> json, {
    required String model,
  }) {
    final String? destination = _readText(json['destination'], 120);
    final String? title = _readText(json['title'], 120);
    final String? overview = _readText(json['overview'], 1000);
    final Object? rawDays = json['days'];
    if (destination == null ||
        title == null ||
        overview == null ||
        rawDays is! List<dynamic> ||
        rawDays.isEmpty ||
        rawDays.length > 14) {
      throw const FormatException('Invalid generated itinerary');
    }

    final List<GeneratedItineraryDay> days = <GeneratedItineraryDay>[];
    for (int index = 0; index < rawDays.length; index++) {
      final Map<String, dynamic> day = _readObject(rawDays[index]);
      final Object? rawActivities = day['activities'];
      if (day['dayIndex'] != index ||
          rawActivities is! List<dynamic> ||
          rawActivities.isEmpty ||
          rawActivities.length > 8) {
        throw const FormatException('Invalid generated day');
      }
      days.add(
        GeneratedItineraryDay(
          dayIndex: index,
          activities: rawActivities
              .map(
                (Object? item) => GeneratedActivity.fromJson(_readObject(item)),
              )
              .toList(),
        ),
      );
    }

    final GeneratedItinerary itinerary = GeneratedItinerary(
      destination: destination,
      title: title,
      overview: overview,
      days: days,
      model: model,
    );
    if (!itinerary.isValid) {
      throw const FormatException('Invalid generated itinerary');
    }
    return itinerary;
  }
}

class AiServiceException implements Exception {
  const AiServiceException(this.code);

  final String code;

  @override
  String toString() => 'AiServiceException($code)';
}

class AiService {
  AiService({AiGetRequest? get, AiPostRequest? post})
    : _get = get ?? ApiClient.instance.get,
      _post = post ?? ApiClient.instance.post;

  static final AiService instance = AiService();

  final AiGetRequest _get;
  final AiPostRequest _post;

  Future<AiStatus?> status({String? bearer}) async {
    if (bearer == null || bearer.trim().isEmpty) {
      return const AiStatus(configured: false);
    }
    final ApiResponse? response = await _get(
      '/api/ai/status',
      bearer: bearer,
      timeout: const Duration(seconds: 5),
    );
    if (response == null || !response.ok) return null;
    final Object? configured = response.body['configured'];
    final Object? model = response.body['model'];
    if (configured is! bool || (model != null && model is! String)) return null;
    final String? modelName = model is String ? model.trim() : null;
    return AiStatus(
      configured: configured && modelName != null && modelName.isNotEmpty,
      model: configured ? modelName : null,
    );
  }

  Future<AiChatResult> chat({
    required String message,
    required String locale,
    String? bearer,
  }) async {
    final Map<String, dynamic> body = await _send(
      '/api/ai/chat',
      <String, dynamic>{'message': message, 'locale': locale},
      bearer: bearer,
    );
    final String? reply = _readText(body['reply'], 8000);
    final String? model = _readText(body['model'], 120);
    if (reply == null || model == null) {
      throw const AiServiceException('invalid_response');
    }
    return AiChatResult(reply: reply, model: model);
  }

  Future<GeneratedItinerary> generateItinerary({
    required String prompt,
    required String locale,
    String? bearer,
  }) async {
    final Map<String, dynamic> body = await _send(
      '/api/ai/itinerary',
      <String, dynamic>{'prompt': prompt, 'locale': locale},
      bearer: bearer,
    );
    final String? model = _readText(body['model'], 120);
    try {
      return GeneratedItinerary.fromJson(
        _readObject(body['itinerary']),
        model: model ?? '',
      );
    } on FormatException {
      throw const AiServiceException('invalid_response');
    }
  }

  Future<Map<String, dynamic>> _send(
    String path,
    Map<String, dynamic> body, {
    String? bearer,
  }) async {
    if (bearer == null || bearer.trim().isEmpty) {
      throw const AiServiceException('unauthorized');
    }
    final ApiResponse? response = await _post(
      path,
      body,
      bearer: bearer,
      timeout: kAiRequestTimeout,
    );
    if (response == null) throw const AiServiceException('service_unavailable');
    if (!response.ok) {
      throw AiServiceException(switch (response.status) {
        400 => 'invalid_request',
        401 => 'unauthorized',
        502 => 'provider_error',
        503 => 'not_configured',
        504 => 'timeout',
        _ => 'request_failed',
      });
    }
    return response.body;
  }
}

Map<String, dynamic> _readObject(Object? value) {
  if (value is Map<String, dynamic>) return value;
  throw const FormatException('Expected object');
}

String? _readText(Object? value, int maxLength, {bool allowEmpty = false}) {
  if (value is! String) return null;
  final String text = value.trim();
  if ((!allowEmpty && text.isEmpty) || text.length > maxLength) return null;
  return text;
}

bool _validText(String value, int maxLength) =>
    value.trim().isNotEmpty && value.trim().length <= maxLength;

bool _isValidTime(String time) =>
    RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(time);
