import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../services/api_service.dart';
import '../../services/auth_provider.dart';
import '../../utils/theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common_widgets.dart';

class TransactionDetailScreen extends StatefulWidget {
  final String transactionId;
  const TransactionDetailScreen({super.key, required this.transactionId});
  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  Map<String, dynamic>? _tx;
  bool _loading = true;
  bool _actionLoading = false;
  String? _error;
  String _otp = '';
  bool _otpSent = false;
  String? _otpCode; // For demo — shows OTP returned from backend

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.getTransaction(widget.transactionId);
      setState(() => _tx = data);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _generateOTP() async {
    setState(() => _actionLoading = true);
    try {
      final res = await ApiService.generateOTP(widget.transactionId);
      setState(() {
        _otpSent = true;
        _otpCode = res['otpCode']; // Demo: show OTP code
      });
      _showSnack('OTP sent to your registered phone!', isError: false);
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<void> _approve() async {
    if (_otp.length != 6) { _showSnack('Enter 6-digit OTP', isError: true); return; }
    setState(() => _actionLoading = true);
    try {
      await ApiService.approveTransaction(widget.transactionId, _otp);
      _showSnack('Transaction approved!', isError: false);
      await _load();
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<void> _reject() async {
    if (_otp.length != 6) { _showSnack('Enter 6-digit OTP', isError: true); return; }
    final reason = await _showRejectDialog();
    if (reason == null) return;
    setState(() => _actionLoading = true);
    try {
      await ApiService.rejectTransaction(widget.transactionId, _otp, reason);
      _showSnack('Transaction rejected.', isError: false);
      await _load();
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<String?> _showRejectDialog() async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Reject Transaction', style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Provide a reason for rejection (optional):',
              style: GoogleFonts.sora(fontSize: 13, color: AppColors.textMuted)),
          const SizedBox(height: 12),
          TextField(controller: ctrl,
              decoration: const InputDecoration(hintText: 'e.g. Incorrect amount'),
              maxLines: 2),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red500, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, ctrl.text),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.sora()),
      backgroundColor: isError ? AppColors.red500 : AppColors.green500,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();

    if (_loading) return Scaffold(appBar: AppBar(), body: const Center(
        child: CircularProgressIndicator(color: AppColors.gold500)));
    if (_error != null) return Scaffold(appBar: AppBar(), body: Center(
        child: Text(_error!, style: GoogleFonts.sora(color: AppColors.red500))));

    final tx = _tx!;
    final isPending = tx['status'] == 'PENDING';
    final isInitiator = tx['initiatorId'] == auth.userId;
    final canApprove = tx['canApprove'] == true;

    return LoadingOverlay(
      loading: _actionLoading,
      child: Scaffold(
        appBar: AppBar(title: const Text('Transaction Details')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // Status + amount header
            SectionCard(child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                TypeBadge(tx['type'] ?? ''),
                StatusBadge(tx['status'] ?? 'PENDING'),
              ]),
              const SizedBox(height: 20),
              Text(formatAmount(tx['amount']), style: const TextStyle(
                  fontFamily: 'monospace', fontSize: 32, fontWeight: FontWeight.w800,
                  color: AppColors.gold400)),
              const SizedBox(height: 4),
              Text(tx['accountName'] ?? '', style: GoogleFonts.sora(
                  fontSize: 14, color: AppColors.textMuted)),
            ])),
            const SizedBox(height: 14),

            // Details
            SectionCard(title: 'TRANSACTION INFO', child: Column(children: [
              InfoRow(label: 'Account No.', value: tx['accountNumber'] ?? '', mono: true),
              InfoRow(label: 'Initiator', value: tx['initiatorName'] ?? ''),
              if (tx['description'] != null && tx['description'].isNotEmpty)
                InfoRow(label: 'Description', value: tx['description']),
              InfoRow(label: 'Created', value: formatDate(tx['createdAt'])),
              if (tx['executedAt'] != null)
                InfoRow(label: 'Executed', value: formatDate(tx['executedAt'])),
            ])),
            const SizedBox(height: 14),

            // MoMo specific
            if (tx['type'] == 'MOMO_TRANSFER') ...[
              SectionCard(title: 'MOMO DETAILS', child: Column(children: [
                InfoRow(label: 'Number', value: tx['momoNumber'] ?? '', mono: true),
                if (tx['momoRecipientName'] != null)
                  InfoRow(label: 'Recipient', value: tx['momoRecipientName']),
                if (tx['momoNetwork'] != null)
                  InfoRow(label: 'Network', value: tx['momoNetwork']),
              ])),
              const SizedBox(height: 14),
            ],

            // Withdrawal code (initiator only)
            if (tx['type'] == 'CASH_WITHDRAWAL' && isInitiator && tx['withdrawalCode'] != null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [AppColors.gold500.withOpacity(0.15), AppColors.gold500.withOpacity(0.05)]),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.gold500.withOpacity(0.3)),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('WITHDRAWAL CODE', style: GoogleFonts.sora(
                      fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.gold400, letterSpacing: 0.08)),
                  const SizedBox(height: 12),
                  Row(children: [
                    Text(tx['withdrawalCode'], style: const TextStyle(
                        fontFamily: 'monospace', fontSize: 32, fontWeight: FontWeight.w800,
                        color: AppColors.gold300, letterSpacing: 6)),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: const Icon(Icons.copy, color: AppColors.gold400),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: tx['withdrawalCode']));
                        _showSnack('Code copied!', isError: false);
                      },
                    ),
                  ]),
                  const SizedBox(height: 8),
                  Text('Expires: ${formatDate(tx['withdrawalCodeExpiresAt'])}',
                      style: GoogleFonts.sora(fontSize: 12, color: AppColors.textMuted)),
                  const SizedBox(height: 8),
                  Text('Share this code with someone to withdraw cash at the bank.',
                      style: GoogleFonts.sora(fontSize: 12, color: AppColors.textSecondary)),
                ]),
              ),
              const SizedBox(height: 14),
            ],

            // Approvals
            SectionCard(
              title: 'APPROVALS (${tx['approvedCount']}/${tx['requiredApprovals']} required)',
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: tx['requiredApprovals'] > 0
                        ? (tx['approvedCount'] / tx['requiredApprovals']).clamp(0.0, 1.0) : 0,
                    backgroundColor: AppColors.surface3,
                    color: AppColors.green500,
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 16),
                ...(tx['approvals'] as List<dynamic>? ?? []).map((a) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 18, backgroundColor: AppColors.surface3,
                      child: Text((a['signatoryName'] as String? ?? 'U')[0],
                          style: GoogleFonts.sora(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a['signatoryName'] ?? '', style: GoogleFonts.sora(fontWeight: FontWeight.w600, fontSize: 14)),
                      if (a['rejectionReason'] != null && (a['rejectionReason'] as String).isNotEmpty)
                        Text('Reason: ${a['rejectionReason']}',
                            style: GoogleFonts.sora(fontSize: 12, color: AppColors.red500)),
                    ])),
                    _approvalIcon(a['status']),
                  ]),
                )),
              ]),
            ),
            const SizedBox(height: 14),

            // OTP + Approve/Reject section
            if (canApprove && isPending) ...[
              SectionCard(
                title: 'YOUR ACTION REQUIRED',
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if (!_otpSent) ...[
                    Text('First, generate an OTP to verify your identity.',
                        style: GoogleFonts.sora(fontSize: 13, color: AppColors.textMuted)),
                    const SizedBox(height: 14),
                    GoldButton(label: 'Send OTP to My Phone', onPressed: _generateOTP,
                        icon: Icons.sms_outlined),
                  ] else ...[
                    if (_otpCode != null) Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: AppColors.gold500.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.gold500.withOpacity(0.2)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.info_outline, color: AppColors.gold400, size: 16),
                        const SizedBox(width: 8),
                        Text('Demo OTP: $_otpCode', style: const TextStyle(
                            fontFamily: 'monospace', fontSize: 16, fontWeight: FontWeight.w800,
                            color: AppColors.gold300)),
                      ]),
                    ),
                    Text('Enter the 6-digit OTP sent to your phone:',
                        style: GoogleFonts.sora(fontSize: 13, color: AppColors.textMuted)),
                    const SizedBox(height: 14),
                    PinCodeTextField(
                      appContext: context,
                      length: 6,
                      obscureText: false,
                      keyboardType: TextInputType.number,
                      animationType: AnimationType.fade,
                      pinTheme: PinTheme(
                        shape: PinCodeFieldShape.box,
                        borderRadius: BorderRadius.circular(10),
                        fieldHeight: 50, fieldWidth: 44,
                        activeFillColor: AppColors.surface3,
                        inactiveFillColor: AppColors.surface3,
                        selectedFillColor: AppColors.navy700,
                        activeColor: AppColors.gold500,
                        inactiveColor: AppColors.border,
                        selectedColor: AppColors.gold500,
                      ),
                      enableActiveFill: true,
                      onCompleted: (v) => setState(() => _otp = v),
                      onChanged: (v) => setState(() => _otp = v),
                    ),
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(child: SizedBox(height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.red500, foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          onPressed: _reject,
                          child: Text('Reject', style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
                        ),
                      )),
                      const SizedBox(width: 12),
                      Expanded(child: SizedBox(height: 48,
                        child: ElevatedButton(
                          onPressed: _approve,
                          child: Text('Approve', style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
                        ),
                      )),
                    ]),
                    const SizedBox(height: 10),
                    Center(child: TextButton(
                      onPressed: _generateOTP,
                      child: Text('Resend OTP', style: GoogleFonts.sora(color: AppColors.textMuted, fontSize: 13)),
                    )),
                  ],
                ]),
              ),
              const SizedBox(height: 14),
            ],

            const SizedBox(height: 40),
          ]),
        ),
      ),
    );
  }

  Widget _approvalIcon(String? status) {
    switch (status) {
      case 'APPROVED': return const Icon(Icons.check_circle, color: AppColors.green500);
      case 'REJECTED': return const Icon(Icons.cancel, color: AppColors.red500);
      default: return const Icon(Icons.access_time, color: AppColors.amber500);
    }
  }
}
