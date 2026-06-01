import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class CreateTransactionScreen extends StatefulWidget {
  const CreateTransactionScreen({super.key});
  @override
  State<CreateTransactionScreen> createState() => _CreateTransactionScreenState();
}

class _CreateTransactionScreenState extends State<CreateTransactionScreen> {
  List<dynamic> _accounts = [];
  String? _selectedAccountId;
  String _type = 'MOMO_TRANSFER';
  final _amountCtrl     = TextEditingController();
  final _descCtrl       = TextEditingController();
  final _momoCtrl       = TextEditingController();
  final _recipientCtrl  = TextEditingController();
  String _network       = 'MTN';
  bool _loading = false;
  bool _loadingAccounts = true;
  String? _error;

  @override
  void initState() { super.initState(); _loadAccounts(); }

  Future<void> _loadAccounts() async {
    try {
      final data = await ApiService.getAccounts();
      setState(() {
        _accounts = data;
        if (data.isNotEmpty) _selectedAccountId = data[0]['id'];
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loadingAccounts = false);
    }
  }

  Future<void> _submit() async {
    if (_selectedAccountId == null) { setState(() => _error = 'Select an account.'); return; }
    if (_amountCtrl.text.isEmpty) { setState(() => _error = 'Enter an amount.'); return; }
    if (_type == 'MOMO_TRANSFER' && _momoCtrl.text.isEmpty) {
      setState(() => _error = 'Enter MoMo number.'); return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final body = {
        'accountId': _selectedAccountId,
        'type': _type,
        'amount': double.parse(_amountCtrl.text),
        'description': _descCtrl.text,
        if (_type == 'MOMO_TRANSFER') ...{
          'momoNumber': _momoCtrl.text.trim(),
          'momoRecipientName': _recipientCtrl.text.trim(),
          'momoNetwork': _network,
        },
      };
      await ApiService.createTransaction(body);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Transaction created! Awaiting approvals.',
              style: GoogleFonts.sora()),
          backgroundColor: AppColors.green500,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Transaction')),
      body: _loadingAccounts
          ? const Center(child: CircularProgressIndicator(color: AppColors.gold500))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.red500.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.red500.withOpacity(0.4)),
                    ),
                    child: Text(_error!, style: GoogleFonts.sora(color: AppColors.red500, fontSize: 13)),
                  ),
                  const SizedBox(height: 16),
                ],

                // Account selector
                _Label('Account'),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface3, borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedAccountId,
                      isExpanded: true,
                      dropdownColor: AppColors.surface3,
                      style: GoogleFonts.sora(color: AppColors.textPrimary, fontSize: 14),
                      items: _accounts.map<DropdownMenuItem<String>>((a) =>
                          DropdownMenuItem(value: a['id'].toString(),
                              child: Text('${a['accountName']} (${a['accountNumber']})'))).toList(),
                      onChanged: (v) => setState(() => _selectedAccountId = v),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Type selector
                _Label('Transaction Type'),
                Row(children: [
                  _TypeChip(label: '📱 MoMo Transfer', value: 'MOMO_TRANSFER',
                      selected: _type == 'MOMO_TRANSFER',
                      onTap: () => setState(() => _type = 'MOMO_TRANSFER')),
                  const SizedBox(width: 10),
                  _TypeChip(label: '💵 Cash Withdrawal', value: 'CASH_WITHDRAWAL',
                      selected: _type == 'CASH_WITHDRAWAL',
                      onTap: () => setState(() => _type = 'CASH_WITHDRAWAL')),
                ]),
                const SizedBox(height: 16),

                // Amount
                _Label('Amount (GHS)'),
                TextField(
                  controller: _amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 22, fontWeight: FontWeight.w700),
                  decoration: const InputDecoration(
                    prefixText: 'GHS  ',
                    prefixStyle: TextStyle(fontFamily: 'monospace', fontSize: 22,
                        fontWeight: FontWeight.w700, color: AppColors.gold400),
                    hintText: '0.00',
                  ),
                ),
                const SizedBox(height: 16),

                // MoMo fields
                if (_type == 'MOMO_TRANSFER') ...[
                  _Label('Mobile Money Number'),
                  TextField(
                    controller: _momoCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(hintText: '024XXXXXXX'),
                  ),
                  const SizedBox(height: 14),
                  _Label('Recipient Name (optional)'),
                  TextField(controller: _recipientCtrl,
                      decoration: const InputDecoration(hintText: 'e.g. Kwame Asante')),
                  const SizedBox(height: 14),
                  _Label('Network'),
                  Row(children: ['MTN', 'Vodafone', 'AirtelTigo'].map((n) =>
                      Padding(padding: const EdgeInsets.only(right: 8),
                          child: _TypeChip(label: n, value: n, selected: _network == n,
                              onTap: () => setState(() => _network = n)))).toList()),
                  const SizedBox(height: 14),
                ],

                // Description
                _Label('Description (optional)'),
                TextField(controller: _descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(hintText: 'e.g. Payment for supplies...')),
                const SizedBox(height: 28),

                // Info box
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.blue500.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.blue500.withOpacity(0.2)),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.info_outline, color: AppColors.blue500, size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text(
                      'After creation, the required signatories will be notified to approve. '
                      'The transaction will only execute once the minimum approvals are received.',
                      style: GoogleFonts.sora(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
                    )),
                  ]),
                ),
                const SizedBox(height: 24),

                GoldButton(label: 'Create Transaction', onPressed: _submit,
                    loading: _loading, icon: Icons.send_outlined),
                const SizedBox(height: 40),
              ]),
            ),
    );
  }

  Widget _Label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: GoogleFonts.sora(
        fontSize: 12, fontWeight: FontWeight.w600,
        color: AppColors.textMuted, letterSpacing: 0.06)),
  );

  @override
  void dispose() {
    _amountCtrl.dispose(); _descCtrl.dispose();
    _momoCtrl.dispose(); _recipientCtrl.dispose();
    super.dispose();
  }
}

class _TypeChip extends StatelessWidget {
  final String label, value;
  final bool selected;
  final VoidCallback onTap;
  const _TypeChip({required this.label, required this.value, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.gold500 : AppColors.surface3,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? AppColors.gold500 : AppColors.border),
        ),
        child: Text(label, style: GoogleFonts.sora(
            fontSize: 13, fontWeight: FontWeight.w600,
            color: selected ? AppColors.navy950 : AppColors.textSecondary)),
      ),
    );
  }
}
