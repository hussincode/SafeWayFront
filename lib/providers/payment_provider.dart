import 'package:flutter/foundation.dart';

import '../models/payment_model.dart';

/// Shared state manager for SafeWay's frontend payment flow.
///
/// Uses local dummy data and simulates backend behavior so it can later be
/// wired directly to ASP.NET Core Web API endpoints without rewriting the UI.
class PaymentProvider extends ChangeNotifier {
  static const String permissionDeniedMessage =
      'Your parent has not granted you permission to pay. Please contact your parent.';

  /// Active student identifier used by the Student Payment Dashboard in the
  /// local simulation so Parent permission changes reflect immediately.
  String _activeStudentId = 'STU-204';

  /// Permission map keyed by studentId.
  /// Rule 1: By default, student payment permission is DISABLED (false).
  /// Rule 3: Applies to ALL monthly subscriptions for that student.
  final Map<String, bool> _studentPermissions = {
    'STU-204': false,
    'STU-318': false,
  };

  /// Dummy monthly subscriptions for the family.
  late List<StudentSubscription> _subscriptions = [
    const StudentSubscription(
      id: 'SUB-2026-12-A',
      studentId: 'STU-204',
      studentName: 'Omar Hassan',
      studentCode: 'SW-2041',
      grade: 'Grade 8',
      busNumber: 'Bus #101',
      routeName: 'Morning North Route',
      subscriptionMonth: 'December 2026',
      amount: 850,
      dueDate: '28 Dec 2026',
      status: PaymentStatus.pending,
      lastPaymentDate: '26 Nov 2026',
    ),
    const StudentSubscription(
      id: 'SUB-2026-11-A',
      studentId: 'STU-204',
      studentName: 'Omar Hassan',
      studentCode: 'SW-2041',
      grade: 'Grade 8',
      busNumber: 'Bus #101',
      routeName: 'Morning North Route',
      subscriptionMonth: 'November 2026',
      amount: 850,
      dueDate: '28 Nov 2026',
      status: PaymentStatus.overdue,
      lastPaymentDate: '27 Oct 2026',
    ),
    const StudentSubscription(
      id: 'SUB-2026-12-B',
      studentId: 'STU-318',
      studentName: 'Salma Hassan',
      studentCode: 'SW-3187',
      grade: 'Grade 5',
      busNumber: 'Bus #104',
      routeName: 'Garden East Route',
      subscriptionMonth: 'December 2026',
      amount: 800,
      dueDate: '28 Dec 2026',
      status: PaymentStatus.paid,
      lastPaymentDate: '20 Dec 2026',
    ),
  ];

  /// Dummy payment history records covering all filter states.
  late List<PaymentTransaction> _transactions = [
    const PaymentTransaction(
      id: 'TXN-001',
      reference: 'SW-2026-88412',
      subscriptionId: 'SUB-2026-12-B',
      studentId: 'STU-318',
      studentName: 'Salma Hassan',
      subscriptionMonth: 'December 2026',
      amount: 800,
      paymentMethod: PaymentMethodType.visaMastercard,
      date: '20 Dec 2026 • 09:42 AM',
      status: PaymentStatus.paid,
      initiatedBy: PaymentRole.parent,
      note: 'Simulated card transaction',
    ),
    const PaymentTransaction(
      id: 'TXN-002',
      reference: 'SW-2026-77305',
      subscriptionId: 'SUB-2026-12-A',
      studentId: 'STU-204',
      studentName: 'Omar Hassan',
      subscriptionMonth: 'December 2026',
      amount: 850,
      paymentMethod: PaymentMethodType.vodafoneCash,
      date: '18 Dec 2026 • 03:15 PM',
      status: PaymentStatus.pending,
      initiatedBy: PaymentRole.parent,
      note: 'Awaiting simulated wallet confirmation',
    ),
    const PaymentTransaction(
      id: 'TXN-003',
      reference: 'SW-2026-66219',
      subscriptionId: 'SUB-2026-10-A',
      studentId: 'STU-204',
      studentName: 'Omar Hassan',
      subscriptionMonth: 'October 2026',
      amount: 850,
      paymentMethod: PaymentMethodType.vodafoneCash,
      date: '26 Oct 2026 • 06:05 PM',
      status: PaymentStatus.paid,
      initiatedBy: PaymentRole.parent,
      note: 'Simulated wallet transaction',
    ),
    const PaymentTransaction(
      id: 'TXN-004',
      reference: 'SW-2026-55901',
      subscriptionId: 'SUB-2026-11-A',
      studentId: 'STU-204',
      studentName: 'Omar Hassan',
      subscriptionMonth: 'November 2026',
      amount: 850,
      paymentMethod: PaymentMethodType.visaMastercard,
      date: '02 Nov 2026 • 11:20 AM',
      status: PaymentStatus.failed,
      initiatedBy: PaymentRole.parent,
      note: 'Simulated gateway decline',
    ),
    const PaymentTransaction(
      id: 'TXN-005',
      reference: 'SW-2026-44108',
      subscriptionId: 'SUB-2026-11-B',
      studentId: 'STU-318',
      studentName: 'Salma Hassan',
      subscriptionMonth: 'November 2026',
      amount: 800,
      paymentMethod: PaymentMethodType.vodafoneCash,
      date: '25 Nov 2026 • 08:11 AM',
      status: PaymentStatus.paid,
      initiatedBy: PaymentRole.parent,
      note: 'Simulated wallet transaction',
    ),
  ];

