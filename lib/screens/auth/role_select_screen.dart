import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/colors.dart';
import '../../widgets/cf_widgets.dart';
import 'login_screen.dart';
import 'organizer_coming_soon_screen.dart';

class RoleSelectScreen extends StatefulWidget {
  const RoleSelectScreen({super.key});

  @override
  State<RoleSelectScreen> createState() => _RoleSelectScreenState();
}

class _RoleSelectScreenState extends State<RoleSelectScreen> {
  String? _selected;

  static const _roles = [
    _Role(
      key: 'student',
      label: "I'm a Student",
      description: "Discover vendors at campus trade fairs, save favourites, and place orders anytime.",
      icon: Icons.school_rounded,
      color: AppColors.teal,
    ),
    _Role(
      key: 'vendor',
      label: "I'm a Vendor",
      description: "List your products, get a vendor code, and receive orders with automatic payouts.",
      icon: Icons.storefront_rounded,
      color: AppColors.orange,
    ),
    _Role(
      key: 'organizer',
      label: "I'm an Organizer",
      description: "Create campus trade fair events and manage your vendor roster.",
      icon: Icons.event_rounded,
      color: AppColors.purple,
    ),
  ];

  void _continue() {
    if (_selected == null) return;
    if (_selected == 'organizer') {
      Get.to(() => const OrganizerComingSoonScreen());
      return;
    }
    Get.to(() => LoginScreen(role: _selected!));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 48),

  

                    Text(
                      'Select Your Role',
                      style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w600, color: AppColors.textPrimary, letterSpacing: -0.4),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Choose how you'd like to use Campus Fair.",
                      style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 36),

                    ..._roles.map((role) => _RoleCard(
                      role: role,
                      selected: _selected == role.key,
                      onTap: () => setState(() => _selected = role.key),
                    )),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Bottom action bar
            Container(
              padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + MediaQuery.of(context).padding.bottom),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: CFButton(
                      label: 'Continue',
                      onTap: _selected != null ? _continue : null,
                      icon: Icons.arrow_forward_rounded,
                    ),
                  ),
                  const SizedBox(height: 16),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted),
                      children: [
                        const TextSpan(text: 'You can switch roles anytime in '),
                        TextSpan(
                          text: 'settings',
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w500),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Role Card ────────────────────────────────────────────────────────────────

class _RoleCard extends StatelessWidget {
  final _Role role;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard({required this.role, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? role.color.withValues(alpha: 0.06) : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? role.color : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Icon
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: role.color.withValues(alpha: selected ? 0.15 : 0.08),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(role.icon, color: role.color, size: 22),
            ),
            const SizedBox(width: 14),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    role.label,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: selected ? role.color : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    role.description,
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary, height: 1.55),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Selection ring + checkmark
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? role.color : Colors.transparent,
                border: Border.all(
                  color: selected ? role.color : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Data ─────────────────────────────────────────────────────────────────────

class _Role {
  final String key;
  final String label;
  final String description;
  final IconData icon;
  final Color color;

  const _Role({
    required this.key,
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
  });
}
