import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../controllers/vendor_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../widgets/cf_widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _ctrl = Get.find<VendorDataController>();

  late final _bizNameCtrl = TextEditingController(text: _ctrl.profileName.value);
  late final _taglineCtrl = TextEditingController(text: _ctrl.profileTagline.value);
  late final _descCtrl    = TextEditingController(text: _ctrl.profileDescription.value);
  late final _waCtrl      = TextEditingController(text: _ctrl.contactWhatsapp.value);
  late final _igCtrl      = TextEditingController(text: _ctrl.contactInstagram.value);
  late final _emailCtrl   = TextEditingController(text: _ctrl.contactEmail.value);
  String? _category;
  bool _loading = false;
  bool _uploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _category = _ctrl.profileCategory.value.isNotEmpty ? _ctrl.profileCategory.value : null;
  }

  @override
  void dispose() {
    _bizNameCtrl.dispose(); _taglineCtrl.dispose(); _descCtrl.dispose();
    _waCtrl.dispose(); _igCtrl.dispose(); _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    setState(() => _uploadingPhoto = true);
    try {
      await _ctrl.uploadProfilePhoto(File(picked.path));
    } catch (e) {
      Get.snackbar('Could not upload photo', e.toString(),
        snackPosition: SnackPosition.TOP, backgroundColor: AppColors.surface,
        colorText: AppColors.textPrimary, margin: const EdgeInsets.all(16), borderRadius: 12,
        icon: const Icon(Icons.error_outline_rounded, color: AppColors.red),
      );
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  void _pickCategory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(margin: const EdgeInsets.only(top: 12, bottom: 4), width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
            Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 12), child: Text('Business Category', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
            Divider(height: 1, color: AppColors.border),
            ...vendorCategories.map((cat) => ListTile(
              title: Text(cat, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary)),
              trailing: cat == _category ? const Icon(Icons.check_rounded, size: 18, color: AppColors.orange) : null,
              onTap: () { setState(() => _category = cat); Navigator.pop(context); },
            )),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final name = _bizNameCtrl.text.trim();
    if (name.isEmpty || _category == null) {
      Get.snackbar('Missing info', 'Business name and category are required.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.surface,
        colorText: AppColors.textPrimary,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
      return;
    }
    setState(() => _loading = true);
    try {
      await _ctrl.updateProfile(
        businessName: name,
        tagline:      _taglineCtrl.text.trim(),
        description:  _descCtrl.text.trim(),
        category:     _category!,
        whatsapp:     _waCtrl.text.trim(),
        instagram:    _igCtrl.text.trim(),
        email:        _emailCtrl.text.trim(),
      );
      Get.back();
      Get.snackbar('', '',
        titleText: Text('Profile updated', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        messageText: Text('Your business profile has been saved.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
        icon: const Icon(Icons.check_circle_rounded, color: AppColors.teal, size: 20),
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.surface,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    } catch (e) {
      Get.snackbar('Save failed', e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: AppColors.surface,
        colorText: AppColors.textPrimary,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: const Icon(Icons.error_outline_rounded, color: AppColors.red),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
        title: Text('Edit Profile', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          // ── Logo picker ─────────────────────────────────────────────
          Center(
            child: Stack(
              children: [
                Obx(() {
                  final n = _ctrl.profileName.value;
                  final initials = n.trim().isEmpty ? '?' : n.trim().split(' ').take(2).map((w) => w[0]).join();
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      VendorAvatar(initials: initials, color: AppColors.orange, size: 88, fontSize: 28, imageUrl: _ctrl.profilePhotoUrl.value),
                      if (_uploadingPhoto)
                        Container(
                          width: 88, height: 88,
                          decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.black26),
                          child: const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))),
                        ),
                    ],
                  );
                }),
                Positioned(
                  bottom: 0, right: 0,
                  child: GestureDetector(
                    onTap: _uploadingPhoto ? null : _pickPhoto,
                    child: Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(color: AppColors.orange, shape: BoxShape.circle, border: Border.all(color: AppColors.background, width: 2)),
                      child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // ── Business info ───────────────────────────────────────────
          _SLabel('Business Info'),
          CFTextField(controller: _bizNameCtrl, hint: 'Business name', label: 'Business name', prefixIcon: Icons.storefront_rounded),
          const SizedBox(height: 12),
          CFTextField(controller: _taglineCtrl, hint: 'Short tagline', label: 'Tagline', prefixIcon: Icons.short_text_rounded),
          const SizedBox(height: 12),

          // Category picker
          GestureDetector(
            onTap: _pickCategory,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _category != null ? AppColors.orange : AppColors.border),
              ),
              child: Row(children: [
                Icon(Icons.category_rounded, size: 18, color: _category != null ? AppColors.orange : AppColors.textMuted),
                const SizedBox(width: 12),
                Expanded(child: Text(_category ?? 'Select category', style: GoogleFonts.plusJakartaSans(fontSize: 14, color: _category != null ? AppColors.textPrimary : AppColors.textMuted))),
                Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: AppColors.textMuted),
              ]),
            ),
          ),
          const SizedBox(height: 12),

          // Description with char counter
          Stack(
            children: [
              CFTextField(
                controller: _descCtrl,
                hint: 'Tell students about your business…',
                label: 'Description',
                maxLines: 4,
              ),
              Positioned(
                right: 12, bottom: 10,
                child: ValueListenableBuilder(
                  valueListenable: _descCtrl,
                  builder: (_, v, _) => Text('${v.text.length}/1000', style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.textMuted)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Contact info ────────────────────────────────────────────
          _SLabel('Contact Info'),
          CFTextField(controller: _waCtrl, hint: '0801 234 5678', label: 'WhatsApp number', prefixIcon: Icons.chat_rounded, keyboardType: TextInputType.phone),
          const SizedBox(height: 12),
          CFTextField(controller: _igCtrl, hint: '@yourbusiness', label: 'Instagram handle', prefixIcon: Icons.alternate_email_rounded),
          const SizedBox(height: 12),
          CFTextField(controller: _emailCtrl, hint: 'you@business.com', label: 'Email address', prefixIcon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 8),
          Row(children: [
            Icon(Icons.info_outline_rounded, size: 12, color: AppColors.textMuted),
            const SizedBox(width: 5),
            Text('Contact info is visible on your public profile.', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
          ]),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + MediaQuery.of(context).padding.bottom),
        decoration: BoxDecoration(color: AppColors.background, border: Border(top: BorderSide(color: AppColors.border, width: 0.5))),
        child: SizedBox(
          width: double.infinity,
          child: CFButton(label: 'Save Changes', onTap: _loading ? null : _save, loading: _loading, color: AppColors.orange),
        ),
      ),
    );
  }
}

class _SLabel extends StatelessWidget {
  final String text;
  const _SLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text.toUpperCase(), style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.8)),
  );
}
