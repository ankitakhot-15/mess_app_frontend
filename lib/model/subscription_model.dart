// import '../core/utils/json_helper.dart';

// class SubscriptionPause {
//   final String id;
//   final String subscriptionId;
//   final String pauseStartDate;
//   final String pauseEndDate;
//   final String status;
//   final int pausedDays;
//   final bool extensionApplied;

//   const SubscriptionPause({
//     required this.id,
//     required this.subscriptionId,
//     required this.pauseStartDate,
//     required this.pauseEndDate,
//     required this.status,
//     required this.pausedDays,
//     required this.extensionApplied,
//   });

//   factory SubscriptionPause.fromJson(Map<String, dynamic> j) =>
//       SubscriptionPause(
//         id: J.id(j),
//         subscriptionId: J.refId(j['subscriptionId']),
//         pauseStartDate: J.firstStr(j, ['pauseStartDate', 'startDate']),
//         pauseEndDate: J.firstStr(j, ['pauseEndDate', 'endDate']),
//         status: J.str(j['status']),
//         pausedDays: J.integer(j['pausedDays'], 1),
//         extensionApplied: J.boolean(j['extensionApplied']),
//       );
// }

// class SubscriptionModel {
//   final String id;
//   final String orderId;
//   final String mavshiId;
//   final String messName;
//   final String plan;
//   final int durationDays;
//   final String startDate;
//   final String endDate;
//   final String status;
//   final int totalPausedDays;
//   final bool renewalAvailable;
//   final List<SubscriptionPause> pauses;

//   const SubscriptionModel({
//     required this.id,
//     required this.orderId,
//     required this.mavshiId,
//     required this.messName,
//     required this.plan,
//     required this.durationDays,
//     required this.startDate,
//     required this.endDate,
//     required this.status,
//     required this.totalPausedDays,
//     required this.renewalAvailable,
//     required this.pauses,
//   });

//   bool get isActive => status.toUpperCase() == 'ACTIVE';
//   bool get canPause => isActive && DateTime.tryParse(endDate) != null;

//   int? get daysUntilExpiry {
//     final end = DateTime.tryParse(endDate);
//     if (end == null) return null;
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final expiry = DateTime(end.year, end.month, end.day);
//     return expiry.difference(today).inDays;
//   }

//   factory SubscriptionModel.fromJson(Map<String, dynamic> j) {
//     final mavshi = J.map(j['mavshi']);
//     final pausesRaw =
//         j['pauseHistory'] ?? j['pauses'] ?? j['subscriptionPauses'];
//     final pauses = J.list(pausesRaw).map(SubscriptionPause.fromJson).toList();
//     final id = J.id(j);
//     final orderId = J.firstStr(j, ['orderId'], J.refId(j['order']));
//     return SubscriptionModel(
//       id: id,
//       orderId: orderId.isEmpty ? id : orderId,
//       mavshiId: J.refId(j['mavshiId'] ?? j['mavshi']),
//       messName: J.firstStr(mavshi, ['messName'], J.str(j['messName'])),
//       plan: J.str(j['plan']),
//       durationDays: J.integer(j['durationDays']),
//       startDate: J.firstStr(j, ['startDate']),
//       endDate: J.firstStr(j, ['endDate']),
//       status: J.str(j['status']),
//       totalPausedDays: J.integer(j['totalPausedDays']),
//       renewalAvailable: J.boolean(j['renewalAvailable']),
//       pauses: pauses,
//     );
//   }
// }
import '../core/utils/json_helper.dart';

class SubscriptionPause {
  final String id;
  final String subscriptionId;
  final String pauseStartDate;
  final String pauseEndDate;
  final String status;
  final int pausedDays;
  final bool extensionApplied;

  const SubscriptionPause({
    required this.id,
    required this.subscriptionId,
    required this.pauseStartDate,
    required this.pauseEndDate,
    required this.status,
    required this.pausedDays,
    required this.extensionApplied,
  });

  factory SubscriptionPause.fromJson(Map<String, dynamic> j) =>
      SubscriptionPause(
        id: J.id(j),
        subscriptionId: J.refId(j['subscriptionId']),
        pauseStartDate: J.firstStr(j, ['pauseStartDate', 'startDate']),
        pauseEndDate: J.firstStr(j, ['pauseEndDate', 'endDate']),
        status: J.str(j['status']),
        pausedDays: J.integer(j['pausedDays'], 1),
        extensionApplied: J.boolean(j['extensionApplied']),
      );
}

class SubscriptionModel {
  final String id;
  final String orderId;
  final String mavshiId;
  final String messName;
  final String plan;
  final int durationDays;
  final String startDate;
  final String endDate;
  final String status;
  final int totalPausedDays;
  final bool renewalAvailable;
  final List<SubscriptionPause> pauses;
  final String deliveryPin;

  const SubscriptionModel({
    required this.id,
    required this.orderId,
    required this.mavshiId,
    required this.messName,
    required this.plan,
    required this.durationDays,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.totalPausedDays,
    required this.renewalAvailable,
    required this.pauses,
    this.deliveryPin = '',
  });

  bool get isActive => status.toUpperCase() == 'ACTIVE';
  bool get canPause => isActive && DateTime.tryParse(endDate) != null;

  int? get daysUntilExpiry {
    final end = DateTime.tryParse(endDate);
    if (end == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(end.year, end.month, end.day);
    return expiry.difference(today).inDays;
  }

  factory SubscriptionModel.fromJson(Map<String, dynamic> j) {
    final mavshi = J.map(j['mavshi']);
    final pausesRaw =
        j['pauseHistory'] ?? j['pauses'] ?? j['subscriptionPauses'];
    final pauses = J.list(pausesRaw).map(SubscriptionPause.fromJson).toList();
    final id = J.id(j);
    final orderId = J.firstStr(j, ['orderId'], J.refId(j['order']));
    return SubscriptionModel(
      id: id,
      orderId: orderId.isEmpty ? id : orderId,
      mavshiId: J.refId(j['mavshiId'] ?? j['mavshi']),
      messName: J.firstStr(mavshi, ['messName'], J.str(j['messName'])),
      plan: J.str(j['plan']),
      durationDays: J.integer(j['durationDays']),
      startDate: J.firstStr(j, ['startDate']),
      endDate: J.firstStr(j, ['endDate']),
      status: J.str(j['status']),
      totalPausedDays: J.integer(j['totalPausedDays']),
      renewalAvailable: J.boolean(j['renewalAvailable']),
      pauses: pauses,
      deliveryPin: J.str(j['deliveryPin']),
    );
  }
}
