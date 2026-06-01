import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_provider.dart';
import '../../utils/theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
          const SizedBox(height: 20),
          CircleAvatar(
            radius: 42, backgroundColor: AppColors.gold500,
            child: Text(auth.fullName.isNotEmpty ? auth.fullName[0] : 'U',
                style: GoogleFonts.sora(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.navy950)),
          ),
          const SizedBox(height: 16),
          Text(auth.fullName, style: GoogleFonts.sora(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(auth.email, style: GoogleFonts.sora(fontSize: 14, color: AppColors.textMuted)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.gold500.withOpacity(0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text('SIGNATORY', style: GoogleFonts.sora(
                fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.gold400, letterSpacing: 0.08)),
          ),
          const SizedBox(height: 40),
          _MenuItem(icon: Icons.notifications_outlined, label: 'Notification Settings', onTap: () {}),
          _MenuItem(icon: Icons.security_outlined, label: 'Security', onTap: () {}),
          _MenuItem(icon: Icons.help_outline, label: 'Help & Support', onTap: () {}),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity, height: 50,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.red500,
                side: const BorderSide(color: AppColors.red500),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.logout),
              label: Text('Sign Out', style: GoogleFonts.sora(fontWeight: FontWeight.w700)),
              onPressed: () => auth.logout(),
            ),
          ),
        ]),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textMuted),
      title: Text(label, style: GoogleFonts.sora(fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 18),
      onTap: onTap,
    );
  }
}
