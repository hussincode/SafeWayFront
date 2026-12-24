import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/payment_model.dart';
import '../../providers/payment_provider.dart';
import '../../widgets/payment/payment_status_badge.dart';
import '../../widgets/payment/permission_switch.dart';

/// Screen 2: Student Payment Permission management for Parents.
/// Toggling permission applies immediately to ALL monthly subscriptions for
/// that student in the shared [PaymentProvider].
class PaymentPermissionScreen extends StatelessWidget {
  const PaymentPermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PaymentProvider>(
      builder: (context, provider, _) {
        final students = provider.uniqueStudents;

        return PaymentScaffold(
          title: 'Student Payment Permission',
          eyebrow: 'PARENT CONTROLS',
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PaymentGlassCard(
                  backgroundColor: PaymentTheme.pendingAmber.withValues(alpha: 0.08),
                  borderColor: PaymentTheme.pendingAmber.withValues(alpha: 0.3),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: PaymentTheme.pendingAmber,
                        size: 20,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'When enabled, your child can initiate bus subscription payments for ALL monthly subscriptions—not just a single month. By default, this permission is disabled.',
                          style: TextStyle(
                            color: PaymentTheme.textSecondary,
                            fontSize: 12.5,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'YOUR CHILDREN',
                  style: TextStyle(
                    color: PaymentTheme.brightRed,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                ...students.map(
                  (student) => Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: _buildStudentPermissionBlock(
                      context,
                      provider,
                      student,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                PaymentGlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'HOW IT WORKS',
                        style: TextStyle(
                          color: PaymentTheme.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _ruleRow(
                        Icons.check_circle_outline_rounded,
                        'Disabled by default for safety and parent control.',
                      ),
                      const SizedBox(height: 8),
                      _ruleRow(
                        Icons.calendar_month_outlined,
                        'Applies across all monthly subscriptions automatically.',
                      ),
                      const SizedBox(height: 8),
                      _ruleRow(
                        Icons.sync_rounded,
                        'Updates the Student Payment Dashboard immediately (local simulation).',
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

  Widget _buildStudentPermissionBlock(
    BuildContext context,
    PaymentProvider provider,
    StudentSubscription student,
  ) {
    final isAllowed = provider.isStudentPaymentAllowed(student.studentId);
    final isPrimarySimulatedStudent =
        provider.activeStudentId == student.studentId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PaymentGlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [PaymentTheme.red, PaymentTheme.darkRed],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  PaymentTheme.initials(student.studentName),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            student.studentName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: PaymentTheme.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (isPrimarySimulatedStudent) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: PaymentTheme.red.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: PaymentTheme.red.withValues(alpha: 0.4),
                              ),
                            ),
                            child: const Text(
                              'ACTIVE',
                              style: TextStyle(
                                color: PaymentTheme.brightRed,
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${student.grade} • ID: ${student.studentCode} • ${student.busNumber}',
                      style: const TextStyle(
                        color: PaymentTheme.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              _statusChip(isAllowed),
            ],
          ),
        ),
        const SizedBox(height: 10),
        PermissionSwitch(
          title: 'Allow Student to Pay',
          subtitle: isAllowed
              ? 'Enabled for all monthly subscriptions'
              : 'Disabled — student cannot initiate payments',
          value: isAllowed,
          onChanged: (nextValue) async {
            if (!nextValue) {
              final confirmed = await showDisablePermissionDialog(
                context,
                studentName: student.studentName,
              );
              if (!confirmed) return;
            }
            provider.setStudentPaymentPermission(student.studentId, nextValue);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: PaymentTheme.bgElevated,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: PaymentTheme.glassBorder),
                ),
                content: Text(
                  nextValue
                      ? 'Payment permission enabled for ${student.studentName}.'
                      : 'Payment permission disabled for ${student.studentName}.',
                  style: const TextStyle(color: PaymentTheme.textPrimary),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _statusChip(bool enabled) {
    final color = enabled ? PaymentTheme.paidGreen : PaymentTheme.errorRed;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        enabled ? 'ENABLED' : 'DISABLED',
        style: TextStyle(
          color: color,
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.7,
        ),
      ),
    );
  }

  Widget _ruleRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: PaymentTheme.brightRed, size: 17),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: PaymentTheme.textSecondary,
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
