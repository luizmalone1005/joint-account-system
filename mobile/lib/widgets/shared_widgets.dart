import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../utils/theme.dart';

// ============================================================
//  SHARED WIDGETS
// ============================================================

// ── Amount formatter ─────────────────────────────────────────
String formatAmount(double amount) {
  final formatter = NumberFormat.currency(locale: 'en_GH', symbol: 'GHS ', decimalDigits: 2);
  return formatter.format(amount);
}

String formatDate(String? dateStr) {
  if (dateStr == null || dateStr.isEmpty) return '—';
  try {
    final dt = DateTime.parse(dateStr);
    return DateFormat('dd MMM yyyy, h:mm a').format(dt.toLocal());
  } catch (_) {
    return dateStr;
  }
}

// ── Status Badge ─────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final config = switch (status) {
      'PENDING'   => (AppColors.amber100, AppColors.amber500),
      'APPROVED'  => (AppColors.blue100,  AppColors.blue500),
      'COMPLETED' => (AppColors.green100, AppColors.green500),
      'CANCELLED' => (AppColors.red100,   AppColors.red500),
      'WITHDRAWN' => (AppColors.purple100,AppColors.purple500),
      _           => (AppColors.surface3, AppColors.textMuted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: config.$1,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status,
        style: GoogleFonts.sora(
          fontSize: 11, fontWeight: FontWeight.w600,
          color: config.$2, letterSpacing: 0.5,
        ),
      ),
    );
  }
}

// ── Type Badge ────────────────────────────────────────────────
class TypeBadge extends StatelessWidget {
  final String type;
  const TypeBadge(this.type, {super.key});

  @override
  Widget build(BuildContext context) {
    final isMomo = type == 'MOMO_TRANSFER';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isMomo ? const Color(0xFFE0F2FE) : AppColors.purple100,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        isMomo ? '📱 MoMo' : '💵 Cash',
        style: GoogleFonts.sora(
          fontSize: 11, fontWeight: FontWeight.w600,
          color: isMomo ? const Color(0xFF0369A1) : AppColors.purple500,
        ),
      ),
    );
  }
}

// ── App Card ─────────────────────────────────────────────────
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;

  const AppCard({super.key, required this.child, this.padding, this.onTap});

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: card);
    }
    return card;
  }
}

// ── Info Row ─────────────────────────────────────────────────
class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? valueWidget;

  const InfoRow({super.key, required this.label, this.value = '', this.valueWidget});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label,
              style: GoogleFonts.sora(fontSize: 12, color: AppColors.textMuted,
                fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: valueWidget ?? Text(value,
              style: GoogleFonts.sora(fontSize: 13, color: AppColors.textPrimary,
                fontWeight: FontWeight.w500),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Section Header ────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: GoogleFonts.sora(
          fontSize: 11, fontWeight: FontWeight.w600,
          color: AppColors.textMuted, letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ── Loading overlay ───────────────────────────────────────────
class LoadingOverlay extends StatelessWidget {
  final bool loading;
  final Widget child;
  const LoadingOverlay({super.key, required this.loading, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (loading)
          Container(
            color: Colors.black45,
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.gold500),
            ),
          ),
      ],
    );
  }
}

// ── Error Snackbar helper ─────────────────────────────────────
void showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message, style: GoogleFonts.sora()),
    backgroundColor: AppColors.red500,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    margin: const EdgeInsets.all(16),
  ));
}

void showSuccess(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message, style: GoogleFonts.sora()),
    backgroundColor: AppColors.green500,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    margin: const EdgeInsets.all(16),
  ));
}

// ── Approval progress bar ─────────────────────────────────────
class ApprovalProgress extends StatelessWidget {
  final int approved;
  final int required;
  const ApprovalProgress({super.key, required this.approved, required this.required});

  @override
  Widget build(BuildContext context) {
    final progress = required > 0 ? (approved / required).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Approvals', style: GoogleFonts.sora(fontSize: 12, color: AppColors.textMuted)),
            Text('$approved / $required',
              style: GoogleFonts.sora(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: AppColors.surface3,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.green500),
            minHeight: 5,
          ),
        ),
      ],
    );
  }
}

// ── Empty state ───────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final String emoji;
  final String title;
  final String message;
  const EmptyState({super.key, required this.emoji, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text(title, style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700,
              color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(message, style: GoogleFonts.sora(fontSize: 13, color: AppColors.textMuted),
              textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
