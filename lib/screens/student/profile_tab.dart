import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../core/colors.dart';
import '../auth/role_select_screen.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 28),
          Obx(() => Row(
            children: [
              Container(
                width: 64, height: 64,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.teal, AppColors.purple]),
                ),
                alignment: Alignment.center,
                child: Text(auth.name.value.isNotEmpty ? auth.name.value[0] : 'A', style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w500, color: Colors.white)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(auth.name.value, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(auth.email.value.isNotEmpty ? auth.email.value : '230805075@live.unilag.edu.ng', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.teal.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(4), border: Border.all(color: AppColors.teal.withValues(alpha: 0.3))),
                      child: Text('Student', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.teal)),
                    ),
                  ],
                ),
              ),
              IconButton(icon: Icon(Icons.edit_outlined, size: 18, color: AppColors.textMuted), onPressed: () {}),
            ],
          )),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
            child: Row(
              children: [
                _StatItem('3', 'Saved'),
                _VDivider(),
                _StatItem('4', 'Orders'),
                _VDivider(),
                _StatItem('2', 'Reviews'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionLabel('Account'),
          _SettingsItem(icon: Icons.person_outline_rounded, label: 'Edit Profile', onTap: () {}),
          _SettingsItem(icon: Icons.notifications_outlined, label: 'Notifications', onTap: () {}, trailing: _NotifSwitch()),
          _SettingsItem(icon: Icons.lock_outline_rounded, label: 'Change Password', onTap: () {}),
          const SizedBox(height: 16),
          _SectionLabel('App'),

          _SettingsItem(icon: Icons.help_outline_rounded, label: 'Help & Support', onTap: () {}),
          _SettingsItem(icon: Icons.info_outline_rounded, label: 'About Campus Fair', onTap: () {}),
          _SettingsItem(icon: Icons.star_outline_rounded, label: 'Rate the App', onTap: () {}),
          const SizedBox(height: 16),
          _SectionLabel('Session'),
          _SettingsItem(
            icon: Icons.logout_rounded,
            label: 'Sign Out',
            color: AppColors.red,
            onTap: () {
              Get.find<CartController>().clear();
              auth.logout();
              Get.offAll(() => const RoleSelectScreen());
            },
          ),
          const SizedBox(height: 32),
          Center(child: Text('Campus Fair v1.0.0', style: Theme.of(context).textTheme.labelSmall)),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Column(children: [
      Text(value, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      const SizedBox(height: 2),
      Text(label, style: Theme.of(context).textTheme.labelSmall),
    ]));
  }
}

class _VDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(width: 1, height: 32, color: AppColors.border);
}

class _NotifSwitch extends StatefulWidget {
  @override
  State<_NotifSwitch> createState() => _NotifSwitchState();
}

class _NotifSwitchState extends State<_NotifSwitch> {
  bool _on = true;
  @override
  Widget build(BuildContext context) => Switch(
    value: _on,
    onChanged: (v) => setState(() => _on = v),
    activeThumbColor: AppColors.orange,
    activeTrackColor: AppColors.orange.withValues(alpha: 0.3),
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
  );
}

class _SettingsItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final Widget? trailing;
  const _SettingsItem({required this.icon, required this.label, required this.onTap, this.color, this.trailing});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textPrimary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
        child: Row(
          children: [
            Icon(icon, size: 18, color: c),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: c))),
            trailing ?? Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