  StudentSubscription? _selectedSubscription;
  PaymentMethodType? _selectedPaymentMethod;
  bool _isProcessing = false;
  bool _isCheckingStatus = false;
  PaymentOutcome _simulatedOutcome = PaymentOutcome.success;
  PaymentStatus? _historyFilter; // null means All
  PaymentActionResult? _lastResult;
  int _referenceCounter = 90001;

  // ── Getters ────────────────────────────────────────────────────────────────

  String get activeStudentId => _activeStudentId;

  List<StudentSubscription> get subscriptions => List.unmodifiable(_subscriptions);

  List<StudentSubscription> get activeStudentSubscriptions => _subscriptions
      .where((s) => s.studentId == _activeStudentId)
      .toList(growable: false);

  StudentSubscription get primaryStudentSubscription =>
      activeStudentSubscriptions.isNotEmpty
          ? activeStudentSubscriptions.first
          : _subscriptions.first;

  List<StudentSubscription> get uniqueStudents {
    final seen = <String>{};
    final result = <StudentSubscription>[];
    for (final sub in _subscriptions) {
      if (seen.add(sub.studentId)) {
        result.add(sub);
      }
    }
    return result;
  }

  List<PaymentTransaction> get transactions => List.unmodifiable(_transactions);

  StudentSubscription? get selectedSubscription => _selectedSubscription;

  PaymentMethodType? get selectedPaymentMethod => _selectedPaymentMethod;

  bool get isProcessing => _isProcessing;

  bool get isCheckingStatus => _isCheckingStatus;

  PaymentOutcome get simulatedOutcome => _simulatedOutcome;

  PaymentStatus? get historyFilter => _historyFilter;

  PaymentActionResult? get lastResult => _lastResult;

  double get totalDueForParent => _subscriptions
      .where((s) => s.canBePaid)
      .fold(0.0, (sum, item) => sum + item.amount);

  double get totalDueForActiveStudent => activeStudentSubscriptions
      .where((s) => s.canBePaid)
      .fold(0.0, (sum, item) => sum + item.amount);

  int get paidCount =>
      _subscriptions.where((s) => s.status == PaymentStatus.paid).length;

  int get pendingCount =>
      _subscriptions.where((s) => s.status == PaymentStatus.pending).length;

  int get overdueCount =>
      _subscriptions.where((s) => s.status == PaymentStatus.overdue).length;

  // ── Permission Rules ───────────────────────────────────────────────────────

  /// Returns whether a student is allowed to pay ALL monthly subscriptions.
  /// Defaults to false if no entry exists.
  bool isStudentPaymentAllowed(String studentId) =>
      _studentPermissions[studentId] ?? false;

  /// Checks whether the given role can initiate a payment for [studentId].
  bool canInitiatePayment({
    required PaymentRole role,
    required String studentId,
  }) {
    if (role == PaymentRole.parent) return true;
    return isStudentPaymentAllowed(studentId);
  }

  /// Parent toggles student payment permission for all monthly subscriptions.
  void setStudentPaymentPermission(String studentId, bool allowed) {
    if (_studentPermissions[studentId] == allowed) return;
    _studentPermissions[studentId] = allowed;
    notifyListeners();
  }

  void setActiveStudentId(String studentId) {
    if (_activeStudentId == studentId) return;
    _activeStudentId = studentId;
    notifyListeners();
  }

  // ── Payment Draft & Selection ──────────────────────────────────────────────

  void selectSubscription(StudentSubscription subscription) {
    _selectedSubscription = subscription;
    _selectedPaymentMethod ??= PaymentMethodType.vodafoneCash;
    notifyListeners();
  }

  void selectPaymentMethod(PaymentMethodType method) {
    if (_selectedPaymentMethod == method) return;
    _selectedPaymentMethod = method;
    notifyListeners();
  }

  void setSimulatedOutcome(PaymentOutcome outcome) {
    if (_simulatedOutcome == outcome) return;
    _simulatedOutcome = outcome;
    notifyListeners();
  }

  void clearDraft() {
    _selectedSubscription = null;
    _selectedPaymentMethod = null;
    notifyListeners();
  }

  // ── Filtering ──────────────────────────────────────────────────────────────

