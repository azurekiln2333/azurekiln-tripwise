/// 领域模型与 JSON 序列化。所有数据本地存储,无后端依赖。
library;

/// 行程单条目类型。
enum ActivityType {
  sightseeing,
  transport,
  food,
  hotel,
  shopping,
  free,
  location,
}

/// 预订条目类型(机票/酒店/车票/其他)。
enum BookingType { flight, hotel, train, other }

enum MilestoneKind { document, visa, insurance, payment, departure, custom }

/// 旅行日记心情(1-5,对应一般/还行/开心/惊喜/难忘)。
enum Mood { okay, fine, happy, surprised, unforgettable }

class Todo {
  Todo({required this.id, required this.title, this.done = false});

  String id;
  String title;
  bool done;

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
    id: json['id'] as String,
    title: json['title'] as String,
    done: json['done'] as bool? ?? false,
  );
}

class PackItem {
  PackItem({required this.id, required this.name, this.done = false});

  String id;
  String name;
  bool done;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'done': done};

  factory PackItem.fromJson(Map<String, dynamic> json) => PackItem(
    id: json['id'] as String,
    name: json['name'] as String,
    done: json['done'] as bool? ?? false,
  );
}

enum ExpenseCategory { transport, hotel, food, ticket, shopping, other }

class ExpenseAllocation {
  ExpenseAllocation({
    required this.member,
    required this.amountCents,
    this.settled = false,
  });

  String member;
  int amountCents;
  bool settled;

  Map<String, dynamic> toJson() => {
    'member': member,
    'amountCents': amountCents,
    'settled': settled,
  };

  factory ExpenseAllocation.fromJson(
    Map<String, dynamic> json, {
    bool legacySettled = false,
  }) => ExpenseAllocation(
    member: json['member'] as String,
    amountCents: (json['amountCents'] as num).round(),
    settled: json['settled'] as bool? ?? legacySettled,
  );
}

class ExpensePayment {
  const ExpensePayment({required this.member, required this.amountCents});

  final String member;
  final int amountCents;

  Map<String, dynamic> toJson() => {
    'member': member,
    'amountCents': amountCents,
  };

  factory ExpensePayment.fromJson(Map<String, dynamic> json) {
    final num amountCents = json['amountCents'] as num;
    if (!amountCents.isFinite || amountCents != amountCents.round()) {
      throw const FormatException(
        'Expense payment amount must be integer cents',
      );
    }
    return ExpensePayment(
      member: json['member'] as String,
      amountCents: amountCents.toInt(),
    );
  }
}

class Settlement {
  Settlement({
    required this.id,
    required this.from,
    required this.to,
    required this.amountCents,
    this.currency = 'CNY',
    this.done = false,
  });

  String id;
  String from;
  String to;
  int amountCents;
  String currency;
  bool done;

  Map<String, dynamic> toJson() => {
    'id': id,
    'from': from,
    'to': to,
    'amountCents': amountCents,
    'currency': currency,
    'done': done,
  };

  factory Settlement.fromJson(Map<String, dynamic> json) => Settlement(
    id: json['id'] as String,
    from: json['from'] as String,
    to: json['to'] as String,
    amountCents: (json['amountCents'] as num).round(),
    currency: json['currency'] as String? ?? 'CNY',
    done: json['done'] as bool? ?? false,
  );
}

