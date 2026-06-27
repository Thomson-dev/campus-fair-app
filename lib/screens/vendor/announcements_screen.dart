import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../controllers/vendor_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../services/api_service.dart';
import '../../widgets/cf_widgets.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  late final VendorDataController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = Get.find<VendorDataController>();
    _ctrl.fetchAnnouncementUsage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
        title: Text('Announcements', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        actions: [
          Obx(() {
            final used  = _ctrl.announcementUsed.value;
            final limit = _ctrl.announcementLimit.value;
            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: TextButton.icon(
                onPressed: limit > 0 && used < limit ? () => _showCreateSheet(context) : null,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text('New', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600)),
                style: TextButton.styleFrom(foregroundColor: AppColors.orange),
              ),
            );
          }),
        ],
      ),
      body: Column(
        children: [
          Obx(() {
            final used  = _ctrl.announcementUsed.value;
            final limit = _ctrl.announcementLimit.value;
            if (limit == 0) return const SizedBox.shrink();
            final atCap = used >= limit;
            final resetsOn = _ctrl.announcementResetsOn.value;
            const mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
            final resetLabel = resetsOn != null ? '${mo[resetsOn.month - 1]} ${resetsOn.day}' : '';
            return Container(
              margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: (atCap ? AppColors.red : AppColors.orange).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(children: [
                Icon(Icons.campaign_rounded, size: 15, color: atCap ? AppColors.red : AppColors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    atCap
                        ? "You've used all $limit posts this month. Resets on $resetLabel."
                        : '$used of $limit posts used this month',
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500, color: atCap ? AppColors.red : AppColors.orange),
                  ),
                ),
              ]),
            );
          }),
          Expanded(
            child: Obx(() {
              if (_ctrl.isLoadingAnnouncements.value) {
                return const Center(child: CircularProgressIndicator(color: AppColors.orange));
              }
              if (_ctrl.announcements.isEmpty) {
                return const EmptyState(icon: Icons.campaign_outlined, title: 'No announcements yet', subtitle: 'Post an update to notify all students who saved your business.');
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                itemCount: _ctrl.announcements.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final item = _ctrl.announcements[i];
                  return _AnnouncementCard(item: item, onDelete: () => _confirmDelete(item));
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  void _showCreateSheet(BuildContext context) {
    final textCtrl = TextEditingController();
    File? pickedImage;
    bool posting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final charCount = textCtrl.text.length;
          final used  = _ctrl.announcementUsed.value;
          final limit = _ctrl.announcementLimit.value;
          final atCap = limit > 0 && used >= limit;

          Future<void> pickImage() async {
            final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
            if (picked != null) setSheet(() => pickedImage = File(picked.path));
          }

          Future<void> submit() async {
            setSheet(() => posting = true);
            try {
              String? imageUrl;
              String? imagePublicId;
              if (pickedImage != null) {
                final upload = await Get.find<ApiService>().uploadToCloudinary(pickedImage!, folder: 'campus_fair/announcements');
                imageUrl = upload.url;
                imagePublicId = upload.publicId;
              }
              await _ctrl.createAnnouncement(textCtrl.text.trim(), imageUrl: imageUrl, imagePublicId: imagePublicId);
              if (ctx.mounted) Navigator.pop(ctx);
            } catch (e) {
              setSheet(() => posting = false);
              Get.snackbar('Post failed', e.toString(),
                snackPosition: SnackPosition.TOP,
                backgroundColor: AppColors.surface,
                colorText: AppColors.textPrimary,
                margin: const EdgeInsets.all(16),
                borderRadius: 12,
              );
            }
          }

          return Container(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
            padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text('New Announcement', style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: (atCap ? AppColors.red : AppColors.orange).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('$used/$limit this month',
                          style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w500,
                            color: atCap ? AppColors.red : AppColors.orange)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: textCtrl,
                    maxLines: 5,
                    maxLength: 500,
                    onChanged: (_) => setSheet(() {}),
                    style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary, height: 1.55),
                    decoration: InputDecoration(
                      hintText: 'Share an update, offer, or event detail with your saved students…',
                      hintStyle: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted, height: 1.55),
                      filled: true,
                      fillColor: AppColors.surfaceAlt,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.all(14),
                      counterStyle: GoogleFonts.plusJakartaSans(fontSize: 11, color: charCount > 450 ? AppColors.orange : AppColors.textMuted),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // ── Photo attach ──────────────────────────────────────────
                  if (pickedImage == null)
                    GestureDetector(
                      onTap: pickImage,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceAlt,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_outlined, size: 16, color: AppColors.textSecondary),
                            const SizedBox(width: 8),
                            Text('Attach a photo (optional)', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    )
                  else
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(pickedImage!, width: double.infinity, height: 140, fit: BoxFit.cover),
                        ),
                        Positioned(
                          top: 8, right: 8,
                          child: GestureDetector(
                            onTap: () => setSheet(() => pickedImage = null),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                              child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),

                  // ── Live preview ──────────────────────────────────────────
                  if (textCtrl.text.trim().isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text('PREVIEW — HOW STUDENTS WILL SEE IT', style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.6)),
                    const SizedBox(height: 8),
                    Obx(() => _AnnouncementPreview(
                      vendorName: _ctrl.profileName.value,
                      vendorPhotoUrl: _ctrl.profilePhotoUrl.value,
                      text: textCtrl.text.trim(),
                      image: pickedImage,
                    )),
                  ],

                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: CFButton(
                      label: 'Post Announcement',
                      loading: posting,
                      onTap: textCtrl.text.trim().isEmpty || atCap ? null : submit,
                      color: AppColors.orange,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(Announcement item) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete announcement?', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        content: Text('This cannot be undone.', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Cancel', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted))),
          TextButton(
            onPressed: () async {
              Get.back();
              try {
                await _ctrl.deleteAnnouncement(item.id);
              } catch (e) {
                Get.snackbar('Delete failed', e.toString(),
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: AppColors.surface,
                  colorText: AppColors.textPrimary,
                  margin: const EdgeInsets.all(16),
                  borderRadius: 12,
                );
              }
            },
            child: Text('Delete', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.red, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementPreview extends StatelessWidget {
  final String vendorName;
  final String vendorPhotoUrl;
  final String text;
  final File? image;
  const _AnnouncementPreview({required this.vendorName, required this.vendorPhotoUrl, required this.text, this.image});

  @override
  Widget build(BuildContext context) {
    final initials = vendorName.trim().isEmpty ? '?' : vendorName.trim().split(' ').take(2).map((w) => w[0]).join();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            VendorAvatar(initials: initials, color: AppColors.orange, size: 30, fontSize: 12, imageUrl: vendorPhotoUrl),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vendorName, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  Text('Just now', style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textMuted)),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary, height: 1.5)),
          if (image != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(image!, width: double.infinity, height: 120, fit: BoxFit.cover),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final Announcement item;
  final VoidCallback onDelete;
  const _AnnouncementCard({required this.item, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.campaign_rounded, size: 16, color: AppColors.orange),
              const SizedBox(width: 8),
              Text(item.date, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
              const Spacer(),
              GestureDetector(
                onTap: onDelete,
                child: Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(item.text, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary, height: 1.55)),
          if (item.imageUrl != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(item.imageUrl!, width: double.infinity, height: 160, fit: BoxFit.cover),
            ),
          ],
          if (item.reach > 0) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.people_outline_rounded, size: 13, color: AppColors.textMuted),
                const SizedBox(width: 5),
                Text('${item.reach} students notified', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
