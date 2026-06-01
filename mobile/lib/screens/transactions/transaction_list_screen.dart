import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common_widgets.dart';
import 'transaction_detail_screen.dart';

class TransactionListScreen extends StatefulWidget {
  final String? accountId;
  final bool showPending;
  const TransactionListScreen({super.key, this.accountId, this.showPending = false});
  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  List<dynamic> _transactions = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      List<dynamic> data;
      if (widget.showPending) {
        data = await ApiService.getPendingApprovals();
      } else {
        data = await ApiService.getMyTransactions();
      }
      setState(() => _transactions = data);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.showPending ? 'Pending Approvals' : 'My Transactions'),
      ),
      body: RefreshIndicator(
        color: AppColors.gold500, backgroundColor: AppColors.surface2,
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.gold500))
            : _error != null
                ? Center(child: Text(_error!, style: GoogleFonts.sora(color: AppColors.red500)))
                : _transactions.isEmpty
                    ? EmptyStateWidget(
                        emoji: widget.showPending ? '✅' : '📋',
                        title: widget.showPending ? 'All caught up!' : 'No transactions',
                        message: widget.showPending
                            ? 'No transactions awaiting your approval.'
                            : 'Transactions you initiate will appear here.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _transactions.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _TransactionTile(
                          tx: _transactions[i],
                          onTap: () => Navigator.push(context, MaterialPageRoute(
                            builder: (_) => TransactionDetailScreen(transactionId: _transactions[i]['id'])
                          )).then((_) => _load()),
                        ),
                      ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final Map<String, dynamic> tx;
  final VoidCallback onTap;
  const _TransactionTile({required this.tx, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(children: [
          // Type icon
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: tx['type'] == 'MOMO_TRANSFER'
                  ? const Color(0xFFE0F2FE) : AppColors.purple100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: Text(tx['type'] == 'MOMO_TRANSFER' ? '📱' : '💵',
                style: const TextStyle(fontSize: 22))),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tx['accountName'] ?? '', style: GoogleFonts.sora(
                fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 2),
            Text('${tx['approvedCount']}/${tx['requiredApprovals']} approvals',
                style: GoogleFonts.sora(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 2),
            Text(formatDate(tx['createdAt']),
                style: GoogleFonts.sora(fontSize: 11, color: AppColors.textMuted)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(formatAmount(tx['amount']), style: const TextStyle(
                fontFamily: 'monospace', fontWeight: FontWeight.w700,
                fontSize: 15, color: AppColors.gold300)),
            const SizedBox(height: 6),
            StatusBadge(tx['status'] ?? 'PENDING'),
          ]),
        ]),
      ),
    );
  }
}