class CurrencyRate {
  CurrencyRate({
    required this.id,
    required this.base,
    required this.quote,
    required this.rate,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  String id;
  String base;
  String quote;
  double rate;
  DateTime updatedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'base': base,
    'quote': quote,
    'rate': rate,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory CurrencyRate.fromJson(Map<String, dynamic> json) => CurrencyRate(
    id: json['id'] as String,
    base: json['base'] as String,
    quote: json['quote'] as String,
    rate: (json['rate'] as num).toDouble(),
    updatedAt: json['updatedAt'] == null
        ? null
        : DateTime.parse(json['updatedAt'] as String),
  );
}

class TravelDocument {
  TravelDocument({
    required this.id,
    required this.kind,
    required this.label,
    required this.value,
    this.expiry,
    this.note,
  });

  String id;
  String kind;
  String label;
  String value;
  DateTime? expiry;
  String? note;

  String get maskedValue {
    final String trimmed = value.trim();
    if (trimmed.length <= 4) return '••••';
    return '${trimmed.substring(0, 2)}••••${trimmed.substring(trimmed.length - 2)}';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind,
    'label': label,
    'value': value,
    if (expiry != null) 'expiry': expiry!.toIso8601String(),
    if (note != null) 'note': note,
  };

  factory TravelDocument.fromJson(Map<String, dynamic> json) => TravelDocument(
    id: json['id'] as String,
    kind: json['kind'] as String,
    label: json['label'] as String,
    value: json['value'] as String,
    expiry: json['expiry'] == null
        ? null
        : DateTime.parse(json['expiry'] as String),
    note: json['note'] as String?,
  );
}

class EmergencyContact {
  EmergencyContact({
    required this.id,
    required this.name,
    required this.relationship,
    required this.phone,
    this.note,
  });

  String id;
  String name;
  String relationship;
  String phone;
  String? note;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'relationship': relationship,
    'phone': phone,
    if (note != null) 'note': note,
  };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      EmergencyContact(
        id: json['id'] as String,
        name: json['name'] as String,
        relationship: json['relationship'] as String,
        phone: json['phone'] as String,
        note: json['note'] as String?,
      );
}

/// 行程中的一笔花费。
class Expense {
  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    this.currency = 'CNY',
    String? payer,
    this.transactionAt,
    this.transactionNumber,
    this.merchantOrderNumber,
    this.receiptPhotoPath,
    List<ExpensePayment>? payments,
    List<ExpenseAllocation> allocations = const [],
  }) : payments = List<ExpensePayment>.of(
         payments ??
             <ExpensePayment>[
               ExpensePayment(
                 member: payer?.trim().isNotEmpty == true ? payer!.trim() : '我',
                 amountCents: (amount * 100).round(),
               ),
             ],
       ),
       allocations = List<ExpenseAllocation>.of(allocations);

  String id;
  String title;
  double amount;
  ExpenseCategory category;
  String currency;
  DateTime? transactionAt;
  String? transactionNumber;
  String? merchantOrderNumber;
  String? receiptPhotoPath;
  List<ExpensePayment> payments;
  List<ExpenseAllocation> allocations;

  String? get payer => payments.length == 1 ? payments.single.member : null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'category': category.name,
    'currency': currency,
    if (payments.length == 1) 'payer': payments.single.member,
    'payments': payments
        .map((ExpensePayment payment) => payment.toJson())
        .toList(),
    if (transactionAt != null)
      'transactionAt': transactionAt!.toIso8601String(),
    if (transactionNumber != null) 'transactionNumber': transactionNumber,
    if (merchantOrderNumber != null) 'merchantOrderNumber': merchantOrderNumber,
    if (receiptPhotoPath != null) 'receiptPhotoPath': receiptPhotoPath,
    'allocations': allocations.map((a) => a.toJson()).toList(),
  };

  factory Expense.fromJson(Map<String, dynamic> json) {
    final String? storedPayer = json['payer'] as String?;
    final String legacyPayer = storedPayer?.trim().isNotEmpty == true
        ? storedPayer!.trim()
        : '我';
    final double amount = (json['amount'] as num).toDouble();
    final bool hasPayments = json.containsKey('payments');
    final List<ExpensePayment> payments = hasPayments
        ? (json['payments'] as List<dynamic>)
              .map(
                (dynamic payment) =>
                    ExpensePayment.fromJson(payment as Map<String, dynamic>),
              )
              .toList()
        : <ExpensePayment>[
            ExpensePayment(
              member: legacyPayer,
              amountCents: (amount * 100).round(),
            ),
          ];
    final String? allocationLegacyPayer = payments.length == 1
        ? payments.single.member
        : null;
    return Expense(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: amount,
      category: ExpenseCategory.values.firstWhere(
        (ExpenseCategory c) => c.name == json['category'],
        orElse: () => ExpenseCategory.other,
      ),
      currency: json['currency'] as String? ?? 'CNY',
      payer: allocationLegacyPayer,
      transactionAt: json['transactionAt'] == null
          ? null
          : DateTime.parse(json['transactionAt'] as String),
      transactionNumber: json['transactionNumber'] as String?,
      merchantOrderNumber: json['merchantOrderNumber'] as String?,
      receiptPhotoPath: json['receiptPhotoPath'] as String?,
      payments: payments,
      allocations: (json['allocations'] as List<dynamic>? ?? [])
          .map(
            (dynamic allocation) => ExpenseAllocation.fromJson(
              allocation as Map<String, dynamic>,
              legacySettled:
                  allocationLegacyPayer != null &&
                  (allocation['member'] as String) == allocationLegacyPayer,
            ),
          )
          .toList(),
    );
  }
}

