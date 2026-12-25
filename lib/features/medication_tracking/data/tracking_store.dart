import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_client.dart';
import '../../../core/localization/app_language.dart';

// ---------------------------------------------------------------------
// Shared date helpers for the tracking / wristband screens.
// ---------------------------------------------------------------------

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String trackingFormatDate(DateTime d) =>
    '${d.day} ${_months[d.month - 1]} ${d.year}';

String trackingFormatDateTime(DateTime d) {
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  final suffix = d.hour < 12 ? 'AM' : 'PM';
  return '${trackingFormatDate(d)} · $hour:$minute $suffix';
}

String trackingRelative(DateTime time, DateTime now) {
  final diff = time.difference(now);
  final abs = diff.abs();
  final amount = switch (abs) {
    final d when d.inDays >= 1 => '${d.inDays}d',
    final d when d.inHours >= 1 => '${d.inHours}h',
    final d => '${d.inMinutes}m',
  };
  return diff.isNegative ? '$amount ago' : 'in $amount';
}

// ---------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------

class TrackedPatient {
  const TrackedPatient({
    required this.id,
    required this.mrn,
    required this.fullName,
    required this.wardId,
    required this.allergies,
    this.wristbandId,
    this.isActive = true,
  });

  final String id;
  final String mrn;
  final String fullName;
  final String wardId;
  final List<String> allergies; // lower-case allergen groups
  final String? wristbandId;
  final bool isActive;

  bool hasAllergyTo(String allergenGroup) =>
      allergies.contains(allergenGroup.trim().toLowerCase());

  TrackedPatient copyWith({String? wristbandId, bool clearWristband = false}) =>
      TrackedPatient(
        id: id,
        mrn: mrn,
        fullName: fullName,
        wardId: wardId,
        allergies: allergies,
        wristbandId: clearWristband ? null : (wristbandId ?? this.wristbandId),
        isActive: isActive,
      );
}

class TrackedMedication {
  const TrackedMedication({
    required this.id,
    required this.name,
    required this.strength,
    required this.form,
    required this.allergenGroup,
    required this.availableQuantity,
    required this.reservedQuantity,
  });

  final String id;
  final String name;
  final String strength;
  final String form;
  final String allergenGroup;
  final int availableQuantity;
  final int reservedQuantity;

  TrackedMedication copyWith({int? availableQuantity, int? reservedQuantity}) =>
      TrackedMedication(
        id: id,
        name: name,
        strength: strength,
        form: form,
        allergenGroup: allergenGroup,
        availableQuantity: availableQuantity ?? this.availableQuantity,
        reservedQuantity: reservedQuantity ?? this.reservedQuantity,
      );
}

class SmartWristband {
  const SmartWristband({
    required this.id,
    required this.serialNumber,
    required this.batteryPercent,
    required this.connected,
    this.patientId,
    this.lastSeenAt,
  });

  final String id;
  final String serialNumber;
  final int batteryPercent;
  final bool connected;
  final String? patientId;
  final DateTime? lastSeenAt;

  SmartWristband copyWith({
    bool? connected,
    String? patientId,
    bool clearPatient = false,
    DateTime? lastSeenAt,
  }) => SmartWristband(
    id: id,
    serialNumber: serialNumber,
    batteryPercent: batteryPercent,
    connected: connected ?? this.connected,
    patientId: clearPatient ? null : (patientId ?? this.patientId),
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
  );
}

enum TreatmentStatus { atPharmacy, withNurse, onHold, completed, cancelled }

extension TreatmentStatusX on TreatmentStatus {
  String get label {
    if (LanguageController.instance.isArabic) {
      return switch (this) {
        TreatmentStatus.atPharmacy => 'لدى الصيدلية',
        TreatmentStatus.withNurse => 'مؤكد — لدى الممرض',
        TreatmentStatus.onHold => 'موقوف مؤقتاً',
        TreatmentStatus.completed => 'مكتمل',
        TreatmentStatus.cancelled => 'ملغي',
      };
    }
    return switch (this) {
      TreatmentStatus.atPharmacy => 'At pharmacy',
      TreatmentStatus.withNurse => 'Confirmed — with nurse',
      TreatmentStatus.onHold => 'On hold',
      TreatmentStatus.completed => 'Completed',
      TreatmentStatus.cancelled => 'Cancelled',
    };
  }
}

enum DoseOutcome { administered, refused, missed }

class TreatmentOrder {
  const TreatmentOrder({
    required this.id,
    required this.patientId,
    required this.medicationId,
    required this.doseAmount,
    required this.quantityTotal,
    this.dosesGiven = 0,
    this.dosesSkipped = 0,
    required this.intervalHours,
    required this.frequencyLabel,
    required this.route,
    required this.prescribedById,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.firstDoseAt,
    required this.nextDoseAt,
    this.pharmacyConfirmedById,
    this.pharmacyConfirmedAt,
    this.lastDoseAt,
    this.greenUntilNextDose = false,
    this.needsFollowUp = false,
    this.notes = '',
  });

