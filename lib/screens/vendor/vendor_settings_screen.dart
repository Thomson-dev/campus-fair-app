import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/vendor_data_controller.dart';
import '../../core/colors.dart';
import '../../core/theme.dart';
import '../../widgets/cf_widgets.dart';
import '../auth/role_select_screen.dart';
import 'edit_profile_screen.dart';
import 'payouts_screen.dart';

class VendorSettingsScreen extends StatefulWidget {
  const VendorSettingsScreen({super.key});

  @override
  State<VendorSettingsScreen> createState() => _VendorSettingsScreenState();
}

class _VendorSettingsScreenState extends State<VendorSettingsScreen> {
  bool _orderAlerts = true;
  bool _saveAlerts  = true;
  bool _darkMode    = Get.isDarkMode;

  void _toggleDark(bool v) {
    setState(() => _darkMode = v);
    Get.changeTheme(v ? AppTheme.dark : AppTheme.light);
    Get.changeThemeMode(v ? ThemeMode.dark : ThemeMode.light);
  }

  @override
  Widget build(BuildContext context) {
    final auth   = Get.find<AuthController>();
    final vCtrl  = Get.find<VendorDataController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: Get.back,
          color: AppColors.textPrimary,
        ),
        title: Text('Settings', style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [

          // ── General Settings card ──────────────────────────────────
          _SectionCard(children: [

            // Profile row
            Obx(() {
              final name = vCtrl.profileName.value;
              final cat  = vCtrl.profileCategory.value;
              final idx  = ['Food & Drinks','Fashion','Tech & Gadgets','Health & Beauty','Arts & Crafts']
                  .indexOf(cat).clamp(0, AppColors.vendorColors.length - 1);
              final initials = name.trim().isEmpty ? '?' : name.trim().split(' ').take(2).map((w) => w[0]).join();
              return _ProfileRow(
                initials: initials,
                gradient: AppColors.vendorColors[idx],
                name: auth.name.value.isNotEmpty ? auth.name.value : name,
                businessName: name,
                onEdit: () => Get.to(() => const EditProfileScreen()),
              );
            }),
            _Divider(),

            // General settings sub-label
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 14, 0, 10),
              child: Text('General Settings', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
            ),

            // Toggles
            _ToggleRow(icon: Icons.receipt_long_outlined,  label: 'New Order Alerts', value: _orderAlerts, onChanged: (v) => setState(() => _orderAlerts = v)),
            _ToggleRow(icon: Icons.bookmark_outline_rounded, label: 'Save Alerts',    value: _saveAlerts,  onChanged: (v) => setState(() => _saveAlerts = v)),
            _ToggleRow(icon: Icons.dark_mode_outlined,     label: 'Dark Mode',         value: _darkMode,    onChanged: _toggleDark),
            const SizedBox(height: 4),
          ]),

          const SizedBox(height: 12),

          // ── Profile & Account ──────────────────────────────────────
          _SectionCard(children: [
            _MenuRow(icon: Icons.edit_outlined,            label: 'Edit Business Profile',      onTap: () => Get.to(() => const EditProfileScreen())),
            _Divider(),
            _MenuRow(icon: Icons.local_shipping_outlined,  label: 'Delivery Methods & Fees',    onTap: () => _showDeliverySheet(context)),
            _Divider(),
            _MenuRow(icon: Icons.account_balance_outlined, label: 'Bank Account & Payouts',     onTap: () => Get.to(() => const PayoutsScreen())),
            _Divider(),
            _MenuRow(icon: Icons.lock_outline_rounded,     label: 'Change Password',             onTap: () => _showChangePasswordSheet(context)),
          ]),

          const SizedBox(height: 12),

          _SectionCard(children: [
            _MenuRow(icon: Icons.help_outline_rounded,     label: 'Help & Support',              onTap: () => showComingSoon('Help & Support')),
            _Divider(),
            _MenuRow(icon: Icons.policy_outlined,          label: 'Terms & Privacy Policy',      onTap: () => showComingSoon('Terms & Privacy Policy')),
          ]),

          const SizedBox(height: 12),

          // ── Danger zone ────────────────────────────────────────────
          _SectionCard(children: [
            _MenuRow(
              icon: Icons.logout_rounded,
              label: 'Log out',
              color: AppColors.red,
              onTap: () => _confirmSignOut(context),
            ),
            _Divider(),
            _MenuRow(
              icon: Icons.delete_forever_outlined,
              label: 'Delete Account',
              color: AppColors.red,
              onTap: () => _confirmDelete(context),
            ),
          ]),

          const SizedBox(height: 28),
          Center(child: Text('Campus Fair v1.0.0 · Vendor Portal', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted))),
        ],
      ),
    );
  }

  // ── Sheets & dialogs ────────────────────────────────────────────────────────

  void _showDeliverySheet(BuildContext context) {
    final vCtrl = Get.find<VendorDataController>();
    const methodDefs = [
      {'label': 'Campus Delivery',   'fee': '₦500',   'icon': Icons.directions_bike_rounded},
      {'label': 'Trade Fair Pickup', 'fee': 'Free',   'icon': Icons.store_rounded},
      {'label': 'Courier',           'fee': '₦1,500', 'icon': Icons.local_shipping_rounded},
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        final selected = vCtrl.deliveryMethods.toSet();
        return StatefulBuilder(
          builder: (ctx, setSheetState) => Container(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                Text('Delivery Methods', style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text('Toggle the methods you offer.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 20),
                ...methodDefs.map((m) {
                  final label = m['label'] as String;
                  final on    = selected.contains(label);
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(10)),
                    child: Row(children: [
                      Icon(m['icon'] as IconData, size: 18, color: on ? AppColors.teal : AppColors.textMuted),
                      const SizedBox(width: 12),
                      Expanded(child: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: on ? AppColors.textPrimary : AppColors.textMuted))),
                      Text(m['fee'] as String, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(width: 10),
                      Switch(
                        value: on,
                        onChanged: (v) => setSheetState(() { if (v) selected.add(label); else selected.remove(label); }),
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppColors.orange,
                        inactiveThumbColor: Colors.white,
                        inactiveTrackColor: AppColors.surfaceHigh,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
                      ),
                    ]),
                  );
                }),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(ctx);
                      try {
                        await vCtrl.updateDelivery(selected.toList());
                        Get.snackbar('Saved', 'Delivery methods updated.',
                          backgroundColor: AppColors.surface, snackPosition: SnackPosition.TOP,
                          margin: const EdgeInsets.all(16), borderRadius: 12,
                          titleText: Text('Saved', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          messageText: Text('Delivery methods updated.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                          icon: const Icon(Icons.check_circle_rounded, color: AppColors.teal, size: 20),
                        );
                      } catch (_) {
                        Get.snackbar('Error', 'Could not save delivery methods.',
                          backgroundColor: AppColors.surface, snackPosition: SnackPosition.TOP,
                          margin: const EdgeInsets.all(16), borderRadius: 12,
                          colorText: AppColors.red,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0),
                    child: Text('Save Changes', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showChangePasswordSheet(BuildContext context) {
    final auth = Get.find<AuthController>();
    bool _sending = false;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 32),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Text('Change Password', style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.teal.withValues(alpha: 0.07), borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.teal.withValues(alpha: 0.2))),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.info_outline_rounded, size: 15, color: AppColors.teal),
                  const SizedBox(width: 10),
                  Expanded(child: Text(
                    'A password reset link will be sent to ${auth.email.value.isNotEmpty ? auth.email.value : 'your email'}.',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.teal, height: 1.5),
                  )),
                ]),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _sending ? null : () async {
                    setSheetState(() => _sending = true);
                    try {
                      await auth.sendPasswordReset(auth.email.value);
                      Navigator.pop(ctx);
                      Get.snackbar('', '',
                        titleText: Text('Reset link sent', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                        messageText: Text('Check your email for the reset link.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                        icon: const Icon(Icons.mark_email_read_rounded, color: AppColors.teal, size: 20),
                        backgroundColor: AppColors.surface,
                        snackPosition: SnackPosition.TOP,
                        margin: const EdgeInsets.all(16),
                        borderRadius: 12,
                      );
                    } catch (_) {
                      setSheetState(() => _sending = false);
                      Get.snackbar('Error', 'Could not send reset link. Try again.',
                        backgroundColor: AppColors.surface, snackPosition: SnackPosition.TOP,
                        margin: const EdgeInsets.all(16), borderRadius: 12, colorText: AppColors.red,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _sending
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : Text('Send Reset Link', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Log out?', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        content: Text('You\'ll need to log back in to manage your store.', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: Get.back, child: Text('Cancel', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted))),
          TextButton(
            onPressed: () {
              Get.find<AuthController>().logout();
              Get.offAll(() => const RoleSelectScreen());
            },
            child: Text('Log Out', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.red, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete account?', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.red)),
        content: Text('This will permanently delete your vendor profile, products, and all data. This cannot be undone.', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
        actions: [
          TextButton(onPressed: Get.back, child: Text('Cancel', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted))),
          TextButton(onPressed: Get.back, child: Text('Delete', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.red, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

// ─── Section card ─────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final List<Widget> children;
  const _SectionCard({required this.children});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
  );
}

// ─── Profile row ──────────────────────────────────────────────────────────────

class _ProfileRow extends StatelessWidget {
  final String initials;
  final Color gradient;
  final String name;
  final String businessName;
  final VoidCallback onEdit;
  const _ProfileRow({required this.initials, required this.gradient, required this.name, required this.businessName, required this.onEdit});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      children: [
        Container(
          width: 52, height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: gradient,
          ),
          alignment: Alignment.center,
          child: Text(initials, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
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

