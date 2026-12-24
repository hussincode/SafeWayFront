import 'package:flutter/material.dart';

import '../../models/payment_model.dart';
import 'payment_status_badge.dart';

/// Selectable payment method card for Vodafone Cash or Visa / Mastercard.
class PaymentMethodCard extends StatelessWidget {
  final PaymentMethodType method;
  final bool isSelected;
  final VoidCallback onTap;

  const PaymentMethodCard({
    super.key,
    required this.method,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isVodafone = method == PaymentMethodType.vodafoneCash;
    final accentColor = isVodafone
        ? PaymentTheme.vodafoneRed
        : PaymentTheme.visaBlue;

    return PaymentGlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      backgroundColor: isSelected
          ? accentColor.withValues(alpha: 0.12)
          : const Color(0xCC121215),
      borderColor: isSelected
          ? accentColor.withValues(alpha: 0.85)
          : PaymentTheme.glassBorder,
      child: Row(
        children: [
          _buildBrandIcon(isVodafone, accentColor),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        method.displayName,
                        style: const TextStyle(
                          color: PaymentTheme.textPrimary,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!isVodafone) _buildCardChips(),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  method.description,
                  style: const TextStyle(
                    color: PaymentTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? accentColor : PaymentTheme.textMuted,
                width: isSelected ? 2 : 1.6,
              ),
              color: isSelected
                  ? accentColor.withValues(alpha: 0.2)
                  : Colors.transparent,
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accentColor,
                      ),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildBrandIcon(bool isVodafone, Color accentColor) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
      ),
      child: Icon(
        isVodafone
            ? Icons.account_balance_wallet_rounded
            : Icons.credit_card_rounded,
        color: isVodafone ? const Color(0xFFFF4D4D) : const Color(0xFF60A5FA),
        size: 26,
      ),
    );
  }

  Widget _buildCardChips() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _chip('VISA', const Color(0xFF1D4ED8)),
        const SizedBox(width: 4),
        _chip('MC', const Color(0xFFEA580C)),
      ],
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.24),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