  final String id;
  final String patientId;
  final String medicationId;
  final String doseAmount;
  final int quantityTotal;
  final int dosesGiven;
  final int dosesSkipped;
  final int intervalHours;
  final String frequencyLabel;
  final String route;
  final String prescribedById;
  final String priority; // Routine | Urgent | STAT
  final TreatmentStatus status;
  final DateTime createdAt;
  final DateTime firstDoseAt;
  final DateTime nextDoseAt;
  final String? pharmacyConfirmedById;
  final DateTime? pharmacyConfirmedAt;
  final DateTime? lastDoseAt;

  /// Set when a dose was administered: the wristband glows green from
  /// the confirmation until the next scheduled dose.
  final bool greenUntilNextDose;
  final bool needsFollowUp;
  final String notes;

  int get dosesRemaining => quantityTotal - dosesGiven - dosesSkipped;
  int get nextDoseNumber => dosesGiven + dosesSkipped + 1;

  TreatmentOrder copyWith({
    TreatmentStatus? status,
    int? dosesGiven,
    int? dosesSkipped,
    DateTime? nextDoseAt,
    String? pharmacyConfirmedById,
    DateTime? pharmacyConfirmedAt,
    DateTime? lastDoseAt,
    bool? greenUntilNextDose,
    bool? needsFollowUp,
  }) => TreatmentOrder(
    id: id,
    patientId: patientId,
    medicationId: medicationId,
    doseAmount: doseAmount,
    quantityTotal: quantityTotal,
    dosesGiven: dosesGiven ?? this.dosesGiven,
    dosesSkipped: dosesSkipped ?? this.dosesSkipped,
    intervalHours: intervalHours,
    frequencyLabel: frequencyLabel,
    route: route,
    prescribedById: prescribedById,
    priority: priority,
    status: status ?? this.status,
    createdAt: createdAt,
    firstDoseAt: firstDoseAt,
    nextDoseAt: nextDoseAt ?? this.nextDoseAt,
    pharmacyConfirmedById: pharmacyConfirmedById ?? this.pharmacyConfirmedById,
    pharmacyConfirmedAt: pharmacyConfirmedAt ?? this.pharmacyConfirmedAt,
    lastDoseAt: lastDoseAt ?? this.lastDoseAt,
    greenUntilNextDose: greenUntilNextDose ?? this.greenUntilNextDose,
    needsFollowUp: needsFollowUp ?? this.needsFollowUp,
    notes: notes,
  );
}

enum TreatmentAction {
  prescribed,
  pharmacyConfirmed,
  clarificationRequested,
  resumed,
  cancelled,
  doseAdministered,
  doseRefused,
  doseMissed,
}

extension TreatmentActionX on TreatmentAction {
  String get label {
    if (LanguageController.instance.isArabic) {
      return switch (this) {
        TreatmentAction.prescribed => 'وصفه الطبيب',
        TreatmentAction.pharmacyConfirmed => 'أكّدت الصيدلية التوفر',
        TreatmentAction.clarificationRequested => 'طُلب استيضاح',
        TreatmentAction.resumed => 'استأنفه الطبيب',
        TreatmentAction.cancelled => 'ألغاه الطبيب',
        TreatmentAction.doseAdministered => 'أعطى الممرض الجرعة',
        TreatmentAction.doseRefused => 'رفض المريض الجرعة',
        TreatmentAction.doseMissed => 'فاتت الجرعة',
      };
    }
    return switch (this) {
      TreatmentAction.prescribed => 'Prescribed by doctor',
      TreatmentAction.pharmacyConfirmed => 'Pharmacy confirmed availability',
      TreatmentAction.clarificationRequested => 'Clarification requested',
      TreatmentAction.resumed => 'Resumed by doctor',
      TreatmentAction.cancelled => 'Cancelled by doctor',
      TreatmentAction.doseAdministered => 'Dose administered by nurse',
      TreatmentAction.doseRefused => 'Dose refused',
      TreatmentAction.doseMissed => 'Dose missed',
    };
  }
}

class AuditStep {
  const AuditStep({
    required this.id,
    required this.orderId,
    required this.actorId,
    required this.actorRoleName,
    required this.action,
    this.fromStatus,
    this.toStatus,
    this.reason,
    required this.createdAt,
  });

  final String id;
  final String orderId;
  final String actorId;
  final String actorRoleName;
  final TreatmentAction action;
  final TreatmentStatus? fromStatus;
  final TreatmentStatus? toStatus;
  final String? reason;
  final DateTime createdAt;
}