/// 景点的门票子信息。图片保存在应用本地 images 目录,这里只保存相对路径。
class TicketInfo {
  TicketInfo({
    this.price,
    this.currency = 'CNY',
    this.validFrom,
    this.validUntil,
    this.reservationRequired = false,
    int reservationAdvanceDays = 0,
    List<String> photoPaths = const <String>[],
    this.redemptionCode,
    this.attachmentUri,
  }) : reservationAdvanceDays = reservationRequired
           ? reservationAdvanceDays
           : 0,
       photoPaths = List<String>.of(photoPaths);

  double? price;
  String currency;
  DateTime? validFrom;
  DateTime? validUntil;
  bool reservationRequired;
  int reservationAdvanceDays;
  List<String> photoPaths;

  // Retained for older local backups. New UI does not expose either field.
  String? redemptionCode;
  String? attachmentUri;

  bool get isEmpty =>
      price == null &&
      validFrom == null &&
      validUntil == null &&
      !reservationRequired &&
      reservationAdvanceDays == 0 &&
      photoPaths.isEmpty &&
      (redemptionCode == null || redemptionCode!.trim().isEmpty) &&
      (attachmentUri == null || attachmentUri!.trim().isEmpty);

  TicketInfo copy() => TicketInfo(
    price: price,
    currency: currency,
    validFrom: validFrom,
    validUntil: validUntil,
    reservationRequired: reservationRequired,
    reservationAdvanceDays: reservationAdvanceDays,
    photoPaths: photoPaths,
    redemptionCode: redemptionCode,
    attachmentUri: attachmentUri,
  );

  Map<String, dynamic> toJson() => {
    if (price != null) 'price': price,
    'currency': currency,
    if (validFrom != null) 'validFrom': validFrom!.toIso8601String(),
    if (validUntil != null) 'validUntil': validUntil!.toIso8601String(),
    'reservationRequired': reservationRequired,
    'reservationAdvanceDays': reservationAdvanceDays,
    if (photoPaths.isNotEmpty) 'photoPaths': photoPaths,
    if (redemptionCode != null) 'redemptionCode': redemptionCode,
    if (attachmentUri != null) 'attachmentUri': attachmentUri,
  };

