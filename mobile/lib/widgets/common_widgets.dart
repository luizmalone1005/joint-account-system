import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/theme.dart';
import '../utils/formatters.dart';

// ── Status Badge ──────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final styles = {
      'PENDING':   [AppColors.amber100, AppColors.amber500],
      'APPROVED':  [AppColors.blue100,  AppColors.blue500],
      'COMPLETED': [AppColors.green100, AppColors.green500],
      'CANCELLED': [AppColors.red100,   AppColors.red500],
      'WITHDRAWN': [AppColors.purple100, AppColors.purple500],
    };
    final s = styles[status] ?? [AppColors.surface3, AppColors.textMuted];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: s[0], borderRadius: BorderRadius.circular(999)),
      child: Text(status, style: GoogleFonts.sora(fontSize: 11, fontWeight: FontWeight.w700, color: s[1],
          letterSpacing: 0.06)),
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
      child: Text(isMomo ? '📱 MoMo' : '💵 Cash',
          style: GoogleFonts.sora(fontSize: 11, fontWeight: FontWeight.w700,
              color: isMomo ? const Color(0xFF0369A1) : AppColors.purple500)),
    );
  }
}

// ── Section Card ──────────────────────────────────────────────
class SectionCard extends StatelessWidget {
  final String? title;
  final Widget child;
  final EdgeInsets? padding;
  const SectionCard({super.key, this.title, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Text(title!, style: GoogleFonts.sora(fontSize: 11, fontWeight: FontWeight.w700,
                color: AppColors.textMuted, letterSpacing: 0.08)),
          ),
        Padding(padding: padding ?? const EdgeInsets.all(20), child: child),
      ]),
    );
  }
}

// ── Info Row ──────────────────────────────────────────────────
class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;
  const InfoRow({super.key, required this.label, required this.value, this.mono = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 120,
            child: Text(label, style: GoogleFonts.sora(fontSize: 12, color: AppColors.textMuted))),
        Expanded(child: Text(value,
            style: mono
                ? const TextStyle(fontFamily: 'monospace', fontSize: 13, color: AppColors.textPrimary)
                : GoogleFonts.sora(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
      ]),
    );
  }
}

// ── Loading Overlay ───────────────────────────────────────────
class LoadingOverlay extends StatelessWidget {
  final bool loading;
  final Widget child;
  const LoadingOverlay({super.key, required this.loading, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      child,
      if (loading)
        Container(
          color: Colors.black45,
          child: const Center(child: CircularProgressIndicator(color: AppColors.gold500)),
        ),
    ]);
  }
}

// ── Empty State ───────────────────────────────────────────────
class EmptyStateWidget extends StatelessWidget {
  final String emoji;
  final String title;
  final String message;
  const EmptyStateWidget({super.key, required this.emoji, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(title, style: GoogleFonts.sora(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center,
              style: GoogleFonts.sora(fontSize: 14, color: AppColors.textMuted)),
        ]),
      ),
    );
  }
}

// ── Gold Button ───────────────────────────────────────────────
class GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  const GoldButton({super.key, required this.label, this.onPressed, this.loading = false, this.icon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(width: 22, height: 22,
                child: CircularProgressIndicator(color: AppColors.navy950, strokeWidth: 2.5))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                Text(label),
              ]),
      ),
    );
  }
}

// ── Amount Display ────────────────────────────────────────────
class AmountDisplay extends StatelessWidget {
  final dynamic amount;
  final double fontSize;
  const AmountDisplay(this.amount, {super.key, this.fontSize = 28});

  @override
  Widget build(BuildContext context) => Text(
    formatAmount(amount),
    style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold,
        color: AppColors.gold400, fontSize: 28),
  );
}
