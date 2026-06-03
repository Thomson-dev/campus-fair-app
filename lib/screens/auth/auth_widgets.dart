import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/colors.dart';
import '../../widgets/cf_widgets.dart';
import 'login_screen.dart';

// ─── Role badge ───────────────────────────────────────────────────────────────

class RoleBadge extends StatelessWidget {
  final String label;
  final Color color;
  const RoleBadge(this.label, this.color, {super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: color.withValues(alpha: 0.3)),
    ),
    child: Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
  );
}

// ─── Password eye toggle ─────────────────────────────────────────────────────

class EyeToggle extends StatelessWidget {
  final bool obscure;
  final VoidCallback onTap;
  const EyeToggle({super.key, required this.obscure, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Icon(
      obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      size: 18,
      color: AppColors.textMuted,
    ),
  );
}

// ─── Terms & conditions checkbox ─────────────────────────────────────────────

class TermsRow extends StatelessWidget {
  final bool accepted;
  final ValueChanged<bool?> onChanged;
  const TermsRow({super.key, required this.accepted, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 24, height: 24,
          child: Checkbox(
            value: accepted,
            onChanged: onChanged,
            activeColor: AppColors.teal,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            side: BorderSide(color: AppColors.border, width: 1.5),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary, height: 1.55),
              children: [
                const TextSpan(text: 'I agree to the '),
                TextSpan(text: 'Terms of Use', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.orange, fontWeight: FontWeight.w500, decoration: TextDecoration.underline)),
                const TextSpan(text: ' and '),
                TextSpan(text: 'Privacy Policy', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.orange, fontWeight: FontWeight.w500, decoration: TextDecoration.underline)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Bottom action bar (CTA + login link) ────────────────────────────────────

class RegisterBottomBar extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onTap;
  final String role;

  const RegisterBottomBar({
    super.key,
    required this.label,
    required this.loading,
    required this.onTap,
    required this.role,
  });

  Color get _color => switch (role) {
    'vendor' => AppColors.orange,
    'organizer' => AppColors.purple,
    _ => AppColors.teal,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 12 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: CFButton(label: label, onTap: loading ? null : onTap, loading: loading, color: _color),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => Get.off(() => LoginScreen(role: role)),
            child: Text.rich(
              TextSpan(
                style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMuted),
                children: [
                  const TextSpan(text: 'Already have an account? '),
                  TextSpan(text: 'Log in', style: GoogleFonts.poppins(fontSize: 13, color: _color, fontWeight: FontWeight.w600)),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