/// What the patient's smart-wristband light is doing right now.
enum WristbandLight {
  off,
  atPharmacy, // amber pulsing — with pharmacy
  readyForNurse, // teal steady — confirmed, waiting for nurse
  doseGivenGreen, // green steady — dose given, glows until next dose
  dueSoon, // amber steady — next dose within 15 minutes
  overdue, // red pulsing — dose overdue
  followUp, // red steady — refused/missed, doctor must review
}

extension WristbandLightX on WristbandLight {
  String get label {
    if (LanguageController.instance.isArabic) {
      return switch (this) {
        WristbandLight.off => 'متوقف',
        WristbandLight.atPharmacy => 'لدى الصيدلية',
        WristbandLight.readyForNurse => 'جاهز للممرض',
        WristbandLight.doseGivenGreen => 'أخضر — أُعطيت الجرعة',
        WristbandLight.dueSoon => 'الجرعة مستحقة قريباً',
        WristbandLight.overdue => 'متأخرة',
        WristbandLight.followUp => 'تحتاج متابعة',
      };
    }
    return switch (this) {
      WristbandLight.off => 'Off',
      WristbandLight.atPharmacy => 'At pharmacy',
      WristbandLight.readyForNurse => 'Ready for nurse',
      WristbandLight.doseGivenGreen => 'Green — dose given',
      WristbandLight.dueSoon => 'Dose due soon',
      WristbandLight.overdue => 'Overdue',
      WristbandLight.followUp => 'Needs follow-up',
    };
  }
}

// ---------------------------------------------------------------------
// Store: seed + workflow mutations + light derivation.
// Frontend phase: in-memory demo store shared by the Medication
// Tracking and Smart Wristbands screens. The backend phase replaces
// it with an API client behind the same surface.
// ---------------------------------------------------------------------

// JSON adapters used after a successful backend login. Keeping these here
// lets the existing screens consume the same models in demo and API modes.
List<Map<String, dynamic>> _jsonList(dynamic value) {
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((entry) => Map<String, dynamic>.from(entry))
      .toList();
}

DateTime _jsonDate(dynamic value, [DateTime? fallback]) =>
    DateTime.tryParse(value?.toString() ?? '') ?? fallback ?? DateTime.now();

DateTime? _jsonNullableDate(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString());

TrackedPatient _patientFromJson(Map<String, dynamic> json) => TrackedPatient(
  id: json['id'] as String? ?? '',
  mrn: json['mrn'] as String? ?? '',
  fullName: json['fullName'] as String? ?? '',
  wardId: json['wardId'] as String? ?? '',
  allergies: (json['allergies'] as List? ?? const [])
      .map((entry) => entry.toString())
      .toList(),
  wristbandId: json['wristbandId'] as String?,
  isActive: json['isActive'] as bool? ?? true,
);

TrackedMedication _medicationFromJson(Map<String, dynamic> json) =>
    TrackedMedication(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      strength: json['strength'] as String? ?? '',
      form: json['form'] as String? ?? '',
      allergenGroup: json['allergenGroup'] as String? ?? '',
      availableQuantity: json['availableQuantity'] as int? ?? 0,
      reservedQuantity: json['reservedQuantity'] as int? ?? 0,
    );

SmartWristband _wristbandFromJson(Map<String, dynamic> json) => SmartWristband(
  id: json['id'] as String? ?? '',
  serialNumber: json['serialNumber'] as String? ?? '',
  batteryPercent: json['batteryPercent'] as int? ?? 0,
  connected: json['connected'] as bool? ?? false,
  patientId: json['patientId'] as String?,
  lastSeenAt: _jsonNullableDate(json['lastSeenAt']),
);

TreatmentStatus _statusFromJson(dynamic value) =>
    TreatmentStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => TreatmentStatus.atPharmacy,
    );

TreatmentStatus? _nullableStatusFromJson(dynamic value) =>
    value == null ? null : _statusFromJson(value);

TreatmentOrder _orderFromJson(Map<String, dynamic> json) => TreatmentOrder(
  id: json['id'] as String? ?? '',
  patientId: json['patientId'] as String? ?? '',
  medicationId: json['medicationId'] as String? ?? '',
  doseAmount: json['doseAmount'] as String? ?? '',
  quantityTotal: json['quantityTotal'] as int? ?? 0,
  dosesGiven: json['dosesGiven'] as int? ?? 0,
  dosesSkipped: json['dosesSkipped'] as int? ?? 0,
  intervalHours: json['intervalHours'] as int? ?? 8,
  frequencyLabel: json['frequencyLabel'] as String? ?? '',
  route: json['route'] as String? ?? '',
  prescribedById: json['prescribedById'] as String? ?? '',
  priority: json['priority'] as String? ?? 'Routine',
  status: _statusFromJson(json['status']),
  createdAt: _jsonDate(json['createdAt']),
  firstDoseAt: _jsonDate(json['firstDoseAt']),
  nextDoseAt: _jsonDate(json['nextDoseAt']),
  pharmacyConfirmedById: json['pharmacyConfirmedById'] as String?,
  pharmacyConfirmedAt: _jsonNullableDate(json['pharmacyConfirmedAt']),
  lastDoseAt: _jsonNullableDate(json['lastDoseAt']),
  greenUntilNextDose: json['greenUntilNextDose'] as bool? ?? false,
  needsFollowUp: json['needsFollowUp'] as bool? ?? false,
  notes: json['notes'] as String? ?? '',
);

