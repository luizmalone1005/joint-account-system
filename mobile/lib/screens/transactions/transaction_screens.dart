import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../services/auth_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/shared_widgets.dart';
import '../approvals/otp_verification_screen.dart';

// ============================================================
//  TRANSACTION LIST SCREEN
// ============================================================

class TransactionListScreen extends StatefulWidget {
  final String mode; // 'mine' | 'pending'
  final Function(Transaction) onTap;
  const TransactionListScreen({super.key, required this.mode, required this.onTap});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  List<Transaction> _transactions = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final txs = widget.mode == 'pending'
        ? await ApiService.getPendingApprovals()
        : await ApiService.getMyTransactions();
      setState(() => _transactions = txs);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.gold500,
      backgroundColor: AppColors.surface2,
      onRefresh: _load,
      child: _loading
        ? const Center(child: CircularProgressIndicator(color: AppColors.gold500))
        : _error != null
          ? EmptyState(emoji: '⚠️', title: 'Error', message: _error!)
          : _transactions.isEmpty
            ? EmptyState(
                emoji: widget.mode == 'pending' ? '✅' : '📋',
                title: widget.mode == 'pending' ? 'All caught up!' : 'No transactions',
                message: widget.mode == 'pending' ? 'No pending approvals.' : 'Your transactions will appear here.',
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _transactions.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _TransactionTile(tx: _transactions[i], onTap: () => widget.onTap(_transactions[i])),
              ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final Transaction tx;
  final VoidCallback onTap;
  const _TransactionTile({required this.tx, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                TypeBadge(tx.type),
                const SizedBox(width: 8),
                StatusBadge(tx.status),
                const Spacer(),
                Text(formatAmount(tx.amount),
                  style: GoogleFonts.jetBrainsMono(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              ],
            ),
            const SizedBox(height: 10),
            Text(tx.accountName,
              style: GoogleFonts.sora(fontSize: 14, fontWeight: FontWeight.w600)),
            Text('By ${tx.initiatorName}',
              style: GoogleFonts.sora(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 10),
            ApprovalProgress(approved: tx.approvedCount, required: tx.requiredApprovals),
            const SizedBox(height: 8),
            Text(formatDate(tx.createdAt),
              style: GoogleFonts.sora(fontSize: 11, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}

// ============================================================
//  TRANSACTION DETAIL SCREEN
// ============================================================

class TransactionDetailScreen extends StatefulWidget {
  final String transactionId;
  const TransactionDetailScreen({super.key, required this.transactionId});

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  Transaction? _tx;
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final tx = await ApiService.getTransaction(widget.transactionId);
      setState(() => _tx = tx);
    } catch (e) {
      showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy950,
      appBar: AppBar(
        title: const Text('Transaction Details'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator(color: AppColors.gold500))
        : _tx == null
          ? const EmptyState(emoji: '⚠️', title: 'Not found', message: 'Transaction could not be loaded.')
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    final tx = _tx!;
    final currentUserId = context.read<AuthProvider>().user?.id ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [TypeBadge(tx.type), const SizedBox(width: 8), StatusBadge(tx.status)],
                ),
                const SizedBox(height: 16),
                Text(formatAmount(tx.amount),
                  style: GoogleFonts.jetBrainsMono(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.gold400)),
                const SizedBox(height: 4),
                Text(tx.accountName, style: GoogleFonts.sora(fontSize: 15, fontWeight: FontWeight.w600)),
                Text(tx.accountNumber, style: GoogleFonts.jetBrainsMono(fontSize: 12, color: AppColors.textMuted)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Details card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader('Details'),
                _divider(),
                InfoRow(label: 'Initiator', value: tx.initiatorName),
                _divider(),
                if (tx.description != null) ...[InfoRow(label: 'Description', value: tx.description!), _divider()],
                InfoRow(label: 'Created', value: formatDate(tx.createdAt)),
                if (tx.executedAt != null) ...[_divider(), InfoRow(label: 'Executed', value: formatDate(tx.executedAt))],

                if (tx.isMomo) ...[
                  _divider(),
                  InfoRow(label: 'MoMo Number', valueWidget: Text(tx.momoNumber ?? '—',
                    style: GoogleFonts.jetBrainsMono(fontSize: 13, color: AppColors.textPrimary))),
                  if (tx.momoRecipientName != null) ...[_divider(), InfoRow(label: 'Recipient', value: tx.momoRecipientName!)],
                  if (tx.momoNetwork != null) ...[_divider(), InfoRow(label: 'Network', value: tx.momoNetwork!)],
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Withdrawal code (only for initiator)
          if (tx.isCash && tx.withdrawalCode != null && tx.initiatorId == currentUserId) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.gold500.withOpacity(0.15), AppColors.gold500.withOpacity(0.05)],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.gold500.withOpacity(0.4)),
              ),
              child: Column(
                children: [
                  Text('YOUR WITHDRAWAL CODE', style: GoogleFonts.sora(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.gold400, letterSpacing: 1)),
                  const SizedBox(height: 12),
                  Text(tx.withdrawalCode!,
                    style: GoogleFonts.jetBrainsMono(fontSize: 36, fontWeight: FontWeight.w800,
                      color: AppColors.gold400, letterSpacing: 6)),
                  const SizedBox(height: 12),
                  Text('Valid until ${formatDate(tx.withdrawalCodeExpiresAt)}',
                    style: GoogleFonts.sora(fontSize: 12, color: AppColors.textMuted)),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: tx.withdrawalCode!));
                      showSuccess(context, 'Code copied to clipboard');
                    },
                    icon: const Icon(Icons.copy, size: 16, color: AppColors.gold400),
                    label: Text('Copy Code', style: GoogleFonts.sora(color: AppColors.gold400, fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.gold500)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Approvals card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SectionHeader('Approvals'),
                    Text('${tx.approvedCount}/${tx.requiredApprovals} required',
                      style: GoogleFonts.sora(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
                const SizedBox(height: 4),
                ApprovalProgress(approved: tx.approvedCount, required: tx.requiredApprovals),
                const SizedBox(height: 16),
                ...tx.approvals.map((a) => _ApprovalRow(approval: a)),
              ],
            ),
          ),

          // Approve/Reject buttons — launch dedicated OTP verification screen
          if (tx.canApprove) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OtpVerificationScreen(
                          transaction: tx,
                          action: OtpAction.approve,
                          onSuccess: _load,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.check, size: 18),
                    label: Text('Approve', style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green500,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OtpVerificationScreen(
                          transaction: tx,
                          action: OtpAction.reject,
                          onSuccess: _load,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.close, size: 18),
                    label: Text('Reject', style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.red500,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _divider() => const Divider(color: AppColors.border, height: 1);
}

class _ApprovalRow extends StatelessWidget {
  final Approval approval;
  const _ApprovalRow({required this.approval});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (approval.status) {
      'APPROVED' => (Icons.check_circle, AppColors.green500),
      'REJECTED' => (Icons.cancel, AppColors.red500),
      _          => (Icons.pending_outlined, AppColors.amber500),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16, backgroundColor: AppColors.surface3,
            child: Text(approval.signatoryName[0], style: GoogleFonts.sora(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(approval.signatoryName, style: GoogleFonts.sora(fontSize: 13, fontWeight: FontWeight.w600)),
                if (approval.rejectionReason != null)
                  Text('Reason: ${approval.rejectionReason}', style: GoogleFonts.sora(fontSize: 11, color: AppColors.red500)),
              ],
            ),
          ),
          Icon(icon, color: color, size: 20),
        ],
      ),
    );
  }
}

// ============================================================
//  APPROVE / REJECT SECTION WITH OTP
// ============================================================

class _ApproveRejectSection extends StatefulWidget {
  final Transaction tx;
  final VoidCallback onDone;
  const _ApproveRejectSection({required this.tx, required this.onDone});

  @override
  State<_ApproveRejectSection> createState() => _ApproveRejectSectionState();
}

class _ApproveRejectSectionState extends State<_ApproveRejectSection> {
  String? _otpCode;
  String? _otpDemoCode;
  bool _otpLoading = false;
  bool _actionLoading = false;
  final _rejectReasonCtrl = TextEditingController();
  bool _showRejectReason = false;

  Future<void> _generateOtp() async {
    setState(() => _otpLoading = true);
    try {
      final res = await ApiService.generateOTP(widget.tx.id);
      setState(() => _otpDemoCode = res.otpCode);
      showSuccess(context, res.message);
    } catch (e) {
      showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _otpLoading = false);
    }
  }

  Future<void> _approve() async {
    if (_otpCode == null || _otpCode!.length < 6) {
      showError(context, 'Please enter your 6-digit OTP.');
      return;
    }
    setState(() => _actionLoading = true);
    try {
      await ApiService.approveTransaction(widget.tx.id, _otpCode!);
      showSuccess(context, 'Transaction approved!');
      widget.onDone();
    } catch (e) {
      showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<void> _reject() async {
    if (_otpCode == null || _otpCode!.length < 6) {
      showError(context, 'Please enter your 6-digit OTP.');
      return;
    }
    setState(() => _actionLoading = true);
    try {
      await ApiService.rejectTransaction(widget.tx.id, _otpCode!, reason: _rejectReasonCtrl.text.trim());
      showSuccess(context, 'Transaction rejected.');
      widget.onDone();
    } catch (e) {
      showError(context, e.toString());
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Your Action Required'),

          // Step 1: Generate OTP
          Text('Step 1: Request OTP', style: GoogleFonts.sora(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _otpLoading ? null : _generateOtp,
              icon: _otpLoading
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.gold500))
                : const Icon(Icons.sms_outlined, size: 18, color: AppColors.gold400),
              label: Text(_otpLoading ? 'Sending...' : 'Send OTP to My Phone',
                style: GoogleFonts.sora(fontWeight: FontWeight.w600, color: AppColors.gold400)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.gold500),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          // Demo OTP display
          if (_otpDemoCode != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.gold500.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.gold500.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Demo OTP: ', style: GoogleFonts.sora(fontSize: 13, color: AppColors.textMuted)),
                  Text(_otpDemoCode!, style: GoogleFonts.jetBrainsMono(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.gold400, letterSpacing: 4)),
                ],
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Step 2: Enter OTP
          Text('Step 2: Enter 6-digit OTP', style: GoogleFonts.sora(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          TextField(
            keyboardType: TextInputType.number,
            maxLength: 6,
            onChanged: (v) => setState(() => _otpCode = v),
            decoration: const InputDecoration(
              labelText: 'OTP Code',
              prefixIcon: Icon(Icons.lock_open_outlined, size: 18, color: AppColors.textMuted),
              counterText: '',
            ),
            style: GoogleFonts.jetBrainsMono(fontSize: 20, letterSpacing: 4, color: AppColors.textPrimary),
          ),

          // Reject reason
          if (_showRejectReason) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _rejectReasonCtrl,
              decoration: const InputDecoration(labelText: 'Reason for rejection (optional)'),
              style: GoogleFonts.sora(color: AppColors.textPrimary),
            ),
          ],

          const SizedBox(height: 20),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _actionLoading ? null : _approve,
                  icon: const Icon(Icons.check, size: 18),
                  label: Text('Approve', style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green500,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _actionLoading ? null : () {
                    setState(() => _showRejectReason = !_showRejectReason);
                    if (!_showRejectReason) _reject();
                  },
                  icon: Icon(_showRejectReason ? Icons.close : Icons.close, size: 18),
                  label: Text(_showRejectReason ? 'Confirm Reject' : 'Reject',
                    style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.red500,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
