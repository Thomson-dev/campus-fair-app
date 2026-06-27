import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/student_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';

class AnnouncementDetailScreen extends StatelessWidget {
  final Announcement announcement;
  final String vendorId;
  final String vendorName;
  final String? vendorPhotoUrl;

  const AnnouncementDetailScreen({
    super.key,
    required this.announcement,
    required this.vendorId,
    required this.vendorName,
    this.vendorPhotoUrl,
  });

  Future<void> _muteVendor(BuildContext context) async {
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
      await Get.find<StudentDataController>().muteVendor(vendorId, true);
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
    final initials = vendorName.trim().isEmpty ? '?' : vendorName.trim().split(' ').take(2).map((w) => w[0]).join();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
        title: Text('Update', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        actions: [
          IconButton(
            icon: Icon(Icons.notifications_off_outlined, size: 20, color: AppColors.textPrimary),
            onPressed: () => _muteVendor(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          Row(children: [
            VendorAvatar(initials: initials, color: AppColors.orange, size: 40, fontSize: 15, imageUrl: vendorPhotoUrl),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vendorName, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  Text(announcement.date, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 16),
          Text(announcement.text, style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textPrimary, height: 1.6)),
          if (announcement.imageUrl != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(announcement.imageUrl!, width: double.infinity, fit: BoxFit.cover),
            ),
          ],
        ],
      ),
    );
  }
}