AuditStep _stepFromJson(Map<String, dynamic> json) => AuditStep(
  id: json['id'] as String? ?? '',
  orderId: json['orderId'] as String? ?? '',
  actorId: json['actorId'] as String? ?? '',
  actorRoleName: json['actorRoleName'] as String? ?? '',
  action: TreatmentAction.values.firstWhere(
    (action) => action.name == json['action'],
    orElse: () => TreatmentAction.prescribed,
  ),
  fromStatus: _nullableStatusFromJson(json['fromStatus']),
  toStatus: _nullableStatusFromJson(json['toStatus']),
  reason: json['reason'] as String?,
  createdAt: _jsonDate(json['createdAt']),
);

class TrackingStore extends ChangeNotifier {
  TrackingStore._() {
    resetDemo(notify: false);
  }

  static final TrackingStore instance = TrackingStore._();

  List<TrackedPatient> patients = [];
  List<TrackedMedication> medications = [];
  List<SmartWristband> wristbands = [];
  List<TreatmentOrder> orders = [];
  final List<AuditStep> _steps = [];

  /// Newest first.
  List<AuditStep> get steps => List.unmodifiable(_steps.reversed);

  List<AuditStep> stepsForOrder(String orderId) =>
      _steps.where((s) => s.orderId == orderId).toList();

  /// Replaces the local demo snapshot with the authoritative backend data.
  void applySnapshot(Map<String, dynamic> snapshot) {
    patients = _jsonList(snapshot['patients']).map(_patientFromJson).toList();
    medications = _jsonList(snapshot['medications'])
        .map(_medicationFromJson)
        .toList();
    wristbands = _jsonList(snapshot['wristbands'])
        .map(_wristbandFromJson)
        .toList();
    orders = _jsonList(snapshot['orders']).map(_orderFromJson).toList();
    _steps
      ..clear()
      ..addAll(
        _jsonList(snapshot['auditSteps'] ?? snapshot['steps'])
            .map(_stepFromJson),
      );
    notifyListeners();
  }

  void _runBackend(Future<void> Function() action) {
    if (!ApiClient.instance.isBackendSession) return;
    unawaited(() async {
      try {
        await action();
      } catch (_) {
        // A reachable server is authoritative; an offline server is retried
        // on the next successful login.
        try {
          final snapshot = await ApiClient.instance.bootstrap();
          applySnapshot(snapshot);
        } catch (_) {
          // Keep the optimistic demo state while offline.
        }
      }
    }());
  }

  // ------------------------------------------------------------ lookups

  TrackedPatient? patientById(String? id) => _find(patients, (p) => p.id == id);
  TrackedMedication? medicationById(String? id) =>
      _find(medications, (m) => m.id == id);
  TreatmentOrder? orderById(String? id) => _find(orders, (o) => o.id == id);
  SmartWristband? wristbandById(String? id) =>
      _find(wristbands, (w) => w.id == id);

  SmartWristband? wristbandForPatient(String patientId) =>
      wristbandById(patientById(patientId)?.wristbandId);

  T? _find<T>(Iterable<T> items, bool Function(T) test) {
    for (final item in items) {
      if (test(item)) return item;
    }
    return null;
  }

  // ------------------------------------------------------------ SLA

  static Duration pharmacySlaFor(String priority) => switch (priority) {
    'STAT' => const Duration(minutes: 5),
    'Urgent' => const Duration(minutes: 15),
    _ => const Duration(minutes: 30),
  };

  static bool isPharmacyOverdue(TreatmentOrder order, DateTime now) =>
      order.status == TreatmentStatus.atPharmacy &&
      now.isAfter(order.createdAt.add(pharmacySlaFor(order.priority)));

  static bool isDoseOverdue(TreatmentOrder order, DateTime now) =>
      order.status == TreatmentStatus.withNurse &&
      now.isAfter(order.nextDoseAt.add(const Duration(minutes: 30)));

  // ------------------------------------------------------------ light