  factory TicketInfo.fromJson(Map<String, dynamic> json) => TicketInfo(
    price: (json['price'] as num?)?.toDouble(),
    currency: json['currency'] as String? ?? 'CNY',
    validFrom: json['validFrom'] == null
        ? null
        : DateTime.parse(json['validFrom'] as String),
    validUntil: json['validUntil'] == null
        ? null
        : DateTime.parse(json['validUntil'] as String),
    reservationRequired: json['reservationRequired'] as bool? ?? false,
    reservationAdvanceDays: json['reservationAdvanceDays'] as int? ?? 0,
    photoPaths: (json['photoPaths'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<String>()
        .toList(),
    redemptionCode: json['redemptionCode'] as String?,
    attachmentUri: json['attachmentUri'] as String?,
  );
}

/// 行程单里的一项活动。dayIndex 从 0 开始,对应行程的第 N 天。
class Activity {
  Activity({
    required this.id,
    required this.dayIndex,
    required this.title,
    this.time,
    this.type = ActivityType.sightseeing,
    this.note,
    this.placeId,
    this.locationTag,
    this.description,
    this.transitMode,
    this.transitNote,
    this.fromLocation,
    this.toLocation,
    this.vehicleNumber,
    this.departureTime,
    this.arrivalTime,
    DateTime? departureDate,
    DateTime? arrivalDate,
    this.address,
    this.checkInTime,
    this.checkOutTime,
    this.ticketInfo,
    this.done = false,
  }) : departureDate = departureDate?.withoutTime(),
       arrivalDate = arrivalDate?.withoutTime();

  String id;
  int dayIndex;
  String title;
  String? time;
  ActivityType type;
  String? note;
  String? placeId;
  String? locationTag;
  String? description;
  String? transitMode;
  String? transitNote;
  String? fromLocation;
  String? toLocation;
  String? vehicleNumber;
  String? departureTime;
  String? arrivalTime;
  DateTime? departureDate;
  DateTime? arrivalDate;
  String? address;
  String? checkInTime;
  String? checkOutTime;
  TicketInfo? ticketInfo;
  bool done;

  Map<String, dynamic> toJson() => {
    'id': id,
    'dayIndex': dayIndex,
    'title': title,
    if (time != null) 'time': time,
    'type': type.name,
    if (note != null) 'note': note,
    if (placeId != null) 'placeId': placeId,
    if (locationTag != null) 'locationTag': locationTag,
    if (description != null) 'description': description,
    if (transitMode != null) 'transitMode': transitMode,
    if (transitNote != null) 'transitNote': transitNote,
    if (fromLocation != null) 'fromLocation': fromLocation,
    if (toLocation != null) 'toLocation': toLocation,
    if (vehicleNumber != null) 'vehicleNumber': vehicleNumber,
    if (departureTime != null) 'departureTime': departureTime,
    if (arrivalTime != null) 'arrivalTime': arrivalTime,
    if (departureDate != null)
      'departureDate': departureDate!.withoutTime().toIso8601String(),
    if (arrivalDate != null)
      'arrivalDate': arrivalDate!.withoutTime().toIso8601String(),
    if (address != null) 'address': address,
    if (checkInTime != null) 'checkInTime': checkInTime,
    if (checkOutTime != null) 'checkOutTime': checkOutTime,
    if (ticketInfo != null && !ticketInfo!.isEmpty)
      'ticketInfo': ticketInfo!.toJson(),
    'done': done,
  };

  factory Activity.fromJson(Map<String, dynamic> json) => Activity(
    id: json['id'] as String,
    dayIndex: json['dayIndex'] as int,
    title: json['title'] as String,
    time: json['time'] as String?,
    type: ActivityType.values.firstWhere(
      (ActivityType t) => t.name == json['type'],
      orElse: () => ActivityType.sightseeing,
    ),
    note: json['note'] as String?,
    placeId: json['placeId'] as String?,
    locationTag: json['locationTag'] as String?,
    description: json['description'] as String?,
    transitMode: json['transitMode'] as String?,
    transitNote: json['transitNote'] as String?,
    fromLocation: json['fromLocation'] as String?,
    toLocation: json['toLocation'] as String?,
    vehicleNumber: json['vehicleNumber'] as String?,
    departureTime: json['departureTime'] as String?,
    arrivalTime: json['arrivalTime'] as String?,
    departureDate: json['departureDate'] == null
        ? null
        : DateTime.parse(json['departureDate'] as String),
    arrivalDate: json['arrivalDate'] == null
        ? null
        : DateTime.parse(json['arrivalDate'] as String),
    address: json['address'] as String?,
    checkInTime: json['checkInTime'] as String?,
    checkOutTime: json['checkOutTime'] as String?,
    ticketInfo: json['ticketInfo'] == null
        ? null
        : TicketInfo.fromJson(json['ticketInfo'] as Map<String, dynamic>),
    done: json['done'] as bool? ?? false,
  );
}

class TripPlaceCoordinates {
  const TripPlaceCoordinates({
    required this.longitude,
    required this.latitude,
    this.petalPoiId,
  });

  final double longitude;
  final double latitude;
  final String? petalPoiId;
}

/// 应用内共享地点。每日 Activity 通过 placeId 引用同一地点。
class TripPlace {
  TripPlace({
    required this.id,
    required this.name,
    required this.type,
    this.locationTag,
    this.description,
    this.address,
    this.longitude,
    this.latitude,
    this.petalPoiId,
    TicketInfo? ticketInfo,
  }) : ticketInfo = ticketInfo == null || ticketInfo.isEmpty
           ? null
           : ticketInfo.copy();

  String id;
  String name;
  ActivityType type;
  String? locationTag;
  String? description;
  String? address;
  double? longitude;
  double? latitude;
  String? petalPoiId;
  TicketInfo? ticketInfo;

  static bool supportsActivityType(ActivityType type) => switch (type) {
    ActivityType.sightseeing ||
    ActivityType.location ||
    ActivityType.hotel ||
    ActivityType.food ||
    ActivityType.shopping => true,
    ActivityType.transport || ActivityType.free => false,
  };

  bool get hasCoordinates => longitude != null && latitude != null;

  TripPlace copy() => TripPlace(
    id: id,
    name: name,
    type: type,
    locationTag: locationTag,
    description: description,
    address: address,
    longitude: longitude,
    latitude: latitude,
    petalPoiId: petalPoiId,
    ticketInfo: ticketInfo,
  );

  void updateCoordinates(TripPlaceCoordinates coordinates) {
    longitude = coordinates.longitude;
    latitude = coordinates.latitude;
    petalPoiId = coordinates.petalPoiId;
  }

  void updateFromActivity(Activity activity) {
    name = activity.title;
    type = activity.type;
    locationTag = activity.locationTag;
    description = activity.description;
    address = activity.address;
    final TicketInfo? info = activity.ticketInfo;
    ticketInfo = info == null || info.isEmpty ? null : info.copy();
  }

  void applyTo(Activity activity) {
    activity
      ..placeId = id
      ..title = name
      ..type = type
      ..locationTag = locationTag
      ..description = description
      ..address = address
      ..ticketInfo = ticketInfo?.copy();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    if (locationTag != null) 'locationTag': locationTag,
    if (description != null) 'description': description,
    if (address != null) 'address': address,
    if (hasCoordinates) 'longitude': longitude,
    if (hasCoordinates) 'latitude': latitude,
    if (hasCoordinates && petalPoiId != null) 'petalPoiId': petalPoiId,
    if (ticketInfo != null && !ticketInfo!.isEmpty)
      'ticketInfo': ticketInfo!.toJson(),
  };

  factory TripPlace.fromJson(Map<String, dynamic> json) {
    final ActivityType parsedType = ActivityType.values.firstWhere(
      (ActivityType type) => type.name == json['type'],
      orElse: () => ActivityType.location,
    );
    final ActivityType type = supportsActivityType(parsedType)
        ? parsedType
        : ActivityType.location;
    final Object? rawLongitude = json['longitude'];
    final Object? rawLatitude = json['latitude'];
    final double? longitude = rawLongitude is num && rawLongitude.isFinite
        ? rawLongitude.toDouble()
        : null;
    final double? latitude = rawLatitude is num && rawLatitude.isFinite
        ? rawLatitude.toDouble()
        : null;
    final bool validCoordinates =
        longitude != null &&
        latitude != null &&
        longitude >= -180 &&
        longitude <= 180 &&
        latitude >= -90 &&
        latitude <= 90;
    return TripPlace(
      id: json['id'] as String,
      name: json['name'] as String,
      type: type,
      locationTag: json['locationTag'] as String?,
      description: json['description'] as String?,
      address: json['address'] as String?,
      longitude: validCoordinates ? longitude : null,
      latitude: validCoordinates ? latitude : null,
      petalPoiId: validCoordinates ? json['petalPoiId'] as String? : null,
      ticketInfo: json['ticketInfo'] == null
          ? null
          : TicketInfo.fromJson(json['ticketInfo'] as Map<String, dynamic>),
    );
  }

  factory TripPlace.fromActivity(Activity activity, {required String id}) =>
      TripPlace(
        id: id,
        name: activity.title,
        type: activity.type,
        locationTag: activity.locationTag,
        description: activity.description,
        address: activity.address,
        ticketInfo: activity.ticketInfo,
      );
}

/// 预订/票务条目:机票、酒店、车票等,记录确认号(TripIt 式归集)。
class Booking {
  Booking({
    required this.id,
    required this.type,
    required this.title,
    this.provider,
    this.confirmationNo,
    this.start,
    this.end,
    this.note,
  });

  String id;
  BookingType type;
  String title;
  String? provider;
  String? confirmationNo;
  DateTime? start;
  DateTime? end;
  String? note;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'title': title,
    if (provider != null) 'provider': provider,
    if (confirmationNo != null) 'confirmationNo': confirmationNo,
    if (start != null) 'start': start!.toIso8601String(),
    if (end != null) 'end': end!.toIso8601String(),
    if (note != null) 'note': note,
  };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
    id: json['id'] as String,
    type: BookingType.values.firstWhere(
      (BookingType t) => t.name == json['type'],
      orElse: () => BookingType.other,
    ),
    title: json['title'] as String,
    provider: json['provider'] as String?,
    confirmationNo: json['confirmationNo'] as String?,
    start: json['start'] == null
        ? null
        : DateTime.parse(json['start'] as String),
    end: json['end'] == null ? null : DateTime.parse(json['end'] as String),
    note: json['note'] as String?,
  );
}