  void setHistoryFilter(PaymentStatus? filter) {
    if (_historyFilter == filter) return;
    _historyFilter = filter;
    notifyListeners();
  }

  List<PaymentTransaction> getFilteredHistory({String? studentId}) {
    return _transactions.where((txn) {
      final matchesStudent = studentId == null || txn.studentId == studentId;
      final matchesFilter =
          _historyFilter == null || txn.status == _historyFilter;
      return matchesStudent && matchesFilter;
    }).toList(growable: false);
  }

  // ── Simulated Payment Processing ───────────────────────────────────────────

  /// Simulates submitting a payment locally.
  ///
  /// Enforces:
  /// - Duplicate submission guard via [_isProcessing].
  /// - Student payment permission check before processing.
  Future<PaymentActionResult> processSimulatedPayment({
    required PaymentRole role,
    PaymentOutcome? forcedOutcome,
  }) async {
    if (_isProcessing) {
      return const PaymentActionResult(
        outcome: PaymentOutcome.failed,
        errorMessage: 'A payment is already being processed. Please wait.',
      );
    }

    final subscription = _selectedSubscription;
    final method = _selectedPaymentMethod;

    if (subscription == null || method == null) {
      return const PaymentActionResult(
        outcome: PaymentOutcome.failed,
        errorMessage: 'Please select a subscription and payment method first.',
      );
    }

    // Rule 6 & 10: Re-check permission inside the payment action itself.
    if (!canInitiatePayment(role: role, studentId: subscription.studentId)) {
      return const PaymentActionResult(
        outcome: PaymentOutcome.failed,
        errorMessage: permissionDeniedMessage,
      );
    }

    _isProcessing = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 1350));

    final outcome = forcedOutcome ?? _simulatedOutcome;
    final ref = 'SW-2026-${_referenceCounter++}';
    final dateStr = _formatNow();

    final PaymentStatus txnStatus;
    final String note;
    switch (outcome) {
      case PaymentOutcome.success:
        txnStatus = PaymentStatus.paid;
        note = 'Simulated payment completed locally';
        break;
      case PaymentOutcome.pending:
        txnStatus = PaymentStatus.pending;
        note = 'Simulated payment awaiting confirmation';
        break;
      case PaymentOutcome.failed:
        txnStatus = PaymentStatus.failed;
        note = 'Simulated payment declined locally';
        break;
    }

    final transaction = PaymentTransaction(
      id: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
      reference: ref,
      subscriptionId: subscription.id,
      studentId: subscription.studentId,
      studentName: subscription.studentName,
      subscriptionMonth: subscription.subscriptionMonth,
      amount: subscription.amount,
      paymentMethod: method,
      date: dateStr,
      status: txnStatus,
      initiatedBy: role,
      note: note,
    );

    _transactions = [transaction, ..._transactions];

    // Update subscription status locally to reflect the simulated result.
    _subscriptions = _subscriptions.map((item) {
      if (item.id != subscription.id) return item;
      if (outcome == PaymentOutcome.success) {
        final updated = item.copyWith(
          status: PaymentStatus.paid,
          lastPaymentDate: '24 Dec 2026',
        );
        _selectedSubscription = updated;
        return updated;
      }
      if (outcome == PaymentOutcome.pending) {
        final updated = item.copyWith(status: PaymentStatus.pending);
        _selectedSubscription = updated;
        return updated;
      }
      return item;
    }).toList();

    final result = PaymentActionResult(
      outcome: outcome,
      transaction: transaction,
    );
    _lastResult = result;
    _isProcessing = false;
    notifyListeners();
    return result;
  }

  /// Simulates checking status for a pending transaction.
  Future<PaymentTransaction?> checkPendingTransactionStatus(
    String reference,
  ) async {
    if (_isCheckingStatus) return null;
    _isCheckingStatus = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 1100));

    PaymentTransaction? updatedTxn;
    _transactions = _transactions.map((txn) {
      if (txn.reference != reference) return txn;
      updatedTxn = txn.copyWith(
        status: PaymentStatus.paid,
        note: 'Simulated payment confirmed after status check',
      );
      return updatedTxn!;
    }).toList();

    if (updatedTxn != null) {
      _subscriptions = _subscriptions.map((sub) {
        if (sub.id != updatedTxn!.subscriptionId) return sub;
        return sub.copyWith(
          status: PaymentStatus.paid,
          lastPaymentDate: '24 Dec 2026',
        );
      }).toList();

      _lastResult = PaymentActionResult(
        outcome: PaymentOutcome.success,
        transaction: updatedTxn,
      );
    }

    _isCheckingStatus = false;
    notifyListeners();
    return updatedTxn;
  }

  String _formatNow() {
    final now = DateTime.now();
    const months = [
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
    final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    return '${now.day} ${months[now.month - 1]} ${now.year} • $hour12:$minute $period';
  }
}