  static WristbandLight lightForOrder(TreatmentOrder order, DateTime now) {
    return switch (order.status) {
      TreatmentStatus.completed ||
      TreatmentStatus.cancelled => WristbandLight.off,
      TreatmentStatus.atPharmacy ||
      TreatmentStatus.onHold => WristbandLight.atPharmacy,
      TreatmentStatus.withNurse =>
        order.needsFollowUp
            ? WristbandLight.followUp
            : isDoseOverdue(order, now)
            ? WristbandLight.overdue
            : (order.greenUntilNextDose && now.isBefore(order.nextDoseAt))
            ? WristbandLight.doseGivenGreen
            : !order.nextDoseAt.isAfter(now.add(const Duration(minutes: 15)))
            ? WristbandLight.dueSoon
            : WristbandLight.readyForNurse,
    };
  }

  WristbandLight lightForPatient(String patientId, DateTime now) {
    final open =
        orders
            .where(
              (o) =>
                  o.patientId == patientId &&
                  o.status != TreatmentStatus.completed &&
                  o.status != TreatmentStatus.cancelled,
            )
            .toList()
          ..sort((a, b) => a.nextDoseAt.compareTo(b.nextDoseAt));
    if (open.isEmpty) return WristbandLight.off;
    return lightForOrder(open.first, now);
  }

  int lightCount(WristbandLight light, DateTime now) =>
      orders.where((o) => lightForOrder(o, now) == light).length;

  // ------------------------------------------------------------ queues

  List<TreatmentOrder> get pharmacyQueue {
    final queue =
        orders.where((o) => o.status == TreatmentStatus.atPharmacy).toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return queue;
  }

  List<TreatmentOrder> get nurseQueue {
    final queue =
        orders.where((o) => o.status == TreatmentStatus.withNurse).toList()
          ..sort((a, b) => a.nextDoseAt.compareTo(b.nextDoseAt));
    return queue;
  }

  // ------------------------------------------------------------ mutations

  TreatmentOrder createTreatment({
    required String patientId,
    required String medicationId,
    required String doseAmount,
    required int quantityTotal,
    required int intervalHours,
    required String frequencyLabel,
    required String route,
    required String priority,
    required DateTime firstDoseAt,
    required String notes,
    required String actorId,
    required String actorRoleName,
  }) {
    final now = DateTime.now();
    final order = TreatmentOrder(
      id: _nextId('TRK-2026', orders.map((o) => o.id)),
      patientId: patientId,
      medicationId: medicationId,
      doseAmount: doseAmount,
      quantityTotal: quantityTotal,
      intervalHours: intervalHours,
      frequencyLabel: frequencyLabel,
      route: route,
      prescribedById: actorId,
      priority: priority,
      status: TreatmentStatus.atPharmacy,
      createdAt: now,
      firstDoseAt: firstDoseAt,
      nextDoseAt: firstDoseAt,
      notes: notes,
    );
    orders.add(order);
    _append(
      order.id,
      actorId,
      actorRoleName,
      TreatmentAction.prescribed,
      null,
      TreatmentStatus.atPharmacy,
      null,
      now,
    );
    _runBackend(() async {
      await ApiClient.instance.createOrder(
        id: order.id,
        patientId: order.patientId,
        medicationId: order.medicationId,
        doseAmount: order.doseAmount,
        quantityTotal: order.quantityTotal,
        intervalHours: order.intervalHours,
        frequencyLabel: order.frequencyLabel,
        route: order.route,
        priority: order.priority,
        firstDoseAt: order.firstDoseAt,
        notes: order.notes,
      );
    });
    notifyListeners();
    return order;
  }

  /// Pharmacist confirms the medication is available and reserves stock.
  bool confirmPharmacy(
    String orderId, {
    required String actorId,
    required String actorRoleName,
  }) {
    final i = orders.indexWhere((o) => o.id == orderId);
    if (i < 0) return false;
    final order = orders[i];
    if (order.status != TreatmentStatus.atPharmacy &&
        order.status != TreatmentStatus.onHold) {
      return false;
    }
    final medIndex = medications.indexWhere((m) => m.id == order.medicationId);
    if (medIndex < 0) return false;
    final med = medications[medIndex];
    if (med.availableQuantity < order.quantityTotal) return false;

    medications[medIndex] = med.copyWith(
      availableQuantity: med.availableQuantity - order.quantityTotal,
      reservedQuantity: med.reservedQuantity + order.quantityTotal,
    );
    orders[i] = order.copyWith(
      status: TreatmentStatus.withNurse,
      pharmacyConfirmedById: actorId,
      pharmacyConfirmedAt: DateTime.now(),
    );
    _append(
      orderId,
      actorId,
      actorRoleName,
      TreatmentAction.pharmacyConfirmed,
      order.status,
      TreatmentStatus.withNurse,
      null,
      DateTime.now(),
    );
    _runBackend(() async {
      await ApiClient.instance.confirmPharmacy(orderId);
    });
    notifyListeners();
    return true;
  }

