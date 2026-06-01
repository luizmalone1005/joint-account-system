import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_provider.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common_widgets.dart';
import '../transactions/transaction_list_screen.dart';
import '../transactions/create_transaction_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<dynamic> _accounts = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.getAccounts();
      setState(() => _accounts = data);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: RefreshIndicator(
        color: AppColors.gold500,
        backgroundColor: AppColors.surface2,
        onRefresh: _load,
        child: CustomScrollView(slivers: [
          // App bar with greeting
          SliverAppBar(
            expandedHeight: 140,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.navy900,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [AppColors.navy900, AppColors.navy800],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Good day,', style: GoogleFonts.sora(
                      fontSize: 14, color: AppColors.textMuted)),
                  Text(auth.fullName, style: GoogleFonts.sora(
                      fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                ]),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.person_outline),
                onPressed: () {},
              ),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(delegate: SliverChildListDelegate([

              // Pending approvals banner
              _PendingBanner(),
              const SizedBox(height: 20),

              Text('Your Accounts', style: GoogleFonts.sora(
                  fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),

              if (_loading)
                const Center(child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(color: AppColors.gold500),
                ))
              else if (_error != null)
                _ErrorCard(_error!, onRetry: _load)
              else if (_accounts.isEmpty)
                const EmptyStateWidget(
                  emoji: '🏦',
                  title: 'No accounts yet',
                  message: 'A banker will add you to a joint account.',
                )
              else
                ..._accounts.map((acc) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _AccountCard(account: acc),
                )),

              const SizedBox(height: 80),
            ])),
          ),
        ]),
      ),

      // FAB — create transaction
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.gold500,
        foregroundColor: AppColors.navy950,
        icon: const Icon(Icons.add),
        label: Text('New Transaction', style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const CreateTransactionScreen())),
      ),
    );
  }
}

// ── Pending Banner ─────────────────────────────────────────────
class _PendingBanner extends StatefulWidget {
  @override
  State<_PendingBanner> createState() => _PendingBannerState();
}

class _PendingBannerState extends State<_PendingBanner> {
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ApiService.getPendingApprovals();
      if (mounted) setState(() => _count = data.length);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_count == 0) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const TransactionListScreen(showPending: true))),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFD97706), Color(0xFFD4A843)]),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          const Icon(Icons.access_time, color: AppColors.navy950, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('$_count transaction${_count > 1 ? "s" : ""} awaiting your approval',
                style: GoogleFonts.sora(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.navy950)),
            Text('Tap to review', style: GoogleFonts.sora(fontSize: 12, color: AppColors.navy700)),
          ])),
          const Icon(Icons.chevron_right, color: AppColors.navy950),
        ]),
      ),
    );
  }
}

// ── Account Card ───────────────────────────────────────────────
class _AccountCard extends StatelessWidget {
  final Map<String, dynamic> account;
  const _AccountCard({required this.account});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => TransactionListScreen(accountId: account['id']))),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [AppColors.navy700, AppColors.navy600],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 16, offset: Offset(0, 4))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(account['accountName'] ?? '', style: GoogleFonts.sora(
                  fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 2),
              Text(account['organizationName'] ?? '', style: GoogleFonts.sora(
                  fontSize: 12, color: AppColors.textMuted)),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.gold500.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${account['requiredApprovals']}/${account['totalSignatories']} sigs',
                style: GoogleFonts.sora(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.gold400),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          Text(formatAmount(account['balance']), style: const TextStyle(
              fontFamily: 'monospace', fontSize: 28, fontWeight: FontWeight.w800,
              color: AppColors.gold300)),
          const SizedBox(height: 4),
          Text(account['accountNumber'] ?? '', style: const TextStyle(
              fontFamily: 'monospace', fontSize: 13, color: AppColors.textMuted, letterSpacing: 0.1)),
        ]),
      ),
    );
  }
}

// ── Error Card ─────────────────────────────────────────────────
class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorCard(this.message, {required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return SectionCard(child: Column(children: [
      Text(message, style: GoogleFonts.sora(color: AppColors.red500, fontSize: 13)),
      const SizedBox(height: 12),
      TextButton(onPressed: onRetry, child: const Text('Retry', style: TextStyle(color: AppColors.gold400))),
    ]));
  }
}
