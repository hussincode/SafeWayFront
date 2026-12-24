import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/payment_model.dart';
import '../../providers/payment_provider.dart';
import '../../widgets/payment/payment_history_item.dart';
import '../../widgets/payment/payment_status_badge.dart';
import '../../widgets/payment/subscription_card.dart';
import 'payment_history_screen.dart';
import 'payment_method_screen.dart';

/// Screen 3: Student Payment Dashboard.
/// Allows the Student to view their own subscription details, payment status,
/// due date, and payment history. The Pay Now action is only shown and allowed
/// when the Parent has granted Student Payment Permission.
class StudentPaymentScreen extends StatelessWidget {
  const StudentPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PaymentProvider>(
      builder: (context, provider, _) {
        final studentId = provider.activeStudentId;
        final isAllowed = provider.isStudentPaymentAllowed(studentId);
        final subscriptions = provider.activeStudentSubscriptions;
        final studentHistory = provider.transactions
            .where((t) => t.studentId == studentId)
            .take(3)
            .toList();
        final primarySub = provider.primaryStudentSubscription;

        return PaymentScaffold(
          title: 'My Payments',
          eyebrow: 'STUDENT PORTAL',
          trailing: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PaymentHistoryScreen(
                  role: PaymentRole.student,
                  studentId: studentId,
                ),
              ),
            ),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: PaymentTheme.glassFill,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: PaymentTheme.glassBorder),
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                color: PaymentTheme.textPrimary,
                size: 20,
              ),
            ),
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStudentBanner(primarySub, provider.totalDueForActiveStudent),
                const SizedBox(height: 16),
                _buildPermissionBanner(isAllowed),
                const SizedBox(height: 22),
                const Text(
                  'MY SUBSCRIPTIONS',
                  style: TextStyle(
                    color: PaymentTheme.brightRed,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                ...subscriptions.map(
                  (sub) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SubscriptionCard(
                      subscription: sub,
                      showStudentHeader: false,
                      showPayButton: isAllowed,
                      onPayNow: isAllowed
                          ? () => _handleStudentPay(context, provider, sub)
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RECENT ACTIVITY',
                          style: TextStyle(
                            color: PaymentTheme.brightRed,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Payment History',
                          style: TextStyle(
                            color: PaymentTheme.textPrimary,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PaymentHistoryScreen(
                            role: PaymentRole.student,
                            studentId: studentId,
                          ),
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: PaymentTheme.brightRed,
                      ),
                      child: const Text(
                        'See all',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (studentHistory.isEmpty)
                  const PaymentGlassCard(
                    child: Row(
                      children: [
                        Icon(Icons.history_rounded, color: PaymentTheme.textMuted),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'No payment history yet.',
                            style: TextStyle(
                              color: PaymentTheme.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...studentHistory.map(
                    (txn) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: PaymentHistoryItem(transaction: txn),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Double-checks permission inside the payment action itself (Rule 6 & 10).
  void _handleStudentPay(
    BuildContext context,
    PaymentProvider provider,
    StudentSubscription subscription,
  ) {
    final allowed = provider.canInitiatePayment(
      role: PaymentRole.student,
      studentId: subscription.studentId,
    );

    if (!allowed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: PaymentTheme.bgElevated,
          behavior: SnackBarBehavior.floating,
          content: const Text(
            PaymentProvider.permissionDeniedMessage,
            style: TextStyle(color: PaymentTheme.textPrimary),
          ),
        ),
      );
      return;
    }

    provider.selectSubscription(subscription);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PaymentMethodScreen(role: PaymentRole.student),
      ),
    );
  }

  Widget _buildStudentBanner(StudentSubscription sub, double totalDue) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            PaymentTheme.burgundy.withValues(alpha: 0.45),
            const Color(0xEE121215),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: PaymentTheme.red.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [PaymentTheme.red, PaymentTheme.darkRed],
                  ),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  PaymentTheme.initials(sub.studentName),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sub.studentName,
                      style: const TextStyle(
                        color: PaymentTheme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${sub.grade} • ${sub.busNumber}',
                      style: const TextStyle(
                        color: PaymentTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'TOTAL AMOUNT DUE',
            style: TextStyle(
              color: PaymentTheme.brightRed,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            formatCurrency(totalDue),
            style: const TextStyle(
              color: PaymentTheme.textPrimary,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionBanner(bool isAllowed) {
    final color = isAllowed ? PaymentTheme.paidGreen : PaymentTheme.pendingAmber;

    return PaymentGlassCard(
      backgroundColor: color.withValues(alpha: 0.1),
      borderColor: color.withValues(alpha: 0.4),
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isAllowed ? Icons.verified_user_rounded : Icons.lock_outline_rounded,
            color: color,
            size: 21,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAllowed
                      ? 'Parent Permission Granted'
                      : 'Payment Permission Required',
                  style: TextStyle(
                    color: color,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isAllowed
                      ? 'You can pay any of your monthly subscriptions.'
                      : PaymentProvider.permissionDeniedMessage,
                  style: const TextStyle(
                    color: PaymentTheme.textSecondary,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