  void putOnHold(
    String orderId,
    String reason, {
    required String actorId,
    required String actorRoleName,
  }) {
    final i = orders.indexWhere((o) => o.id == orderId);
    if (i < 0) return;
    final from = orders[i].status;
    orders[i] = orders[i].copyWith(status: TreatmentStatus.onHold);
    _append(
      orderId,
      actorId,
      actorRoleName,
      TreatmentAction.clarificationRequested,
      from,
      TreatmentStatus.onHold,
      reason,
      DateTime.now(),
    );
    _runBackend(() async {
      await ApiClient.instance.holdOrder(orderId, reason);
    });
    notifyListeners();
  }

  void resumeTreatment(
    String orderId, {
    required String actorId,
    required String actorRoleName,
  }) {
    final i = orders.indexWhere((o) => o.id == orderId);
    if (i < 0 || orders[i].status != TreatmentStatus.onHold) return;
    orders[i] = orders[i].copyWith(status: TreatmentStatus.atPharmacy);
    _append(
      orderId,
      actorId,
      actorRoleName,
      TreatmentAction.resumed,
      TreatmentStatus.onHold,
      TreatmentStatus.atPharmacy,
      null,
      DateTime.now(),
    );
    _runBackend(() async {
      await ApiClient.instance.resumeOrder(orderId);
    });
    notifyListeners();
  }

  void cancelTreatment(
    String orderId,
    String reason, {
    required String actorId,
    required String actorRoleName,
  }) {
    final i = orders.indexWhere((o) => o.id == orderId);
    if (i < 0) return;
    final order = orders[i];
    if (order.status == TreatmentStatus.cancelled ||
        order.status == TreatmentStatus.completed) {
      return;
    }
    if (order.status == TreatmentStatus.withNurse) {
      final medIndex = medications.indexWhere(
        (m) => m.id == order.medicationId,
      );
      if (medIndex >= 0) {
        final med = medications[medIndex];
        medications[medIndex] = med.copyWith(
          availableQuantity: med.availableQuantity + order.dosesRemaining,
          reservedQuantity: med.reservedQuantity - order.dosesRemaining,
        );
      }
    }
    orders[i] = order.copyWith(
      status: TreatmentStatus.cancelled,
      greenUntilNextDose: false,
    );
    _append(
      orderId,
      actorId,
      actorRoleName,
      TreatmentAction.cancelled,
      order.status,
      TreatmentStatus.cancelled,
      reason,
      DateTime.now(),
    );
    _runBackend(() async {
      await ApiClient.instance.cancelOrder(orderId, reason);
    });
    notifyListeners();
  }

  /// Nurse records one dose attempt at the bedside. Administered doses
  /// turn the wristband green until the next scheduled dose; refused /
  /// missed doses flag doctor follow-up (red steady).
  void recordDose(
    String orderId,
    DoseOutcome outcome, {
    String? reason,
    required String actorId,
    required String actorRoleName,
  }) {
    final i = orders.indexWhere((o) => o.id == orderId);
    if (i < 0) return;
    final order = orders[i];
    if (order.status != TreatmentStatus.withNurse) return;

    final administered = outcome == DoseOutcome.administered;
    final given = order.dosesGiven + (administered ? 1 : 0);
    final skipped = order.dosesSkipped + (administered ? 0 : 1);
    final finished = given + skipped >= order.quantityTotal;
    final now = DateTime.now();

    orders[i] = order.copyWith(
      dosesGiven: given,
      dosesSkipped: skipped,
      status: finished ? TreatmentStatus.completed : order.status,
      needsFollowUp: !administered,
      greenUntilNextDose: administered && !finished,
      lastDoseAt: administered ? now : order.lastDoseAt,
      nextDoseAt: finished
          ? order.nextDoseAt
          : order.nextDoseAt.add(Duration(hours: order.intervalHours)),
    );

    final medIndex = medications.indexWhere((m) => m.id == order.medicationId);
    if (medIndex >= 0) {
      final med = medications[medIndex];
      medications[medIndex] = med.copyWith(
        availableQuantity: outcome == DoseOutcome.refused
            ? med.availableQuantity + 1
            : med.availableQuantity,
        reservedQuantity: med.reservedQuantity - 1,
      );
    }

    _append(
      orderId,
      actorId,
      actorRoleName,
      switch (outcome) {
        DoseOutcome.administered => TreatmentAction.doseAdministered,
        DoseOutcome.refused => TreatmentAction.doseRefused,
        DoseOutcome.missed => TreatmentAction.doseMissed,
      },
      order.status,
      orders[i].status,
      reason,
      now,
    );
    _runBackend(() async {
      await ApiClient.instance.recordDose(
        orderId,
        outcome.name,
        reason: reason,
      );
    });
    notifyListeners();
  }

