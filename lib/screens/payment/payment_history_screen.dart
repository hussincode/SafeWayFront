import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/payment_model.dart';
import '../../providers/payment_provider.dart';
import '../../widgets/payment/payment_history_item.dart';
import '../../widgets/payment/payment_status_badge.dart';

/// Screen 7: Payment History with filtering by All, Paid, Pending, Failed.
class PaymentHistoryScreen extends StatelessWidget {
  final PaymentRole role;
  final String? studentId;

  const PaymentHistoryScreen({
    super.key,
    required this.role,
    this.studentId,
  });

  static const List<PaymentStatus?> _filters = [
    null, // All
    PaymentStatus.paid,
    PaymentStatus.pending,
    PaymentStatus.failed,
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<PaymentProvider>(
      builder: (context, provider, _) {
        final activeFilter = provider.historyFilter;
        final items = provider.getFilteredHistory(
          studentId: role == PaymentRole.student
              ? (studentId ?? provider.activeStudentId)
              : null,
        );

        return PaymentScaffold(
          title: 'Payment History',
          eyebrow: role == PaymentRole.parent ? 'FAMILY RECORDS' : 'MY RECORDS',
          body: Column(
            children: [
              SizedBox(
                height: 46,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _filters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final isSelected = activeFilter == filter;
                    final label = filter?.label ?? 'All';
                    final color = filter == null
                        ? PaymentTheme.brightRed
                        : PaymentTheme.statusColor(filter);

                    return GestureDetector(
                      onTap: () => provider.setHistoryFilter(filter),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? color.withValues(alpha: 0.18)
                              : PaymentTheme.glassFill,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? color.withValues(alpha: 0.75)
                                : PaymentTheme.glassBorder,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          label,
                          style: TextStyle(
                            color: isSelected
                                ? color
                                : PaymentTheme.textSecondary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: items.isEmpty
                    ? _buildEmptyState(activeFilter)
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final txn = items[index];
                          return PaymentHistoryItem(
                            transaction: txn,
                            onTap: () => _showTransactionDetail(context, txn),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(PaymentStatus? filter) {
    final filterText = filter == null ? 'any' : filter.label.toLowerCase();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: PaymentTheme.glassFill,
                shape: BoxShape.circle,
                border: Border.all(color: PaymentTheme.glassBorder),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                color: PaymentTheme.textMuted,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'No transactions found',
              style: TextStyle(
                color: PaymentTheme.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'There are no $filterText payment records to display right now.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: PaymentTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTransactionDetail(
    BuildContext context,
    PaymentTransaction txn,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
        decoration: const BoxDecoration(
          color: PaymentTheme.bgElevated,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          border: Border(top: BorderSide(color: PaymentTheme.glassBorder)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: PaymentTheme.textMuted,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Transaction Details',
                    style: TextStyle(
                      color: PaymentTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  PaymentStatusBadge(status: txn.status, compact: true),
                ],
              ),
              const SizedBox(height: 16),
              _detailRow('Reference', txn.reference),
              _detailRow('Student', txn.studentName),
              _detailRow('Month', txn.subscriptionMonth),
              _detailRow('Amount', formatCurrency(txn.amount)),
              _detailRow('Method', txn.paymentMethod.displayName),
              _detailRow('Date', txn.date),
              _detailRow('Initiated By', txn.initiatedBy.label),
              if (txn.note != null && txn.note!.isNotEmpty)
                _detailRow('Note', txn.note!),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: PaymentTheme.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 14),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: PaymentTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
