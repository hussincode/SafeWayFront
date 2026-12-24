import 'package:flutter/foundation.dart';

enum PaymentStatus {
  paid,
  pending,
  overdue,
  failed;

  String get label {
    switch (this) {
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.overdue:
        return 'Overdue';
      case PaymentStatus.failed:
        return 'Failed';
    }
  }

  static PaymentStatus fromString(String? value) {
    switch ((value ?? '').toLowerCase()) {
      case 'paid':
      case 'success':
      case 'completed':
        return PaymentStatus.paid;
      case 'pending':
      case 'processing':
        return PaymentStatus.pending;
      case 'overdue':
      case 'unpaid':
      case 'expired':
        return PaymentStatus.overdue;
      case 'failed':
      case 'error':
      case 'declined':
        return PaymentStatus.failed;
      default:
        return PaymentStatus.pending;
    }
  }
}

enum PaymentMethodType {
  vodafoneCash,
  visaMastercard;

  String get displayName {
    switch (this) {
      case PaymentMethodType.vodafoneCash:
        return 'Vodafone Cash';
      case PaymentMethodType.visaMastercard:
        return 'Visa / Mastercard';
    }
  }

  String get shortName {
    switch (this) {
      case PaymentMethodType.vodafoneCash:
        return 'Vodafone Cash';
      case PaymentMethodType.visaMastercard:
        return 'Visa / MC';
    }
  }

  String get description {
    switch (this) {
      case PaymentMethodType.vodafoneCash:
        return 'Pay using your mobile wallet (simulated)';
      case PaymentMethodType.visaMastercard:
        return 'Credit or debit card checkout (simulated)';
    }
  }

  static PaymentMethodType fromString(String? value) {
    switch ((value ?? '').toLowerCase()) {
      case 'vodafone_cash':
      case 'vodafone cash':
      case 'vodafonecash':
      case 'wallet':
        return PaymentMethodType.vodafoneCash;
      case 'visa':
      case 'mastercard':
      case 'visa_mastercard':
      case 'visamastercard':
      case 'card':
      default:
        return PaymentMethodType.visaMastercard;
    }
  }
}

enum PaymentRole {
  parent,
  student;

  String get label {
    switch (this) {
      case PaymentRole.parent:
        return 'Parent';
      case PaymentRole.student:
        return 'Student';
    }
  }
}

enum PaymentOutcome {
  success,
  pending,
  failed;

  String get label {
    switch (this) {
      case PaymentOutcome.success:
        return 'Success';
      case PaymentOutcome.pending:
        return 'Pending';
      case PaymentOutcome.failed:
        return 'Failed';
    }
  }
}

@immutable
class StudentSubscription {
  final String id;
  final String studentId;
  final String studentName;
  final String studentCode;
  final String grade;
  final String busNumber;
  final String routeName;
  final String subscriptionMonth;
  final double amount;
  final String dueDate;
  final PaymentStatus status;
  final String? lastPaymentDate;

  const StudentSubscription({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentCode,
    required this.grade,
    required this.busNumber,
    required this.routeName,
    required this.subscriptionMonth,
    required this.amount,
    required this.dueDate,
    required this.status,
    this.lastPaymentDate,
  });

  bool get canBePaid =>
      status == PaymentStatus.pending ||
      status == PaymentStatus.overdue ||
      status == PaymentStatus.failed;

  StudentSubscription copyWith({
    String? id,
    String? studentId,
    String? studentName,
    String? studentCode,
    String? grade,
    String? busNumber,
    String? routeName,
    String? subscriptionMonth,
    double? amount,
    String? dueDate,
    PaymentStatus? status,
    String? lastPaymentDate,
  }) {
    return StudentSubscription(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      studentCode: studentCode ?? this.studentCode,
      grade: grade ?? this.grade,
      busNumber: busNumber ?? this.busNumber,
      routeName: routeName ?? this.routeName,
      subscriptionMonth: subscriptionMonth ?? this.subscriptionMonth,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      lastPaymentDate: lastPaymentDate ?? this.lastPaymentDate,
    );
  }

