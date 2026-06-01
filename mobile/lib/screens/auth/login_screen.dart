import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/common_widgets.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl    = TextEditingController(text: 'kwame@jointbank.com');
  final _passwordCtrl = TextEditingController(text: 'password123');
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    setState(() { _loading = true; _error = null; });
    try {
      await context.read<AuthProvider>().login(_emailCtrl.text.trim(), _passwordCtrl.text);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 32),

            // Logo
            Center(child: Column(children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  color: AppColors.gold500,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: AppColors.gold500.withOpacity(0.3), blurRadius: 24, spreadRadius: 2)],
                ),
                child: Center(child: Text('J', style: GoogleFonts.sora(
                    fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.navy950))),
              ),
              const SizedBox(height: 16),
              Text('JointBank', style: GoogleFonts.sora(
                  fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text('Signatory Mobile App', style: GoogleFonts.sora(
                  fontSize: 13, color: AppColors.textMuted)),
            ])),

            const SizedBox(height: 48),

            Text('Welcome back', style: GoogleFonts.sora(
                fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Sign in to manage your joint account approvals.', style: GoogleFonts.sora(
                fontSize: 14, color: AppColors.textMuted)),

            const SizedBox(height: 32),

            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.red500.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.red500.withOpacity(0.4)),
                ),
                child: Text(_error!, style: GoogleFonts.sora(color: AppColors.red500, fontSize: 13)),
              ),
              const SizedBox(height: 16),
            ],

            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                prefixIcon: Icon(Icons.email_outlined, color: AppColors.textMuted, size: 20),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textMuted, size: 20),
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      color: AppColors.textMuted, size: 20),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),

            const SizedBox(height: 28),

            GoldButton(label: 'Sign In', onPressed: _login, loading: _loading, icon: Icons.login),

            const SizedBox(height: 20),

            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text("Don't have an account? ", style: GoogleFonts.sora(color: AppColors.textMuted, fontSize: 14)),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                child: Text('Register', style: GoogleFonts.sora(
                    color: AppColors.gold400, fontWeight: FontWeight.w700, fontSize: 14)),
              ),
            ]),

            const SizedBox(height: 32),

            // Demo hint
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.gold500.withOpacity(0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold500.withOpacity(0.2)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('DEMO CREDENTIALS', style: GoogleFonts.sora(
                    fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.gold400, letterSpacing: 0.08)),
                const SizedBox(height: 8),
                Text('kwame@jointbank.com / password123', style: const TextStyle(
                    fontFamily: 'monospace', fontSize: 12, color: AppColors.textSecondary)),
                Text('abena@jointbank.com / password123', style: const TextStyle(
                    fontFamily: 'monospace', fontSize: 12, color: AppColors.textSecondary)),
                Text('kofi@jointbank.com  / password123', style: const TextStyle(
                    fontFamily: 'monospace', fontSize: 12, color: AppColors.textSecondary)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }
}