  void toggleWristbandConnection(String wristbandId) {
    final i = wristbands.indexWhere((w) => w.id == wristbandId);
    if (i < 0) return;
    final band = wristbands[i];
    final connecting = !band.connected;
    wristbands[i] = band.copyWith(
      connected: connecting,
      lastSeenAt: connecting ? DateTime.now() : band.lastSeenAt,
    );
    _runBackend(() async {
      await ApiClient.instance.setWristbandConnection(wristbandId, connecting);
    });
    notifyListeners();
  }

  /// Links a wristband to a patient (or unlinks with null), keeping the
  /// patient-side link in sync.
  void linkWristband(String wristbandId, String? patientId) {
    final bi = wristbands.indexWhere((w) => w.id == wristbandId);
    if (bi < 0) return;
    final previousPatientId = wristbands[bi].patientId;
    if (previousPatientId != null && previousPatientId != patientId) {
      final pi = patients.indexWhere((p) => p.id == previousPatientId);
      if (pi >= 0 && patients[pi].wristbandId == wristbandId) {
        patients[pi] = patients[pi].copyWith(clearWristband: true);
      }
    }
    wristbands[bi] = patientId == null
        ? wristbands[bi].copyWith(clearPatient: true)
        : wristbands[bi].copyWith(patientId: patientId);
    if (patientId != null) {
      final pi = patients.indexWhere((p) => p.id == patientId);
      if (pi >= 0) {
        patients[pi] = patients[pi].copyWith(wristbandId: wristbandId);
      }
    }
    _runBackend(() async {
      await ApiClient.instance.linkWristband(wristbandId, patientId);
    });
    notifyListeners();
  }

  // ------------------------------------------------------------ seed

