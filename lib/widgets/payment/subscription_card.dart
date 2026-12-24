import 'package:flutter/material.dart';

import '../../models/payment_model.dart';
import 'payment_status_badge.dart';

/// Displays a student's monthly bus subscription details with status badge,
/// amount, due date, and optional Pay Now action.
class SubscriptionCard extends StatelessWidget {
  final StudentSubscription subscription;
  final VoidCallback? onPayNow;
  final VoidCallback? onTap;
  final bool showPayButton;
  final String payButtonLabel;
  final bool payButtonEnabled;
  final bool showStudentHeader;

  const SubscriptionCard({
    super.key,
    required this.subscription,
    this.onPayNow,
    this.onTap,
    this.showPayButton = true,
    this.payButtonLabel = 'Pay Now',
    this.payButtonEnabled = true,
    this.showStudentHeader = true,
  });

  @override
  Widget build(BuildContext context) {
    final isOverdue = subscription.status == PaymentStatus.overdue;
    final canPayNow = showPayButton && subscription.canBePaid && onPayNow != null;

    return PaymentGlassCard(
      onTap: onTap,
      borderColor: isOverdue
          ? PaymentTheme.errorRed.withValues(alpha: 0.4)
          : PaymentTheme.glassBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showStudentHeader) ...[
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [PaymentTheme.red, PaymentTheme.darkRed],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    PaymentTheme.initials(subscription.studentName),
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
                        subscription.studentName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: PaymentTheme.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${subscription.grade} • ${subscription.studentCode}',
                        style: const TextStyle(
                          color: PaymentTheme.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                PaymentStatusBadge(status: subscription.status),
              ],
            ),
            const SizedBox(height: 14),
            Divider(
              height: 1,
              color: Colors.white.withValues(alpha: 0.08),
            ),
            const SizedBox(height: 14),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  subscription.subscriptionMonth,
                  style: const TextStyle(
                    color: PaymentTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                PaymentStatusBadge(status: subscription.status),
              ],
            ),
            const SizedBox(height: 14),
          ],
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _infoColumn(
                    label: 'AMOUNT',
                    value: formatCurrency(subscription.amount),
                    highlight: true,
                  ),
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _infoColumn(
                    label: 'DUE DATE',
                    value: subscription.dueDate,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.directions_bus_rounded,
                size: 15,
                color: PaymentTheme.textMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${subscription.busNumber} • ${subscription.routeName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PaymentTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
              if (showStudentHeader)
                Text(
                  subscription.subscriptionMonth,
                  style: const TextStyle(
                    color: PaymentTheme.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          if (canPayNow) ...[
            const SizedBox(height: 14),
            PaymentPrimaryButton(
              label: payButtonLabel,
              icon: Icons.payments_outlined,
              height: 46,
              onPressed: payButtonEnabled ? onPayNow : null,
            ),
          ] else if (subscription.status == PaymentStatus.paid &&
              subscription.lastPaymentDate != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  size: 15,
                  color: PaymentTheme.paidGreen,
                ),
                const SizedBox(width: 6),
                Text(
                  'Paid on ${subscription.lastPaymentDate}',
                  style: const TextStyle(
                    color: PaymentTheme.paidGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoColumn({
    required String label,
    required String value,
    bool highlight = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: PaymentTheme.textMuted,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: highlight ? PaymentTheme.textPrimary : PaymentTheme.textSecondary,
            fontSize: highlight ? 17 : 13.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