/// 旅行日记条目(Polarsteps 式记录)。
class JournalEntry {
  JournalEntry({
    required this.id,
    required this.dayIndex,
    required this.text,
    this.title,
    this.mood = Mood.happy,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String id;
  int dayIndex;
  String? title;
  String text;
  Mood mood;
  DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'dayIndex': dayIndex,
    if (title != null) 'title': title,
    'text': text,
    'mood': mood.name,
    'createdAt': createdAt.toIso8601String(),
  };

  factory JournalEntry.fromJson(Map<String, dynamic> json) => JournalEntry(
    id: json['id'] as String,
    dayIndex: json['dayIndex'] as int,
    title: json['title'] as String?,
    text: json['text'] as String,
    mood: Mood.values.firstWhere(
      (Mood m) => m.name == json['mood'],
      orElse: () => Mood.happy,
    ),
    createdAt: json['createdAt'] == null
        ? DateTime.now()
        : DateTime.parse(json['createdAt'] as String),
  );
}

/// 回忆中的媒体引用。只保存本地 URI 或平台媒体标识,不把二进制复制进备份。
class MediaReference {
  MediaReference({
    required this.id,
    required this.dayIndex,
    required this.uri,
    this.caption,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String id;
  int dayIndex;
  String uri;
  String? caption;
  DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'dayIndex': dayIndex,
    'uri': uri,
    if (caption != null) 'caption': caption,
    'createdAt': createdAt.toIso8601String(),
  };

  factory MediaReference.fromJson(Map<String, dynamic> json) => MediaReference(
    id: json['id'] as String,
    dayIndex: (json['dayIndex'] as num?)?.round() ?? 0,
    uri: json['uri'] as String,
    caption: json['caption'] as String?,
    createdAt: json['createdAt'] == null
        ? null
        : DateTime.parse(json['createdAt'] as String),
  );
}

class TripMilestone {
  TripMilestone({
    required this.id,
    required this.title,
    required this.dueDate,
    this.kind = MilestoneKind.custom,
    this.done = false,
    this.note,
  });

