import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/cart_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';
import '../auth/role_select_screen.dart';

class VendorProfileTab extends StatelessWidget {
  const VendorProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final vendor = mockVendors[0];
    final grad = AppColors.vendorGradients[vendor.gradientIndex];
    final auth = Get.find<AuthController>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 28),
          Row(
            children: [
              VendorAvatar(initials: vendor.initials, gradient: grad, size: 64, fontSize: 22),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() => Text(auth.name.value.isNotEmpty ? auth.name.value : vendor.name, style: Theme.of(context).textTheme.titleLarge)),
                    const SizedBox(height: 2),
                    Text(vendor.category, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 6),
                    RatingRow(rating: vendor.rating, count: vendor.ratingCount),
                  ],
                ),
              ),
              IconButton(icon: Icon(Icons.edit_outlined, size: 18, color: AppColors.textMuted), onPressed: () {}),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
            child: Row(
              children: [
                _VStat('${vendor.savedCount}', 'Saves', AppColors.teal),
                _VDivider(),
                _VStat('${vendor.products.length}', 'Products', AppColors.orange),
                _VDivider(),
                _VStat('₦47k', 'Revenue', AppColors.purple),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SLabel('Delivery Options'),
          ...vendor.deliveryMethods.map((m) => _DeliveryToggle(method: m)),
          const SizedBox(height: 16),
          _SLabel('Paystack Account'),
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 2),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
            child: Row(
              children: [
                Container(width: 36, height: 36, decoration: BoxDecoration(color: AppColors.teal.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.account_balance_rounded, color: AppColors.teal, size: 18)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Access Bank · ****4521', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                      Text('Subaccount active · 92% payout enabled', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.teal.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(4)),
                  child: Text('Active', style: GoogleFonts.poppins(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.teal)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SLabel('Settings'),
          _SItem(icon: Icons.qr_code_rounded, label: 'Download QR Code', color: AppColors.purple, onTap: () {}),
          _SItem(icon: Icons.campaign_outlined, label: 'Post Announcement', onTap: () {}),
          _SItem(icon: Icons.help_outline_rounded, label: 'Help & Support', onTap: () {}),
          const SizedBox(height: 8),
          _SItem(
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
    Text(value, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: color)),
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

class _DeliveryToggle extends StatefulWidget {
  final String method;
  const _DeliveryToggle({required this.method});
  @override
  State<_DeliveryToggle> createState() => _DeliveryToggleState();
}

class _DeliveryToggleState extends State<_DeliveryToggle> {
  bool _on = true;
  IconData get _icon => switch (widget.method) {
    'Campus Delivery' => Icons.directions_bike_rounded,
    'Trade Fair Pickup' => Icons.store_rounded,
    _ => Icons.local_shipping_rounded,
  };
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
      child: Row(
        children: [
          Icon(_icon, size: 18, color: _on ? AppColors.teal : AppColors.textMuted),
          const SizedBox(width: 12),
          Expanded(child: Text(widget.method, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: _on ? AppColors.textPrimary : AppColors.textMuted))),
          Switch(value: _on, onChanged: (v) => setState(() => _on = v), activeThumbColor: AppColors.orange, activeTrackColor: AppColors.orange.withValues(alpha: 0.3), materialTapTargetSize: MaterialTapTargetSize.shrinkWrap),
        ],
      ),
    );
  }
}

class _SItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;
  final Widget? trailing;
  const _SItem({required this.icon, required this.label, required this.onTap, this.color, this.trailing});
  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textPrimary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
        child: Row(children: [
          Icon(icon, size: 18, color: c),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: c))),
          trailing ?? Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textMuted),
        ]),
      ),
    );
  }
}
