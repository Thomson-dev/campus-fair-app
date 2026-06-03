import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';
import '../vendor_profile_screen.dart';

class SavedTab extends StatelessWidget {
  const SavedTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Saved Vendors', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 4),
                Text('${savedVendors.length} vendors saved', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          savedVendors.isEmpty
              ? const EmptyState(icon: Icons.bookmark_border_rounded, title: 'No saved vendors yet', subtitle: 'Visit a booth at the fair and enter their vendor code to save them here.')
              : Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: savedVendors.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _SavedVendorCard(vendor: savedVendors[i]),
                  ),
                ),
        ],
      ),
    );
  }
}

class _SavedVendorCard extends StatelessWidget {
  final Vendor vendor;
  const _SavedVendorCard({required this.vendor});

  @override
  Widget build(BuildContext context) {
    final grad = AppColors.vendorGradients[vendor.gradientIndex];
    return GestureDetector(
      onTap: () => Get.to(() => VendorProfileScreen(vendor: vendor)),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
        child: Row(
          children: [
            VendorAvatar(initials: vendor.initials, gradient: grad, size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vendor.name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(vendor.category, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 6),
                  RatingRow(rating: vendor.rating, count: vendor.ratingCount),
                ],
              ),
            ),
            Column(
              children: [
                Icon(Icons.bookmark_rounded, color: grad[0], size: 20),
                const SizedBox(height: 12),
                SizedBox(
                  height: 30,
                  child: CFButton(label: 'Shop', onTap: () => Get.to(() => VendorProfileScreen(vendor: vendor)), small: true, color: grad[0]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