  String id;
  String title;
  DateTime dueDate;
  MilestoneKind kind;
  bool done;
  String? note;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'dueDate': dueDate.toIso8601String(),
    'kind': kind.name,
    'done': done,
    if (note != null) 'note': note,
  };

  factory TripMilestone.fromJson(Map<String, dynamic> json) => TripMilestone(
    id: json['id'] as String,
    title: json['title'] as String,
    dueDate: DateTime.parse(json['dueDate'] as String),
    kind: MilestoneKind.values.firstWhere(
      (MilestoneKind value) => value.name == json['kind'],
      orElse: () => MilestoneKind.custom,
    ),
    done: json['done'] as bool? ?? false,
    note: json['note'] as String?,
  );
}

enum TripStatus { upcoming, ongoing, ended }

class Trip {
  Trip({
    required this.id,
    required this.title,
    required this.destination,
    required this.startDate,
    required this.endDate,
    this.note = '',
    this.budget,
    List<Activity> activities = const [],
    List<String> attractionPlaceIds = const [],
    Map<int, List<String>> dayActivityOrder = const {},
    List<TripPlace> legacyPlaces = const [],
    List<Todo> todos = const [],
    List<PackItem> packing = const [],
    List<Expense> expenses = const [],
    List<Booking> bookings = const [],
    List<JournalEntry> journal = const [],
    List<MediaReference> media = const [],
    List<TripMilestone> milestones = const [],
    List<Settlement> settlements = const [],
    List<CurrencyRate> currencyRates = const [],
    List<TravelDocument> documents = const [],
    List<EmergencyContact> emergencyContacts = const [],
    List<String> members = const [],
  }) : activities = List<Activity>.of(activities),
       attractionPlaceIds = List<String>.of(attractionPlaceIds),
       dayActivityOrder = <int, List<String>>{
         for (final MapEntry<int, List<String>> entry
             in dayActivityOrder.entries)
           entry.key: List<String>.of(entry.value),
       },
       legacyPlaces = List<TripPlace>.of(legacyPlaces),
       todos = List<Todo>.of(todos),
       packing = List<PackItem>.of(packing),
       expenses = List<Expense>.of(expenses),
       bookings = List<Booking>.of(bookings),
       journal = List<JournalEntry>.of(journal),
       media = List<MediaReference>.of(media),
       milestones = List<TripMilestone>.of(milestones),
       settlements = List<Settlement>.of(settlements),
       currencyRates = List<CurrencyRate>.of(currencyRates),
       documents = List<TravelDocument>.of(documents),
       emergencyContacts = List<EmergencyContact>.of(emergencyContacts),
       members = List<String>.of(members);

