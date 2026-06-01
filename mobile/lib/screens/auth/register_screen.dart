import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  Future<void> _register() async {
    if (_nameCtrl.text.isEmpty || _emailCtrl.text.isEmpty ||
        _passCtrl.text.isEmpty || _phoneCtrl.text.isEmpty) {
      setState(() => _error = 'All fields are required.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await context.read<AuthProvider>().register(
        _nameCtrl.text.trim(), _emailCtrl.text.trim(),
        _passCtrl.text, _phoneCtrl.text.trim(),
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Join as Signatory', style: GoogleFonts.sora(
                fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Your account will be added to joint accounts by a banker.',
                style: GoogleFonts.sora(fontSize: 13, color: AppColors.textMuted)),
            const SizedBox(height: 28),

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

            TextField(controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline, color: AppColors.textMuted, size: 20))),
            const SizedBox(height: 14),

            TextField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email_outlined, color: AppColors.textMuted, size: 20))),
            const SizedBox(height: 14),

            TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number (MoMo)',
                    prefixIcon: Icon(Icons.phone_outlined, color: AppColors.textMuted, size: 20),
                    hintText: '024XXXXXXX')),
            const SizedBox(height: 14),

            TextField(controller: _passCtrl, obscureText: _obscure,
                decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textMuted, size: 20),
                    suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            color: AppColors.textMuted, size: 20),
                        onPressed: () => setState(() => _obscure = !_obscure)))),
            const SizedBox(height: 28),

            GoldButton(label: 'Create Account', onPressed: _register, loading: _loading, icon: Icons.person_add),
            const SizedBox(height: 16),

            Center(child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Text('Already have an account? Sign In',
                  style: GoogleFonts.sora(color: AppColors.gold400, fontSize: 14, fontWeight: FontWeight.w600)),
            )),
          ]),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _phoneCtrl.dispose();
    super.dispose();
  }
}