  void resetDemo({bool notify = true}) {
    final now = DateTime.now();

    medications = [
      const TrackedMedication(
        id: 'MED-001',
        name: 'Paracetamol',
        strength: '500 mg',
        form: 'Tablet',
        allergenGroup: 'paracetamol',
        availableQuantity: 120,
        reservedQuantity: 5,
      ),
      const TrackedMedication(
        id: 'MED-002',
        name: 'Amoxicillin',
        strength: '500 mg',
        form: 'Capsule',
        allergenGroup: 'penicillin',
        availableQuantity: 80,
        reservedQuantity: 4,
      ),
      const TrackedMedication(
        id: 'MED-003',
        name: 'Ibuprofen',
        strength: '400 mg',
        form: 'Tablet',
        allergenGroup: 'nsaid',
        availableQuantity: 8,
        reservedQuantity: 0,
      ),
    ];

    wristbands = [
      SmartWristband(
        id: 'WB-001',
        serialNumber: 'WB-2026-001',
        batteryPercent: 86,
        connected: true,
        patientId: 'PT-001',
        lastSeenAt: now,
      ),
      SmartWristband(
        id: 'WB-002',
        serialNumber: 'WB-2026-002',
        batteryPercent: 64,
        connected: true,
        patientId: 'PT-002',
        lastSeenAt: now,
      ),
      const SmartWristband(
        id: 'WB-003',
        serialNumber: 'WB-2026-003',
        batteryPercent: 18,
        connected: false,
      ),
    ];

    patients = [
      const TrackedPatient(
        id: 'PT-001',
        mrn: 'MRN-1001',
        fullName: 'Sarah Ali',
        wardId: 'Ward A',
        allergies: ['penicillin'],
        wristbandId: 'WB-001',
      ),
      const TrackedPatient(
        id: 'PT-002',
        mrn: 'MRN-1002',
        fullName: 'James Anderson',
        wardId: 'Ward A',
        allergies: [],
        wristbandId: 'WB-002',
      ),
      const TrackedPatient(
        id: 'PT-003',
        mrn: 'MRN-1003',
        fullName: 'Noor Karim',
        wardId: 'Ward B',
        allergies: ['nsaid'],
      ),
    ];

    orders = [
      TreatmentOrder(
        id: 'TRK-2026-001',
        patientId: 'PT-002',
        medicationId: 'MED-001',
        doseAmount: '500 mg',
        quantityTotal: 8,
        intervalHours: 8,
        frequencyLabel: 'Every 8 hours',
        route: 'Oral',
        prescribedById: 'DOC-001',
        priority: 'Urgent',
        status: TreatmentStatus.atPharmacy,
        createdAt: now.subtract(const Duration(minutes: 12)),
        firstDoseAt: now.add(const Duration(hours: 1)),
        nextDoseAt: now.add(const Duration(hours: 1)),
        notes: 'Take after meals.',
      ),
      TreatmentOrder(
        id: 'TRK-2026-002',
        patientId: 'PT-001',
        medicationId: 'MED-001',
        doseAmount: '500 mg',
        quantityTotal: 6,
        dosesGiven: 1,
        intervalHours: 8,
        frequencyLabel: 'Every 8 hours',
        route: 'Oral',
        prescribedById: 'DOC-001',
        priority: 'Routine',
        status: TreatmentStatus.withNurse,
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        firstDoseAt: now.subtract(const Duration(hours: 10)),
        nextDoseAt: now.add(const Duration(hours: 6)),
        pharmacyConfirmedById: 'PHA-001',
        pharmacyConfirmedAt: now.subtract(const Duration(hours: 23)),
        lastDoseAt: now.subtract(const Duration(hours: 2)),
        greenUntilNextDose: true,
        notes: 'Post-operative pain control.',
      ),
      TreatmentOrder(
        id: 'TRK-2026-003',
        patientId: 'PT-002',
        medicationId: 'MED-002',
        doseAmount: '500 mg',
        quantityTotal: 10,
        dosesGiven: 2,
        intervalHours: 12,
        frequencyLabel: 'Every 12 hours',
        route: 'Oral',
        prescribedById: 'DOC-001',
        priority: 'Routine',
        status: TreatmentStatus.withNurse,
        createdAt: now.subtract(const Duration(days: 2)),
        firstDoseAt: now.subtract(const Duration(days: 1, hours: 3)),
        nextDoseAt: now.add(const Duration(hours: 3)),
        pharmacyConfirmedById: 'PHA-001',
        pharmacyConfirmedAt: now.subtract(const Duration(days: 1, hours: 20)),
        lastDoseAt: now.subtract(const Duration(hours: 9)),
        greenUntilNextDose: true,
        notes: 'Complete the prescribed course.',
      ),
    ];

    _steps.clear();
    for (final order in orders) {
      _appendRaw(
        orderId: order.id,
        actorId: order.prescribedById,
        actorRoleName: 'Doctor',
        action: TreatmentAction.prescribed,
        fromStatus: null,
        toStatus: TreatmentStatus.atPharmacy,
        createdAt: order.createdAt,
      );
      if (order.pharmacyConfirmedAt != null) {
        _appendRaw(
          orderId: order.id,
          actorId: order.pharmacyConfirmedById ?? 'PHA-001',
          actorRoleName: 'Pharmacist',
          action: TreatmentAction.pharmacyConfirmed,
          fromStatus: TreatmentStatus.atPharmacy,
          toStatus: TreatmentStatus.withNurse,
          createdAt: order.pharmacyConfirmedAt!,
        );
      }
      if (order.dosesGiven > 0 && order.lastDoseAt != null) {
        for (var i = 0; i < order.dosesGiven; i++) {
          _appendRaw(
            orderId: order.id,
            actorId: 'NUR-001',
            actorRoleName: 'Nurse',
            action: TreatmentAction.doseAdministered,
            fromStatus: TreatmentStatus.withNurse,
            toStatus: TreatmentStatus.withNurse,
            createdAt: order.lastDoseAt!.subtract(
              Duration(hours: order.intervalHours * (order.dosesGiven - 1 - i)),
            ),
          );
        }
      }
    }
    if (notify) notifyListeners();
  }

  // ------------------------------------------------------------ helpers

  void _append(
    String orderId,
    String actorId,
    String actorRoleName,
    TreatmentAction action,
    TreatmentStatus? from,
    TreatmentStatus? to,
    String? reason,
    DateTime at,
  ) => _appendRaw(
    orderId: orderId,
    actorId: actorId,
    actorRoleName: actorRoleName,
    action: action,
    fromStatus: from,
    toStatus: to,
    reason: reason,
    createdAt: at,
  );

  void _appendRaw({
    required String orderId,
    required String actorId,
    required String actorRoleName,
    required TreatmentAction action,
    TreatmentStatus? fromStatus,
    TreatmentStatus? toStatus,
    String? reason,
    required DateTime createdAt,
  }) {
    _steps.add(
      AuditStep(
        id: _nextId('EV', _steps.map((s) => s.id)),
        orderId: orderId,
        actorId: actorId,
        actorRoleName: actorRoleName,
        action: action,
        fromStatus: fromStatus,
        toStatus: toStatus,
        reason: reason,
        createdAt: createdAt,
      ),
    );
  }

  String _nextId(String prefix, Iterable<String> existing) {
    var max = 0;
    for (final id in existing) {
      final n = int.tryParse(id.split('-').last) ?? 0;
      if (n > max) max = n;
    }
    return '$prefix-${(max + 1).toString().padLeft(4, '0')}';
  }
}
