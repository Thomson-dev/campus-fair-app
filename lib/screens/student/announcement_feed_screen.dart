import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/student_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';
import 'announcement_detail_screen.dart';

class AnnouncementFeedScreen extends StatefulWidget {
  const AnnouncementFeedScreen({super.key});

  @override
  State<AnnouncementFeedScreen> createState() => _AnnouncementFeedScreenState();
}

class _AnnouncementFeedScreenState extends State<AnnouncementFeedScreen> {
  late final StudentDataController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<StudentDataController>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ctrl.fetchFeed());
  }

  Future<void> _openAnnouncement(Announcement item) async {
    Get.to(() => AnnouncementDetailScreen(
      announcement: item,
      vendorId: item.vendorId ?? '',
      vendorName: item.vendorName ?? 'Vendor',
      vendorPhotoUrl: item.vendorPhotoUrl,
    ));
  }

  Future<void> _muteVendor(Announcement item) async {
    final vendorId = item.vendorId;
    final vendorName = item.vendorName ?? 'this vendor';
    if (vendorId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Mute $vendorName?', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        content: Text("You'll stop getting updates from them, but they'll stay in your Saved Vendors.",
          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancel', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted))),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Mute', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.red, fontWeight: FontWeight.w600))),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await _ctrl.muteVendor(vendorId, true);
      Get.snackbar('Muted', "You won't get updates from $vendorName anymore.",
        snackPosition: SnackPosition.TOP, backgroundColor: AppColors.surface,
        colorText: AppColors.textPrimary, margin: const EdgeInsets.all(16), borderRadius: 12,
        icon: Icon(Icons.notifications_off_rounded, color: AppColors.textMuted, size: 20),
      );
    } catch (e) {
      Get.snackbar('Could not mute vendor', e.toString(),
        snackPosition: SnackPosition.TOP, backgroundColor: AppColors.surface,
        colorText: AppColors.textPrimary, margin: const EdgeInsets.all(16), borderRadius: 12,
        icon: const Icon(Icons.error_outline_rounded, color: AppColors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
        title: Text('Updates', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ),
      body: Obx(() {
        final items = _ctrl.feed;
        final loading = _ctrl.isLoadingFeed.value;

        if (loading && items.isEmpty) {
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            itemCount: 4,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, _) => const VendorOrderCardSkeleton(),
          );
        }

        if (items.isEmpty) {
          return RefreshIndicator(
            onRefresh: _ctrl.fetchFeed,
            color: AppColors.orange,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 80),
                EmptyState(
                  icon: Icons.campaign_outlined,
                  title: 'No updates yet',
                  subtitle: 'Updates from vendors you save will show up here.',
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _ctrl.fetchFeed,
          color: AppColors.orange,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) => _FeedCard(
              item: items[i],
              onTap: () => _openAnnouncement(items[i]),
              onMute: () => _muteVendor(items[i]),
            ),
          ),
        );
      }),
    );
  }
}

class _FeedCard extends StatelessWidget {
  final Announcement item;
  final VoidCallback onTap;
  final VoidCallback onMute;
  const _FeedCard({required this.item, required this.onTap, required this.onMute});

  @override
  Widget build(BuildContext context) {
    final name = item.vendorName ?? 'Vendor';
    final initials = name.trim().isEmpty ? '?' : name.trim().split(' ').take(2).map((w) => w[0]).join();
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              VendorAvatar(initials: initials, color: AppColors.orange, size: 32, fontSize: 12, imageUrl: item.vendorPhotoUrl),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    Text(item.date, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onMute,
                child: Icon(Icons.more_horiz_rounded, size: 18, color: AppColors.textMuted),
              ),
            ]),
            const SizedBox(height: 10),
            Text(item.text, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary, height: 1.5), maxLines: 4, overflow: TextOverflow.ellipsis),
            if (item.imageUrl != null) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(item.imageUrl!, width: double.infinity, height: 140, fit: BoxFit.cover),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
