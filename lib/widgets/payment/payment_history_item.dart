import 'package:flutter/material.dart';

import '../../models/payment_model.dart';
import 'payment_status_badge.dart';

/// Displays a single payment transaction row in Payment History or preview lists.
class PaymentHistoryItem extends StatelessWidget {
  final PaymentTransaction transaction;
  final VoidCallback? onTap;

  const PaymentHistoryItem({
    super.key,
    required this.transaction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isVodafone =
        transaction.paymentMethod == PaymentMethodType.vodafoneCash;
    final statusColor = PaymentTheme.statusColor(transaction.status);

    return PaymentGlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      radius: 18,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: statusColor.withValues(alpha: 0.35)),
            ),
            child: Icon(
              isVodafone
                  ? Icons.account_balance_wallet_rounded
                  : Icons.credit_card_rounded,
              color: statusColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        transaction.studentName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: PaymentTheme.textPrimary,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatCurrency(transaction.amount),
                      style: const TextStyle(
                        color: PaymentTheme.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${transaction.reference} • ${transaction.paymentMethod.displayName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PaymentTheme.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        transaction.date,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: PaymentTheme.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    PaymentStatusBadge(
                      status: transaction.status,
                      compact: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
