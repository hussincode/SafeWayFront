import 'package:flutter/material.dart';

import 'payment_status_badge.dart';

/// Reusable permission toggle card used by Parents to grant or revoke a
/// student's permission to pay monthly subscriptions.
class PermissionSwitch extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const PermissionSwitch({
    super.key,
    this.title = 'Allow Student to Pay',
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = value ? PaymentTheme.paidGreen : PaymentTheme.textMuted;

    return PaymentGlassCard(
      padding: const EdgeInsets.all(16),
      borderColor: value
          ? PaymentTheme.paidGreen.withValues(alpha: 0.45)
          : PaymentTheme.glassBorder,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withValues(alpha: 0.35)),
            ),
            child: Icon(
              value ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: PaymentTheme.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: PaymentTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: PaymentTheme.paidGreen,
            inactiveThumbColor: PaymentTheme.textSecondary,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.12),
          ),
        ],
      ),
    );
  }
}

/// Shows a confirmation dialog before disabling Student Payment Permission.
Future<bool> showDisablePermissionDialog(
  BuildContext context, {
  required String studentName,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: PaymentTheme.bgElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: PaymentTheme.glassBorder),
      ),
      title: const Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: PaymentTheme.pendingAmber,
            size: 24,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Disable Permission?',
              style: TextStyle(
                color: PaymentTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        '$studentName will no longer be able to initiate payments for any monthly subscription until you grant permission again.',
        style: const TextStyle(
          color: PaymentTheme.textSecondary,
          fontSize: 13.5,
          height: 1.45,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text(
            'Cancel',
            style: TextStyle(
              color: PaymentTheme.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: PaymentTheme.red,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text(
            'Disable',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}
