import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/student_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';
import '../vendor_profile_screen.dart';

class SavedTab extends StatefulWidget {
  const SavedTab({super.key});

  @override
  State<SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends State<SavedTab> {
  late final StudentDataController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<StudentDataController>();
    _ctrl.fetchSaved();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Obx(() {
        final vendors = _ctrl.savedVendors;
        final loading = _ctrl.isLoadingSaved.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Saved Vendors', style: Theme.of(context).textTheme.displaySmall),
                  const SizedBox(height: 4),
                  Text('${vendors.length} vendor${vendors.length == 1 ? '' : 's'} saved',
                      style: Theme.of(context).textTheme.bodySmall),
                  if (_ctrl.pendingCodes.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: AppColors.amber.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.cloud_off_rounded, size: 14, color: AppColors.amber),
                        const SizedBox(width: 8),
                        Text(
                          '${_ctrl.pendingCodes.length} code${_ctrl.pendingCodes.length == 1 ? '' : 's'} waiting to sync',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.amber, fontWeight: FontWeight.w600),
                        ),
                      ]),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _ctrl.fetchSaved,
                color: AppColors.orange,
                child: loading && vendors.isEmpty
                    ? ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        itemCount: 5,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, _) => const SavedVendorSkeleton(),
                      )
                    : vendors.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              EmptyState(
                                icon: Icons.bookmark_border_rounded,
                                title: 'No saved vendors yet',
                                subtitle: 'Tap the orange button and enter a vendor code at their booth.',
                              ),
                            ],
                          )
                        : ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                            itemCount: vendors.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (_, i) => _SavedVendorCard(
                              vendor: vendors[i],
                              onUnsave: () => _ctrl.unsaveVendor(vendors[i].id),
                            ),
                          ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _SavedVendorCard extends StatelessWidget {
  final Vendor vendor;
  final VoidCallback onUnsave;
  const _SavedVendorCard({required this.vendor, required this.onUnsave});

  @override
  Widget build(BuildContext context) {
    final grad = AppColors.vendorColors[vendor.gradientIndex];
    return GestureDetector(
      onTap: () => Get.to(() => VendorProfileScreen(vendor: vendor)),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            VendorAvatar(initials: vendor.initials, color: grad, size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vendor.name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(vendor.category, style: Theme.of(context).textTheme.bodySmall),
                  if (vendor.rating > 0) ...[
                    const SizedBox(height: 6),
                    RatingRow(rating: vendor.rating, count: vendor.ratingCount),
                  ],
                ],
              ),
            ),
            Column(
              children: [
                GestureDetector(
                  onTap: onUnsave,
                  child: Icon(Icons.bookmark_rounded, color: grad, size: 20),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 30,
                  child: CFButton(
                    label: 'Shop',
                    onTap: () => Get.to(() => VendorProfileScreen(vendor: vendor)),
                    small: true,
                    color: grad,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
