import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../widgets/shared_widgets.dart';

// ============================================================
//  OTP VERIFICATION SCREEN
//  Dedicated screen for requesting and entering OTP before
//  approving or rejecting a transaction.
// ============================================================

enum OtpAction { approve, reject }

class OtpVerificationScreen extends StatefulWidget {
  final Transaction transaction;
  final OtpAction action;
  final VoidCallback onSuccess;

  const OtpVerificationScreen({
    super.key,
    required this.transaction,
    required this.action,
    required this.onSuccess,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  // OTP input controllers for each digit
  final List<TextEditingController> _digitControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  String? _demoOtp;
  String? _otpExpiresAt;
  bool _otpSent = false;
  bool _otpLoading = false;
  bool _actionLoading = false;
  final _rejectReasonCtrl = TextEditingController();

  String get _enteredOtp =>
      _digitControllers.map((c) => c.text).join();

  bool get _isApprove => widget.action == OtpAction.approve;

  @override
  void dispose() {
    for (final c in _digitControllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    _rejectReasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _requestOtp() async {
    setState(() => _otpLoading = true);
    try {
      final res = await ApiService.generateOTP(widget.transaction.id);
      setState(() {
        _demoOtp = res.otpCode;
        _otpExpiresAt = res.expiresAt;
        _otpSent = true;
      });
      showSuccess(context, res.message);
    } catch (e) {
      showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _otpLoading = false);
    }
  }

  Future<void> _submit() async {
    if (_enteredOtp.length < 6) {
      showError(context, 'Please enter all 6 digits of your OTP.');
      return;
    }
    setState(() => _actionLoading = true);
    try {
      if (_isApprove) {
        await ApiService.approveTransaction(widget.transaction.id, _enteredOtp);
        showSuccess(context, '✅ Transaction approved successfully!');
      } else {
        await ApiService.rejectTransaction(
          widget.transaction.id,
          _enteredOtp,
          reason: _rejectReasonCtrl.text.trim(),
        );
        showSuccess(context, '❌ Transaction rejected.');
      }
      widget.onSuccess();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy950,
      appBar: AppBar(
        title: Text(_isApprove ? 'Approve Transaction' : 'Reject Transaction'),
        backgroundColor: _isApprove
            ? AppColors.navy900
            : AppColors.red500.withOpacity(0.2),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Transaction summary card
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader('Transaction Summary'),
                  InfoRow(label: 'Account', value: widget.transaction.accountName),
                  const Divider(color: AppColors.border, height: 1),
                  InfoRow(
                    label: 'Amount',
                    valueWidget: Text(
                      formatAmount(widget.transaction.amount),
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.gold400,
                      ),
                    ),
                  ),
                  const Divider(color: AppColors.border, height: 1),
                  InfoRow(label: 'Initiated by', value: widget.transaction.initiatorName),
                  const Divider(color: AppColors.border, height: 1),
                  InfoRow(label: 'Type', valueWidget: TypeBadge(widget.transaction.type)),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Action intent banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isApprove
                    ? AppColors.green500.withOpacity(0.1)
                    : AppColors.red500.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isApprove
                      ? AppColors.green500.withOpacity(0.3)
                      : AppColors.red500.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isApprove ? Icons.check_circle_outline : Icons.cancel_outlined,
                    color: _isApprove ? AppColors.green500 : AppColors.red500,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _isApprove
                          ? 'You are about to APPROVE this transaction. Verify your identity with OTP first.'
                          : 'You are about to REJECT this transaction. This will immediately CANCEL it for all parties.',
                      style: GoogleFonts.sora(
                        fontSize: 13,
                        color: _isApprove ? AppColors.green500 : AppColors.red500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Step 1: Request OTP
            const SectionHeader('Step 1 — Request OTP'),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _otpLoading ? null : _requestOtp,
                icon: _otpLoading
                    ? const SizedBox(
                        width: 16, height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold500))
                    : const Icon(Icons.sms_outlined, size: 18, color: AppColors.gold400),
                label: Text(
                  _otpLoading
                      ? 'Sending...'
                      : _otpSent
                          ? 'Resend OTP'
                          : 'Send OTP to My Phone',
                  style: GoogleFonts.sora(fontWeight: FontWeight.w600, color: AppColors.gold400),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: AppColors.gold500),
                ),
              ),
            ),

            // Demo OTP display (remove in production)
            if (_demoOtp != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.gold500.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.gold500.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      'DEMO — OTP CODE',
                      style: GoogleFonts.sora(
                        fontSize: 10, fontWeight: FontWeight.w700,
                        color: AppColors.gold400, letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _demoOtp!,
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 32, fontWeight: FontWeight.w800,
                        color: AppColors.gold400, letterSpacing: 8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Expires at $_otpExpiresAt',
                      style: GoogleFonts.sora(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Step 2: Enter OTP digits
            const SectionHeader('Step 2 — Enter 6-Digit OTP'),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (i) {
                return SizedBox(
                  width: 48,
                  height: 56,
                  child: TextField(
                    controller: _digitControllers[i],
                    focusNode: _focusNodes[i],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 22, fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                      filled: true,
                      fillColor: AppColors.surface3,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppColors.gold500, width: 2),
                      ),
                    ),
                    onChanged: (v) {
                      if (v.isNotEmpty && i < 5) {
                        _focusNodes[i + 1].requestFocus();
                      } else if (v.isEmpty && i > 0) {
                        _focusNodes[i - 1].requestFocus();
                      }
                      setState(() {});
                    },
                  ),
                );
              }),
            ),

            // Reject reason (only for reject action)
            if (!_isApprove) ...[
              const SizedBox(height: 20),
              const SectionHeader('Rejection Reason (Optional)'),
              TextField(
                controller: _rejectReasonCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Explain why you are rejecting this transaction...',
                ),
                style: GoogleFonts.sora(color: AppColors.textPrimary),
              ),
            ],

            const SizedBox(height: 32),

            // Submit button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (_actionLoading || _enteredOtp.length < 6) ? null : _submit,
                icon: _actionLoading
                    ? const SizedBox(
                        width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Icon(_isApprove ? Icons.check : Icons.close, size: 18),
                label: Text(
                  _actionLoading
                      ? 'Processing...'
                      : _isApprove
                          ? 'Confirm Approval'
                          : 'Confirm Rejection',
                  style: GoogleFonts.sora(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isApprove ? AppColors.green500 : AppColors.red500,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),

            const SizedBox(height: 12),
            Center(
              child: Text(
                'OTP expires 5 minutes after being sent.',
                style: GoogleFonts.sora(fontSize: 11, color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