  String id;
  String title;
  String destination;
  DateTime startDate;
  DateTime endDate;
  String note;
  double? budget;
  List<Activity> activities;
  final List<String> attractionPlaceIds;
  final Map<int, List<String>> dayActivityOrder;

  /// Temporary migration data from backups with a per-trip place catalogue.
  final List<TripPlace> legacyPlaces;
  List<Todo> todos;
  List<PackItem> packing;
  List<Expense> expenses;
  List<Booking> bookings;
  List<JournalEntry> journal;
  List<MediaReference> media;
  List<TripMilestone> milestones;
  List<Settlement> settlements;
  List<CurrencyRate> currencyRates;
  List<TravelDocument> documents;
  List<EmergencyContact> emergencyContacts;
  List<String> members;

  int get dayCount => endDate.difference(startDate).inDays + 1;

  TripStatus get status => statusOn(DateTime.now());

  /// Trip dates are inclusive calendar dates, independent of time of day.
  TripStatus statusOn(DateTime date) {
    final DateTime today = date.withoutTime();
    if (today.isBefore(startDate.withoutTime())) return TripStatus.upcoming;
    if (today.isAfter(endDate.withoutTime())) return TripStatus.ended;
    return TripStatus.ongoing;
  }

  bool get isUpcoming => status == TripStatus.upcoming;

  int get daysUntilStart =>
      startDate.withoutTime().difference(DateTime.now().withoutTime()).inDays;

  List<Activity> activitiesOf(int dayIndex) =>
      activities.where((a) => a.dayIndex == dayIndex).toList();

  int get doneActivityCount => activities.where((a) => a.done).length;

  double get spent => expenses.fold<double>(
    0,
    (double sum, Expense expense) => sum + expense.amount,
  );

