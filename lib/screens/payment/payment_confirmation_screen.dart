import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/payment_model.dart';
import '../../providers/payment_provider.dart';
import '../../widgets/payment/payment_status_badge.dart';
import 'payment_result_screen.dart';

/// Screen 5: Payment Confirmation.
/// Displays final simulated summary and prevents duplicate submissions while
/// processing. Includes a compact outcome selector so all 3 result states
/// (Success, Pending, Failed) can be previewed cleanly during testing.
class PaymentConfirmationScreen extends StatelessWidget {
  final PaymentRole role;

  const PaymentConfirmationScreen({
    super.key,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<PaymentProvider>(
      builder: (context, provider, _) {
        final subscription = provider.selectedSubscription;
        final method = provider.selectedPaymentMethod;
        final isProcessing = provider.isProcessing;

        if (subscription == null || method == null) {
          return const PaymentScaffold(
            title: 'Confirm Payment',
            body: Center(
              child: Text(
                'Payment details are missing.',
                style: TextStyle(color: PaymentTheme.textSecondary),
              ),
            ),
          );
        }

        return PaymentScaffold(
          title: 'Confirm Payment',
          eyebrow: 'STEP 2 OF 2',
          bottomBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PaymentPrimaryButton(
                    label: isProcessing ? 'Processing...' : 'Confirm Payment',
                    icon: Icons.check_circle_outline_rounded,
                    isLoading: isProcessing,
                    onPressed: isProcessing
                        ? null
                        : () => _confirmPayment(context, provider),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: TextButton(
                      onPressed: isProcessing
                          ? null
                          : () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: PaymentTheme.textSecondary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: PaymentTheme.glassBorder),
                        ),
                      ),
                      child: const Text(
                        'Back',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PaymentGlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'REVIEW ORDER DETAILS',
                        style: TextStyle(
                          color: PaymentTheme.brightRed,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _detailRow('Student Name', subscription.studentName),
                      _divider(),
                      _detailRow(
                        'Subscription Month',
                        subscription.subscriptionMonth,
                      ),
                      _divider(),
                      _detailRow(
                        'Subscription Amount',
                        formatCurrency(subscription.amount),
                      ),
                      _divider(),
                      _detailRow('Payment Method', method.displayName),
                      _divider(),
                      _detailRow('Initiated By', role.label),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: PaymentTheme.red.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: PaymentTheme.red.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Amount',
                              style: TextStyle(
                                color: PaymentTheme.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              formatCurrency(subscription.amount),
                              style: const TextStyle(
                                color: PaymentTheme.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _buildSimulationPicker(provider),
                const SizedBox(height: 14),
                const PaymentGlassCard(
                  padding: EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: PaymentTheme.pendingAmber,
                        size: 18,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'This step simulates confirmation locally. No real payment will be charged.',
                          style: TextStyle(
                            color: PaymentTheme.textSecondary,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmPayment(
    BuildContext context,
    PaymentProvider provider,
  ) async {
    final result = await provider.processSimulatedPayment(role: role);
    if (!context.mounted) return;

    if (result.isBlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: PaymentTheme.bgElevated,
          behavior: SnackBarBehavior.floating,
          content: Text(
            result.errorMessage ?? PaymentProvider.permissionDeniedMessage,
            style: const TextStyle(color: PaymentTheme.textPrimary),
          ),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentResultScreen(
          result: result,
          role: role,
        ),
      ),
    );
  }

  Widget _buildSimulationPicker(PaymentProvider provider) {
    return PaymentGlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SIMULATE RESULT (DEMO ONLY)',
            style: TextStyle(
              color: PaymentTheme.textMuted,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: PaymentOutcome.values.map((outcome) {
              final selected = provider.simulatedOutcome == outcome;
              final Color color;
              switch (outcome) {
                case PaymentOutcome.success:
                  color = PaymentTheme.paidGreen;
                  break;
                case PaymentOutcome.pending:
                  color = PaymentTheme.pendingAmber;
                  break;
                case PaymentOutcome.failed:
                  color = PaymentTheme.errorRed;
                  break;
              }
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: outcome == PaymentOutcome.failed ? 0 : 8,
                  ),
                  child: GestureDetector(
                    onTap: provider.isProcessing
                        ? null
                        : () => provider.setSimulatedOutcome(outcome),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: selected
                            ? color.withValues(alpha: 0.18)
                            : Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? color : PaymentTheme.glassBorder,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        outcome.label,
                        style: TextStyle(
                          color: selected ? color : PaymentTheme.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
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
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Divider(height: 1, color: Colors.white.withValues(alpha: 0.07)),
    );
  }
}
