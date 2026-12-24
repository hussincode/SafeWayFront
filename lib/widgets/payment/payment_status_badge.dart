import 'package:flutter/material.dart';

import '../../models/payment_model.dart';

/// Shared SafeWay payment visual tokens matching the existing dark obsidian &
/// crimson red glassmorphism design system used across Parent & Student UI.
class PaymentTheme {
  PaymentTheme._();

  static const Color bgDark = Color(0xFF070708);
  static const Color bgMid = Color(0xFF101012);
  static const Color bgElevated = Color(0xFF18181B);

  static const Color red = Color(0xFFD32F2F);
  static const Color brightRed = Color(0xFFEF4444);
  static const Color darkRed = Color(0xFF991B1B);
  static const Color burgundy = Color(0xFF65171B);

  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFFB8B8BC);
  static const Color textMuted = Color(0xFF77777D);

  static const Color glassFill = Color(0x14FFFFFF);
  static const Color glassCard = Color(0xE6101012);
  static const Color glassBorder = Color(0x22FFFFFF);

  // Semantic payment status colors
  static const Color paidGreen = Color(0xFF22C55E);
  static const Color pendingAmber = Color(0xFFF59E0B);
  static const Color errorRed = Color(0xFFEF4444);
  static const Color vodafoneRed = Color(0xFFE60000);
  static const Color visaBlue = Color(0xFF3B82F6);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [bgDark, bgMid, bgElevated],
  );

  static const LinearGradient primaryButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkRed, red],
  );

  static Color statusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return paidGreen;
      case PaymentStatus.pending:
        return pendingAmber;
      case PaymentStatus.overdue:
      case PaymentStatus.failed:
        return errorRed;
    }
  }

  static IconData statusIcon(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return Icons.check_circle_rounded;
      case PaymentStatus.pending:
        return Icons.schedule_rounded;
      case PaymentStatus.overdue:
        return Icons.warning_amber_rounded;
      case PaymentStatus.failed:
        return Icons.cancel_rounded;
    }
  }

  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

/// Reusable dark glass container matching SafeWay's dashboard cards.
class PaymentGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? borderColor;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  const PaymentGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.borderColor,
    this.backgroundColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xCC121215),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? PaymentTheme.glassBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// Reusable Scaffold shell for all payment screens with SafeWay's dark theme
/// and ambient crimson glow.
class PaymentScaffold extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final Widget body;
  final Widget? trailing;
  final Widget? bottomBar;
  final bool showBackButton;

  const PaymentScaffold({
    super.key,
    required this.title,
    this.eyebrow = 'SAFEWAY PAYMENTS',
    required this.body,
    this.trailing,
    this.bottomBar,
    this.showBackButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaymentTheme.bgDark,
      bottomNavigationBar: bottomBar,
      body: Container(
        decoration: const BoxDecoration(gradient: PaymentTheme.backgroundGradient),
        child: Stack(
          children: [
            const Positioned(
              top: -120,
              right: -100,
              child: _AmbientGlowOrb(color: PaymentTheme.darkRed, size: 280),
            ),
            const Positioned(
              bottom: -140,
              left: -120,
              child: _AmbientGlowOrb(color: PaymentTheme.burgundy, size: 260),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                    child: Row(
                      children: [
                        if (showBackButton) ...[
                          GestureDetector(
                            onTap: () => Navigator.of(context).maybePop(),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: PaymentTheme.glassFill,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: PaymentTheme.glassBorder),
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: PaymentTheme.textPrimary,
                                size: 17,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (eyebrow != null) ...[
                                Text(
                                  eyebrow!.toUpperCase(),
                                  style: const TextStyle(
                                    color: PaymentTheme.brightRed,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 2),
                              ],
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: PaymentTheme.textPrimary,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (trailing != null) ...[
                          const SizedBox(width: 10),
                          trailing!,
                        ],
                      ],
                    ),
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientGlowOrb extends StatelessWidget {
  final Color color;
  final double size;

  const _AmbientGlowOrb({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.22),
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reusable primary red gradient button with loading & disabled states.
class PaymentPrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double height;

  const PaymentPrimaryButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.isLoading = false,
    this.height = 54,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    return Opacity(
      opacity: enabled || isLoading ? 1.0 : 0.45,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: enabled ? onPressed : null,
          child: Ink(
            height: height,
            decoration: BoxDecoration(
              gradient: PaymentTheme.primaryButtonGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: PaymentTheme.red.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.3,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, color: Colors.white, size: 19),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Clear pill badge displaying a payment status (`Paid`, `Pending`, `Overdue`,
/// `Failed`).
class PaymentStatusBadge extends StatelessWidget {
  final PaymentStatus status;
  final bool compact;

  const PaymentStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = PaymentTheme.statusColor(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 5 : 6,
            height: compact ? 5 : 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: compact ? 5 : 6),
          Text(
            status.label.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: compact ? 9.5 : 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }
}