  double? get remaining => budget == null ? null : budget! - spent;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'destination': destination,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'note': note,
    'budget': budget,
    'activities': activities.map((a) => a.toJson()).toList(),
    if (attractionPlaceIds.isNotEmpty)
      'attractionPlaceIds': List<String>.of(attractionPlaceIds),
    if (dayActivityOrder.isNotEmpty)
      'dayActivityOrder': <String, dynamic>{
        for (final MapEntry<int, List<String>> entry
            in dayActivityOrder.entries)
          entry.key.toString(): List<String>.of(entry.value),
      },
    if (legacyPlaces.isNotEmpty)
      'places': legacyPlaces.map((p) => p.toJson()).toList(),
    'todos': todos.map((t) => t.toJson()).toList(),
    'packing': packing.map((p) => p.toJson()).toList(),
    'expenses': expenses.map((e) => e.toJson()).toList(),
    'bookings': bookings.map((b) => b.toJson()).toList(),
    'journal': journal.map((j) => j.toJson()).toList(),
    'media': media.map((m) => m.toJson()).toList(),
    'milestones': milestones.map((m) => m.toJson()).toList(),
    'settlements': settlements.map((s) => s.toJson()).toList(),
    'currencyRates': currencyRates.map((r) => r.toJson()).toList(),
    'documents': documents.map((d) => d.toJson()).toList(),
    'emergencyContacts': emergencyContacts.map((c) => c.toJson()).toList(),
    'members': members,
  };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id: json['id'] as String,
    title: json['title'] as String,
    destination: json['destination'] as String,
    startDate: DateTime.parse(json['startDate'] as String),
    endDate: DateTime.parse(json['endDate'] as String),
    note: json['note'] as String? ?? '',
    budget: (json['budget'] as num?)?.toDouble(),
    activities: (json['activities'] as List<dynamic>? ?? [])
        .map((a) => Activity.fromJson(a as Map<String, dynamic>))
        .toList(),
    attractionPlaceIds: (json['attractionPlaceIds'] as List<dynamic>? ?? [])
        .cast<String>(),
    dayActivityOrder: <int, List<String>>{
      for (final MapEntry<String, dynamic> entry
          in (json['dayActivityOrder'] as Map<String, dynamic>? ??
                  const <String, dynamic>{})
              .entries)
        int.parse(entry.key): List<String>.from(entry.value as List<dynamic>),
    },
    legacyPlaces: (json['places'] as List<dynamic>? ?? [])
        .map((p) => TripPlace.fromJson(p as Map<String, dynamic>))
        .toList(),
    todos: (json['todos'] as List<dynamic>? ?? [])
        .map((t) => Todo.fromJson(t as Map<String, dynamic>))
        .toList(),
    packing: (json['packing'] as List<dynamic>? ?? [])
        .map((p) => PackItem.fromJson(p as Map<String, dynamic>))
        .toList(),
    expenses: (json['expenses'] as List<dynamic>? ?? [])
        .map((e) => Expense.fromJson(e as Map<String, dynamic>))
        .toList(),
    bookings: (json['bookings'] as List<dynamic>? ?? [])
        .map((b) => Booking.fromJson(b as Map<String, dynamic>))
        .toList(),
    journal: (json['journal'] as List<dynamic>? ?? [])
        .map((j) => JournalEntry.fromJson(j as Map<String, dynamic>))
        .toList(),
    media: (json['media'] as List<dynamic>? ?? [])
        .map((m) => MediaReference.fromJson(m as Map<String, dynamic>))
        .toList(),
    milestones: (json['milestones'] as List<dynamic>? ?? [])
        .map((m) => TripMilestone.fromJson(m as Map<String, dynamic>))
        .toList(),
    settlements: (json['settlements'] as List<dynamic>? ?? [])
        .map((s) => Settlement.fromJson(s as Map<String, dynamic>))
        .toList(),
    currencyRates: (json['currencyRates'] as List<dynamic>? ?? [])
        .map((r) => CurrencyRate.fromJson(r as Map<String, dynamic>))
        .toList(),
    documents: (json['documents'] as List<dynamic>? ?? [])
        .map((d) => TravelDocument.fromJson(d as Map<String, dynamic>))
        .toList(),
    emergencyContacts: (json['emergencyContacts'] as List<dynamic>? ?? [])
        .map((c) => EmergencyContact.fromJson(c as Map<String, dynamic>))
        .toList(),
    members: (json['members'] as List<dynamic>? ?? <dynamic>[])
        .map((dynamic m) => m as String)
        .toList(),
  );
}

/// 可复用的完整行程快照,用于模板和复制行程。
class TripTemplate {
  TripTemplate({required this.id, required this.name, required this.snapshot});

  String id;
  String name;
  Trip snapshot;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'snapshot': snapshot.toJson(),
  };

  factory TripTemplate.fromJson(Map<String, dynamic> json) => TripTemplate(
    id: json['id'] as String,
    name: json['name'] as String,
    snapshot: Trip.fromJson(json['snapshot'] as Map<String, dynamic>),
  );
}

/// 目的地库条目:发现页展示 + 智能体生成行程的素材。
class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.region,
    required this.tags,
    required this.summary,
    required this.bestSeason,
    required this.suggestedDays,
    required this.highlights,
    required this.dailyPlan,
    this.food = const <String>[],
    this.tips = const <String>[],
  });

  final String id;
  final String name;
  final String region;
  final List<String> tags;
  final String summary;
  final String bestSeason;
  final int suggestedDays;
  final List<String> highlights;

  /// 每天的行程模板(景点名序列),生成行程时按天填入。
  final List<List<String>> dailyPlan;

  /// 必吃美食(目的地详情展示)。
  final List<String> food;

  /// 实用贴士(交通/避坑等)。
  final List<String> tips;
}

extension DateOnly on DateTime {
  DateTime withoutTime() => DateTime(year, month, day);
}
