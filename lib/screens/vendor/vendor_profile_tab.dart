import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/vendor_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';
import 'announcements_screen.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'payouts_screen.dart';
import 'vendor_code_screen.dart';
import 'vendor_settings_screen.dart';
import '../auth/role_select_screen.dart';

class VendorProfileTab extends StatelessWidget {
  const VendorProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final vCtrl = Get.find<VendorDataController>();
    final auth  = Get.find<AuthController>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 28),

          // ── Avatar + name + edit ─────────────────────────────────────
          Row(
            children: [
              Obx(() {
                final name = vCtrl.profileName.value;
                final cat  = vCtrl.profileCategory.value;
                final idx  = AppColors.vendorColors.isNotEmpty
                    ? ['Food & Drinks','Fashion','Tech & Gadgets','Health & Beauty','Arts & Crafts'].indexOf(cat).clamp(0, AppColors.vendorColors.length - 1)
                    : 0;
                final grad = AppColors.vendorColors[idx];
                final initials = name.trim().isEmpty ? '?' : name.trim().split(' ').take(2).map((w) => w[0]).join();
                return VendorAvatar(initials: initials, color: grad, size: 64, fontSize: 22, imageUrl: vCtrl.profilePhotoUrl.value);
              }),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() => Text(
                      vCtrl.profileName.value.isNotEmpty ? vCtrl.profileName.value : auth.name.value,
                      style: Theme.of(context).textTheme.titleLarge,
                    )),
                    const SizedBox(height: 2),
                    Obx(() => Text(vCtrl.profileCategory.value, style: Theme.of(context).textTheme.bodySmall)),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.edit_outlined, size: 18, color: AppColors.textMuted),
                onPressed: () => Get.to(() => const EditProfileScreen()),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ── Stats ────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
            child: Obx(() => Row(
              children: [
                _VStat('${vCtrl.orders.length}', 'Orders', AppColors.teal),
                _VDivider(),
                _VStat('${vCtrl.products.where((p) => p.available).length}', 'Active', AppColors.orange),
                _VDivider(),
                _VStat('${vCtrl.announcements.length}', 'Posts', AppColors.purple),
              ],
            )),
          ),
          const SizedBox(height: 20),

          // ── Store management ─────────────────────────────────────────
          _SLabel('Store'),
          _SItem(icon: Icons.qr_code_2_rounded, label: 'Vendor Code', color: AppColors.orange, onTap: () => Get.to(() => const VendorCodeScreen())),
          Obx(() => _SItem(icon: Icons.campaign_outlined, label: 'Announcements', sublabel: '${vCtrl.announcements.length} posted this month', onTap: () => Get.to(() => const AnnouncementsScreen()))),
          const SizedBox(height: 16),

          // ── Earnings ─────────────────────────────────────────────────
          _SLabel('Earnings'),
          _SItem(icon: Icons.account_balance_rounded, label: 'Payouts & Earnings', sublabel: 'Access Bank · ****4521', color: AppColors.teal, onTap: () => Get.to(() => const PayoutsScreen())),
          const SizedBox(height: 16),

          // ── Account ──────────────────────────────────────────────────
          _SLabel('Account'),
          _SItem(icon: Icons.notifications_outlined, label: 'Notifications', onTap: () => Get.to(() => const NotificationsScreen()),
            trailing: _UnreadBadge(mockVendorNotifs.where((n) => !n.read).length)),
          _SItem(icon: Icons.settings_outlined, label: 'Settings', onTap: () => Get.to(() => const VendorSettingsScreen())),
          const SizedBox(height: 8),
          _SItem(
            icon: Icons.logout_rounded,
            label: 'Sign Out',
            color: AppColors.red,
            onTap: () {
              auth.logout();
              Get.offAll(() => const RoleSelectScreen());
            },
          ),
          const SizedBox(height: 32),
          Center(child: Text('Campus Fair v1.0.0 · Vendor Portal', style: Theme.of(context).textTheme.labelSmall)),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _VStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _VStat(this.value, this.label, this.color);
  @override
  Widget build(BuildContext context) => Expanded(child: Column(children: [
    Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w600, color: color)),
    const SizedBox(height: 2),
    Text(label, style: Theme.of(context).textTheme.labelSmall),
  ]));
}

class _VDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(width: 1, height: 32, color: AppColors.border);
}

class _SLabel extends StatelessWidget {
  final String label;
  const _SLabel(this.label);
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelSmall));
}

class _SItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? sublabel;
  final Color? color;
  final VoidCallback onTap;
  final Widget? trailing;
  const _SItem({required this.icon, required this.label, required this.onTap, this.color, this.sublabel, this.trailing});
  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textPrimary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          Icon(icon, size: 18, color: c),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: c)),
                if (sublabel != null) Text(sublabel!, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ),
          trailing ?? Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textMuted),
        ]),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  final int count;
  const _UnreadBadge(this.count);
  @override
  Widget build(BuildContext context) {
    if (count == 0) return Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textMuted);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(10)),
      child: Text('$count', style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
    );
  }
}