  /// Ready for future ASP.NET Core Web API integration.
  factory StudentSubscription.fromJson(Map<String, dynamic> json) {
    return StudentSubscription(
      id: json['id']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? '',
      studentName: json['studentName']?.toString() ?? 'Student',
      studentCode: json['studentCode']?.toString() ?? '',
      grade: json['grade']?.toString() ?? '',
      busNumber: json['busNumber']?.toString() ?? '--',
      routeName: json['routeName']?.toString() ?? 'School Route',
      subscriptionMonth: json['subscriptionMonth']?.toString() ?? '',
      amount: double.tryParse('${json['amount'] ?? 0}') ?? 0.0,
      dueDate: json['dueDate']?.toString() ?? '',
      status: PaymentStatus.fromString(json['status']?.toString()),
      lastPaymentDate: json['lastPaymentDate']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'studentCode': studentCode,
        'grade': grade,
        'busNumber': busNumber,
        'routeName': routeName,
        'subscriptionMonth': subscriptionMonth,
        'amount': amount,
        'dueDate': dueDate,
        'status': status.name,
        'lastPaymentDate': lastPaymentDate,
      };
}

@immutable
class PaymentTransaction {
  final String id;
  final String reference;
  final String subscriptionId;
  final String studentId;
  final String studentName;
  final String subscriptionMonth;
  final double amount;
  final PaymentMethodType paymentMethod;
  final String date;
  final PaymentStatus status;
  final PaymentRole initiatedBy;
  final String? note;

  const PaymentTransaction({
    required this.id,
    required this.reference,
    required this.subscriptionId,
    required this.studentId,
    required this.studentName,
    required this.subscriptionMonth,
    required this.amount,
    required this.paymentMethod,
    required this.date,
    required this.status,
    required this.initiatedBy,
    this.note,
  });

  PaymentTransaction copyWith({
    String? id,
    String? reference,
    String? subscriptionId,
    String? studentId,
    String? studentName,
    String? subscriptionMonth,
    double? amount,
    PaymentMethodType? paymentMethod,
    String? date,
    PaymentStatus? status,
    PaymentRole? initiatedBy,
    String? note,
  }) {
    return PaymentTransaction(
      id: id ?? this.id,
      reference: reference ?? this.reference,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      studentId: studentId ?? this.studentId,
      studentName: studentName ?? this.studentName,
      subscriptionMonth: subscriptionMonth ?? this.subscriptionMonth,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      date: date ?? this.date,
      status: status ?? this.status,
      initiatedBy: initiatedBy ?? this.initiatedBy,
      note: note ?? this.note,
    );
  }

  /// Ready for future ASP.NET Core Web API integration.
  factory PaymentTransaction.fromJson(Map<String, dynamic> json) {
    return PaymentTransaction(
      id: json['id']?.toString() ?? '',
      reference: json['reference']?.toString() ?? '',
      subscriptionId: json['subscriptionId']?.toString() ?? '',
      studentId: json['studentId']?.toString() ?? '',
      studentName: json['studentName']?.toString() ?? '',
      subscriptionMonth: json['subscriptionMonth']?.toString() ?? '',
      amount: double.tryParse('${json['amount'] ?? 0}') ?? 0.0,
      paymentMethod: PaymentMethodType.fromString(json['paymentMethod']?.toString()),
      date: json['date']?.toString() ?? '',
      status: PaymentStatus.fromString(json['status']?.toString()),
      initiatedBy: (json['initiatedBy']?.toString().toLowerCase() == 'student')
          ? PaymentRole.student
          : PaymentRole.parent,
      note: json['note']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'reference': reference,
        'subscriptionId': subscriptionId,
        'studentId': studentId,
        'studentName': studentName,
        'subscriptionMonth': subscriptionMonth,
        'amount': amount,
        'paymentMethod': paymentMethod.name,
        'date': date,
        'status': status.name,
        'initiatedBy': initiatedBy.name,
        'note': note,
      };
}

@immutable
class PaymentActionResult {
  final PaymentOutcome outcome;
  final PaymentTransaction? transaction;
  final String? errorMessage;

  const PaymentActionResult({
    required this.outcome,
    this.transaction,
    this.errorMessage,
  });

  bool get isBlocked => transaction == null && errorMessage != null;
}

String formatCurrency(double amount) {
  final hasDecimals = (amount % 1) != 0;
  final formatted =
      hasDecimals ? amount.toStringAsFixed(2) : amount.toStringAsFixed(0);
  return 'EGP $formatted';
}
