import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/payment_model.dart';
import '../../providers/payment_provider.dart';
import '../../widgets/payment/payment_history_item.dart';
import '../../widgets/payment/payment_status_badge.dart';
import '../../widgets/payment/subscription_card.dart';
import 'payment_history_screen.dart';
import 'payment_method_screen.dart';
import 'payment_permission_screen.dart';

/// Screen 1: Parent Payment Dashboard.
/// Allows the Parent to view children's subscriptions, due amounts, payment
/// status, pay directly, manage Student Payment Permission, and browse history.
class ParentPaymentScreen extends StatelessWidget {
  const ParentPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PaymentProvider>(
      builder: (context, provider, _) {
        final subscriptions = provider.subscriptions;
        final students = provider.uniqueStudents;
        final recentHistory = provider.transactions.take(3).toList();

        return PaymentScaffold(
          title: 'Payments',
          eyebrow: 'PARENT PORTAL',
          trailing: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const PaymentHistoryScreen(
                  role: PaymentRole.parent,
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
                _buildSummaryHero(provider),
                const SizedBox(height: 22),
                _buildPermissionSection(context, provider, students),
                const SizedBox(height: 24),
                _sectionHeader(
                  label: 'SUBSCRIPTIONS',
                  title: 'Children monthly plans',
                ),
                const SizedBox(height: 12),
                ...subscriptions.map(
                  (sub) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SubscriptionCard(
                      subscription: sub,
                      onPayNow: () => _startParentPayment(context, provider, sub),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _sectionHeader(
                  label: 'RECENT ACTIVITY',
                  title: 'Payment History',
                  actionLabel: 'See all',
                  onAction: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PaymentHistoryScreen(
                        role: PaymentRole.parent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (recentHistory.isEmpty)
                  _buildEmptyHistoryCard()
                else
                  ...recentHistory.map(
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

  void _startParentPayment(
    BuildContext context,
    PaymentProvider provider,
    StudentSubscription subscription,
  ) {
    provider.selectSubscription(subscription);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PaymentMethodScreen(role: PaymentRole.parent),
      ),
    );
  }

  Widget _buildSummaryHero(PaymentProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            PaymentTheme.burgundy.withValues(alpha: 0.48),
            const Color(0xEE121215),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: PaymentTheme.red.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: PaymentTheme.red.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TOTAL AMOUNT DUE',
            style: TextStyle(
              color: PaymentTheme.brightRed,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatCurrency(provider.totalDueForParent),
            style: const TextStyle(
              color: PaymentTheme.textPrimary,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Simulated frontend data • Ready for backend API',
            style: TextStyle(
              color: PaymentTheme.textSecondary,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _miniStat('Paid', '${provider.paidCount}', PaymentTheme.paidGreen),
              const SizedBox(width: 10),
              _miniStat(
                'Pending',
                '${provider.pendingCount}',
                PaymentTheme.pendingAmber,
              ),
              const SizedBox(width: 10),
              _miniStat(
                'Overdue',
                '${provider.overdueCount}',
                PaymentTheme.errorRed,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                color: PaymentTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionSection(
    BuildContext context,
    PaymentProvider provider,
    List<StudentSubscription> students,
  ) {
    final activeStudent = students.firstWhere(
      (s) => s.studentId == provider.activeStudentId,
      orElse: () => students.first,
    );
    final allowedCount = students
        .where((s) => provider.isStudentPaymentAllowed(s.studentId))
        .length;

    return PaymentGlassCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const PaymentPermissionScreen(),
        ),
      ),
      borderColor: allowedCount > 0
          ? PaymentTheme.paidGreen.withValues(alpha: 0.4)
          : PaymentTheme.glassBorder,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: (allowedCount > 0
                      ? PaymentTheme.paidGreen
                      : PaymentTheme.red)
                  .withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: (allowedCount > 0
                        ? PaymentTheme.paidGreen
                        : PaymentTheme.red)
                    .withValues(alpha: 0.35),
              ),
            ),
            child: Icon(
              allowedCount > 0
                  ? Icons.admin_panel_settings_rounded
                  : Icons.shield_outlined,
              color: allowedCount > 0
                  ? PaymentTheme.paidGreen
                  : PaymentTheme.brightRed,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Student Payment Permission',
                  style: TextStyle(
                    color: PaymentTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  provider.isStudentPaymentAllowed(activeStudent.studentId)
                      ? '${activeStudent.studentName}: Enabled for all months'
                      : 'Default disabled • Tap to manage access',
                  style: const TextStyle(
                    color: PaymentTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: PaymentTheme.textMuted,
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader({
    required String label,
    required String title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: PaymentTheme.brightRed,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  color: PaymentTheme.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: PaymentTheme.brightRed,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyHistoryCard() {
    return const PaymentGlassCard(
      child: Row(
        children: [
          Icon(Icons.history_rounded, color: PaymentTheme.textMuted),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'No transactions recorded yet.',
              style: TextStyle(color: PaymentTheme.textSecondary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
