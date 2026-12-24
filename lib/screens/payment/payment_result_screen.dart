import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/payment_model.dart';
import '../../providers/payment_provider.dart';
import '../../widgets/payment/payment_status_badge.dart';
import 'payment_method_screen.dart';

/// Screen 6: Payment Result.
/// Displays one of three simulated states: Success, Pending, or Failed.
class PaymentResultScreen extends StatefulWidget {
  final PaymentActionResult result;
  final PaymentRole role;

  const PaymentResultScreen({
    super.key,
    required this.result,
    required this.role,
  });

  @override
  State<PaymentResultScreen> createState() => _PaymentResultScreenState();
}

class _PaymentResultScreenState extends State<PaymentResultScreen> {
  late PaymentActionResult _currentResult;

  @override
  void initState() {
    super.initState();
    _currentResult = widget.result;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PaymentProvider>();
    final outcome = _currentResult.outcome;
    final txn = _currentResult.transaction;

    final Color accentColor;
    final IconData icon;
    final String heading;
    final String subtitle;

    switch (outcome) {
      case PaymentOutcome.success:
        accentColor = PaymentTheme.paidGreen;
        icon = Icons.check_rounded;
        heading = 'Payment Successful';
        subtitle =
            'Simulated transaction recorded locally. No real charge was made.';
        break;
      case PaymentOutcome.pending:
        accentColor = PaymentTheme.pendingAmber;
        icon = Icons.hourglass_top_rounded;
        heading = 'Payment is being processed';
        subtitle =
            'Your simulated payment is awaiting confirmation. You can check its status below.';
        break;
      case PaymentOutcome.failed:
        accentColor = PaymentTheme.errorRed;
        icon = Icons.close_rounded;
        heading = 'Payment Failed';
        subtitle =
            'The simulated payment did not complete. Please retry or return to your dashboard.';
        break;
    }

    return PaymentScaffold(
      title: 'Payment Status',
      eyebrow: 'SIMULATED RESULT',
      showBackButton: false,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.5),
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.28),
                    blurRadius: 28,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(icon, color: accentColor, size: 48),
            ),
            const SizedBox(height: 22),
            Text(
              heading,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: PaymentTheme.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: PaymentTheme.textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 26),
            if (txn != null)
              PaymentGlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _summaryRow('Reference Number', txn.reference),
                    if (outcome == PaymentOutcome.success) ...[
                      _divider(),
                      _summaryRow('Amount Paid', formatCurrency(txn.amount)),
                      _divider(),
                      _summaryRow(
                        'Payment Method',
                        txn.paymentMethod.displayName,
                      ),
                      _divider(),
                      _summaryRow('Payment Date', txn.date),
                    ] else ...[
                      _divider(),
                      _summaryRow('Student', txn.studentName),
                      _divider(),
                      _summaryRow('Amount', formatCurrency(txn.amount)),
                      _divider(),
                      _summaryRow(
                        'Payment Method',
                        txn.paymentMethod.displayName,
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 28),
            if (outcome == PaymentOutcome.pending && txn != null) ...[
              PaymentPrimaryButton(
                label: provider.isCheckingStatus
                    ? 'Checking Status...'
                    : 'Check Payment Status',
                icon: Icons.refresh_rounded,
                isLoading: provider.isCheckingStatus,
                onPressed: provider.isCheckingStatus
                    ? null
                    : () => _checkStatus(provider, txn.reference),
              ),
              const SizedBox(height: 12),
              _secondaryButton(
                label: 'Back to Dashboard',
                onTap: () => _backToDashboard(context),
              ),
            ] else if (outcome == PaymentOutcome.failed) ...[
              PaymentPrimaryButton(
                label: 'Retry Payment',
                icon: Icons.replay_rounded,
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentMethodScreen(role: widget.role),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _secondaryButton(
                label: 'Back to Dashboard',
                onTap: () => _backToDashboard(context),
              ),
            ] else ...[
              PaymentPrimaryButton(
                label: 'Back to Dashboard',
                icon: Icons.home_rounded,
                onPressed: () => _backToDashboard(context),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _checkStatus(PaymentProvider provider, String reference) async {
    final updated = await provider.checkPendingTransactionStatus(reference);
    if (!mounted || updated == null) return;
    setState(() {
      _currentResult = PaymentActionResult(
        outcome: PaymentOutcome.success,
        transaction: updated,
      );
    });
  }

  void _backToDashboard(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Widget _secondaryButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: PaymentTheme.textPrimary,
          side: const BorderSide(color: PaymentTheme.glassBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: PaymentTheme.textSecondary,
            fontSize: 13,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: PaymentTheme.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Divider(height: 1, color: Colors.white.withValues(alpha: 0.08)),
    );
  }
}
