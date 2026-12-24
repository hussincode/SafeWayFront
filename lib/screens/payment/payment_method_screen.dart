import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/payment_model.dart';
import '../../providers/payment_provider.dart';
import '../../widgets/payment/payment_method_card.dart';
import '../../widgets/payment/payment_status_badge.dart';
import 'payment_confirmation_screen.dart';

/// Screen 4: Payment Method Selection.
/// Allows the user to choose exactly one payment method (Vodafone Cash or
/// Visa / Mastercard), displays the selected method in the summary, and
/// guards student access if permission was revoked.
class PaymentMethodScreen extends StatelessWidget {
  final PaymentRole role;

  const PaymentMethodScreen({
    super.key,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<PaymentProvider>(
      builder: (context, provider, _) {
        final subscription = provider.selectedSubscription;
        if (subscription == null) {
          return PaymentScaffold(
            title: 'Payment Method',
            body: const Center(
              child: Text(
                'No subscription selected.',
                style: TextStyle(color: PaymentTheme.textSecondary),
              ),
            ),
          );
        }

        final isAllowed = provider.canInitiatePayment(
          role: role,
          studentId: subscription.studentId,
        );
        final selectedMethod = provider.selectedPaymentMethod;

        return PaymentScaffold(
          title: 'Payment Method',
          eyebrow: 'STEP 1 OF 2',
          bottomBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: PaymentPrimaryButton(
                label: 'Continue',
                icon: Icons.arrow_forward_rounded,
                onPressed: (!isAllowed || selectedMethod == null)
                    ? null
                    : () => _continueToConfirmation(context, provider),
              ),
            ),
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isAllowed) ...[
                  PaymentGlassCard(
                    backgroundColor:
                        PaymentTheme.errorRed.withValues(alpha: 0.12),
                    borderColor: PaymentTheme.errorRed.withValues(alpha: 0.4),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.block_rounded,
                          color: PaymentTheme.errorRed,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            PaymentProvider.permissionDeniedMessage,
                            style: TextStyle(
                              color: PaymentTheme.textPrimary,
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                _buildSummaryCard(subscription, selectedMethod),
                const SizedBox(height: 24),
                const Text(
                  'SELECT PAYMENT METHOD',
                  style: TextStyle(
                    color: PaymentTheme.brightRed,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                PaymentMethodCard(
                  method: PaymentMethodType.vodafoneCash,
                  isSelected: selectedMethod == PaymentMethodType.vodafoneCash,
                  onTap: () => provider.selectPaymentMethod(
                    PaymentMethodType.vodafoneCash,
                  ),
                ),
                const SizedBox(height: 12),
                PaymentMethodCard(
                  method: PaymentMethodType.visaMastercard,
                  isSelected: selectedMethod == PaymentMethodType.visaMastercard,
                  onTap: () => provider.selectPaymentMethod(
                    PaymentMethodType.visaMastercard,
                  ),
                ),
                const SizedBox(height: 18),
                PaymentGlassCard(
                  padding: const EdgeInsets.all(14),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.security_rounded,
                        color: PaymentTheme.textMuted,
                        size: 18,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Simulation mode: No real card details, wallet numbers, or transactions are processed in this version.',
                          style: TextStyle(
                            color: PaymentTheme.textMuted,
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

  void _continueToConfirmation(
    BuildContext context,
    PaymentProvider provider,
  ) {
    final subscription = provider.selectedSubscription;
    if (subscription == null) return;

    // Re-check student permission before moving forward.
    if (!provider.canInitiatePayment(
      role: role,
      studentId: subscription.studentId,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: PaymentTheme.bgElevated,
          behavior: SnackBarBehavior.floating,
          content: Text(
            PaymentProvider.permissionDeniedMessage,
            style: TextStyle(color: PaymentTheme.textPrimary),
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentConfirmationScreen(role: role),
      ),
    );
  }

  Widget _buildSummaryCard(
    StudentSubscription subscription,
    PaymentMethodType? selectedMethod,
  ) {
    return PaymentGlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PAYMENT SUMMARY',
            style: TextStyle(
              color: PaymentTheme.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          _row('Student', subscription.studentName),
          const SizedBox(height: 8),
          _row('Month', subscription.subscriptionMonth),
          const SizedBox(height: 8),
          _row(
            'Selected Method',
            selectedMethod?.displayName ?? 'Not selected',
            valueColor: selectedMethod != null
                ? PaymentTheme.brightRed
                : PaymentTheme.textMuted,
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: Colors.white.withValues(alpha: 0.08)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subscription Amount',
                style: TextStyle(
                  color: PaymentTheme.textSecondary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                formatCurrency(subscription.amount),
                style: const TextStyle(
                  color: PaymentTheme.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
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
            style: TextStyle(
              color: valueColor ?? PaymentTheme.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
