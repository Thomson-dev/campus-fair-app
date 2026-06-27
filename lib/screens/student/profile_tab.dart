import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../core/colors.dart';
import '../../core/theme.dart';
import '../../widgets/cf_widgets.dart';
import '../auth/role_select_screen.dart';
import 'student_shell.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  bool _notifications = true;
  bool _darkMode = Get.isDarkMode;

  void _toggleDark(bool v) {
    setState(() => _darkMode = v);
    Get.changeTheme(v ? AppTheme.dark : AppTheme.light);
    Get.changeThemeMode(v ? ThemeMode.dark : ThemeMode.light);
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: Text('Settings', style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [

          // ── General Settings card ──────────────────────────────────
          _SectionCard(children: [

            // Profile row
            Obx(() => _ProfileRow(
              initial: auth.name.value.isNotEmpty ? auth.name.value[0].toUpperCase() : 'A',
              name: auth.name.value.isNotEmpty ? auth.name.value : 'Student',
              subtitle: auth.email.value.isNotEmpty ? auth.email.value : '—',
              onEdit: () {},
            )),
            _Divider(),

            // Stats
            Obx(() {
              final _ = auth.name.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  children: [
                    _StatCell('3', 'Saved'),
                    _StatDivider(),
                    _StatCell('4', 'Orders'),
                    _StatDivider(),
                    _StatCell('2', 'Reviews'),
                  ],
                ),
              );
            }),
            _Divider(),

            // Account settings sub-label
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 14, 0, 10),
              child: Text('Account Settings', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
            ),

            // Notifications toggle
            _ToggleRow(
              icon: Icons.notifications_outlined,
              label: 'Push Notifications',
              value: _notifications,
              onChanged: (v) => setState(() => _notifications = v),
            ),

            // Dark mode toggle
            _ToggleRow(
              icon: Icons.dark_mode_outlined,
              label: 'Dark Mode',
              value: _darkMode,
              onChanged: _toggleDark,
            ),
            const SizedBox(height: 4),
          ]),

          const SizedBox(height: 12),

          // ── Individual menu rows ───────────────────────────────────
          _SectionCard(children: [
            _MenuRow(icon: Icons.person_outline_rounded,    label: 'Edit Profile',         onTap: () => showComingSoon('Edit Profile')),
            _Divider(),
            _MenuRow(icon: Icons.lock_outline_rounded,      label: 'Change Password',       onTap: () => showComingSoon('Change Password')),
            _Divider(),
            _MenuRow(icon: Icons.location_on_outlined,      label: 'Address Settings',      onTap: () => showComingSoon('Address Settings')),
          ]),

          const SizedBox(height: 12),

          _SectionCard(children: [
            _MenuRow(icon: Icons.redeem_rounded,            label: 'Redeem a Code',         onTap: () => showCodeEntrySheet(context)),
            _Divider(),
            _MenuRow(icon: Icons.help_outline_rounded,      label: 'Help & Support',        onTap: () => showComingSoon('Help & Support')),
            _Divider(),
            _MenuRow(icon: Icons.info_outline_rounded,      label: 'About Campus Fair',     onTap: () => showComingSoon('About Campus Fair')),
            _Divider(),
            _MenuRow(icon: Icons.star_outline_rounded,      label: 'Rate the App',          onTap: () => showComingSoon('Rate the App')),
          ]),

          const SizedBox(height: 12),

          // ── Log out ────────────────────────────────────────────────
          _SectionCard(children: [
            _MenuRow(
              icon: Icons.logout_rounded,
              label: 'Log out',
              color: AppColors.red,
              onTap: () {
                Get.find<CartController>().clear();
                Get.find<AuthController>().logout();
                Get.offAll(() => const RoleSelectScreen());
              },
            ),
          ]),

          const SizedBox(height: 28),
          Center(child: Text('Campus Fair v1.0.0', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted))),
        ],
      ),
    );
  }
}

// ─── Section card wrapper ──────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final List<Widget> children;
  const _SectionCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );
}

// ─── Profile row ──────────────────────────────────────────────────────────────

class _ProfileRow extends StatelessWidget {
  final String initial;
  final String name;
  final String subtitle;
  final VoidCallback onEdit;
  const _ProfileRow({required this.initial, required this.name, required this.subtitle, required this.onEdit});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      children: [
        Container(
          width: 52, height: 52,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.teal,
          ),
          alignment: Alignment.center,
          child: Text(initial, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 2),
              Text('Edit Your Profile', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
        ),
        GestureDetector(
          onTap: onEdit,
          child: Container(
            width: 34, height: 34,
            decoration: BoxDecoration(color: AppColors.surfaceAlt, shape: BoxShape.circle),
            child: Icon(Icons.edit_outlined, size: 16, color: AppColors.textSecondary),
          ),
        ),
      ],
    ),
  );
}

// ─── Stats row ────────────────────────────────────────────────────────────────

class _StatCell extends StatelessWidget {
  final String value;
  final String label;
  const _StatCell(this.value, this.label);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 2),
        Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
      ],
    ),
  );
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(width: 1, height: 28, color: AppColors.border);
}

// ─── Toggle row ───────────────────────────────────────────────────────────────

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleRow({required this.icon, required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Icon(icon, size: 19, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary))),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.white,
          activeTrackColor: AppColors.orange,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: AppColors.surfaceHigh,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
        ),
      ],
    ),
  );
}

// ─── Menu row ─────────────────────────────────────────────────────────────────

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _MenuRow({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textPrimary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 19, color: color ?? AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: c))),
            Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

// ─── Thin divider ─────────────────────────────────────────────────────────────

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Divider(height: 1, color: AppColors.border);
}
