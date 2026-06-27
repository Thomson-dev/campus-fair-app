import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../controllers/auth_controller.dart';
import '../../core/colors.dart';
import '../../services/api_service.dart';
import '../../widgets/cf_widgets.dart';
import '../vendor/vendor_shell.dart';
import 'auth_widgets.dart';

const _categories = [
  'Food & Drinks',
  'Fashion',
  'Tech & Gadgets',
  'Health & Beauty',
  'Arts & Crafts',
  'Services',
  'Other',
];

class VendorRegisterScreen extends StatefulWidget {
  const VendorRegisterScreen({super.key});

  @override
  State<VendorRegisterScreen> createState() => _VendorRegisterScreenState();
}

class _VendorRegisterScreenState extends State<VendorRegisterScreen> {
  final _auth = Get.find<AuthController>();
  final _pageCtrl = PageController();
  int _page = 0;

  // Step 1
  final _step1Key = GlobalKey<FormState>();
  final _name    = TextEditingController();
  final _email   = TextEditingController();
  final _pass    = TextEditingController();
  final _confirm = TextEditingController();
  final _phone   = TextEditingController();
  bool _obscurePass    = true;
  bool _obscureConfirm = true;

  // Step 2
  final _step2Key = GlobalKey<FormState>();
  final _bizName = TextEditingController();
  final _bizDesc = TextEditingController();
  String? _category;
  File?  _pickedImage;
  bool _termsAccepted = false;
  bool _loading = false;

  @override
  void dispose() {
    _pageCtrl.dispose();
    _name.dispose(); _email.dispose(); _pass.dispose();
    _confirm.dispose(); _phone.dispose();
    _bizName.dispose(); _bizDesc.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (_page == 1) {
      _pageCtrl.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      Get.back();
    }
  }

  void _next() {
    if (!_step1Key.currentState!.validate()) return;
    _pageCtrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  void _snack(String title, String msg) {
    Get.snackbar('', '',
      titleText: Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      messageText: Text(msg, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
      icon: const Icon(Icons.info_rounded, color: AppColors.orange, size: 20),
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.surface,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  Future<void> _submit() async {
    if (!_step2Key.currentState!.validate()) return;
    if (_category == null) { _snack('Pick a category', 'Select your business category.'); return; }
    if (!_termsAccepted) { _snack('Terms required', 'Please accept the terms to continue.'); return; }
    setState(() => _loading = true);
    try {
      String? photoUrl;
      String? photoPublicId;
      if (_pickedImage != null) {
        try {
          final upload = await Get.find<ApiService>().uploadToCloudinary(_pickedImage!);
          photoUrl      = upload.url;
          photoPublicId = upload.publicId;
        } catch (_) {}
      }
      await _auth.registerVendor(
        nameVal: _name.text.trim(),
        emailVal: _email.text.trim(),
        password: _pass.text,
        phone: _phone.text.trim(),
        businessName: _bizName.text.trim(),
        category: _category!,
        description: _bizDesc.text.trim(),
        photoUrl: photoUrl,
        photoPublicId: photoPublicId,
      );
      Get.offAll(() => const VendorShell());
    } catch (e) {
      _snack('Registration Failed', e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: _handleBack,
        ),
        // ── Step progress bar ──────────────────────────────────
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: _StepBar(page: _page),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (p) => setState(() => _page = p),
                children: [
                  _Step1(
                    formKey: _step1Key,
                    name: _name, email: _email, pass: _pass,
                    confirm: _confirm, phone: _phone,
                    obscurePass: _obscurePass,
                    obscureConfirm: _obscureConfirm,
                    onTogglePass: () => setState(() => _obscurePass = !_obscurePass),
                    onToggleConfirm: () => setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                  _Step2(
                    formKey: _step2Key,
                    bizName: _bizName, bizDesc: _bizDesc,
                    category: _category,
                    pickedImage: _pickedImage,
                    termsAccepted: _termsAccepted,
                    onCategoryPicked: (c) => setState(() => _category = c),
                    onTermsChanged: (v) => setState(() => _termsAccepted = v ?? false),
                    onImagePicked: (f) => setState(() => _pickedImage = f),
                  ),
                ],
              ),
            ),

            // ── Bottom CTA ───────────────────────────────────────
            Container(
              padding: EdgeInsets.fromLTRB(24, 12, 24, 12 + MediaQuery.of(context).padding.bottom),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: _page == 0
                        ? CFButton(label: 'Continue', onTap: _next, icon: Icons.arrow_forward_rounded, color: AppColors.orange)
                        : CFButton(label: 'Create Account', onTap: _loading ? null : _submit, loading: _loading, color: AppColors.orange),
                  ),
                  if (_page == 0) ...[
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: Get.back,
                      child: Text.rich(
                        TextSpan(
                          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted),
                          children: [
                            const TextSpan(text: 'Already have an account? '),
                            TextSpan(text: 'Log in', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.orange, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Step progress bar ────────────────────────────────────────────────────────

class _StepBar extends StatelessWidget {
  final int page;
  const _StepBar({required this.page});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
       
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
          child: Row(
            children: [
              Expanded(child: _StepLabel('Account details', active: true, done: page > 0)),
              Expanded(child: _StepLabel('Business profile', active: page >= 1, done: false)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(child: Container(height: 3, decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(width: 6),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 3,
                  decoration: BoxDecoration(
                    color: page >= 1 ? AppColors.orange : AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _StepLabel extends StatelessWidget {
  final String label;
  final bool active;
  final bool done;
  const _StepLabel(this.label, {required this.active, required this.done});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (done) ...[
        const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.orange),
        const SizedBox(width: 4),
      ],
      Text(label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          color: active ? AppColors.textPrimary : AppColors.textMuted,
        )),
    ],
  );
}

// ─── Shared label widget ──────────────────────────────────────────────────────

class _L extends StatelessWidget {
  final String text;
  const _L(this.text);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
      const SizedBox(width: 3),
      const Text('*', style: TextStyle(color: AppColors.orange, fontSize: 13, fontWeight: FontWeight.w600)),
    ],
  );
}

// ─── Step 1: Account details ──────────────────────────────────────────────────

class _Step1 extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController name, email, pass, confirm, phone;
  final bool obscurePass, obscureConfirm;
  final VoidCallback onTogglePass, onToggleConfirm;

  const _Step1({
    required this.formKey,
    required this.name, required this.email, required this.pass,
    required this.confirm, required this.phone,
    required this.obscurePass, required this.obscureConfirm,
    required this.onTogglePass, required this.onToggleConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Let's get started", style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.5)),
            const SizedBox(height: 8),
            Text('Create your vendor account to start selling at campus fairs.', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.55)),
            const SizedBox(height: 32),

            _L("Owner's full name"),
            const SizedBox(height: 6),
            CFTextField(controller: name, hint: 'Tunde Adeyemi', prefixIcon: Icons.person_outline_rounded, validator: (v) => v!.trim().length >= 2 ? null : 'Enter your full name'),
            const SizedBox(height: 18),

            _L('Email address'),
            const SizedBox(height: 6),
            CFTextField(controller: email, hint: 'business@email.com', prefixIcon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress, validator: (v) => v!.contains('@') ? null : 'Enter a valid email'),
            const SizedBox(height: 18),

            _L('Password'),
            const SizedBox(height: 6),
            CFTextField(controller: pass, hint: '••••••••', prefixIcon: Icons.lock_outline_rounded, obscure: obscurePass, suffix: EyeToggle(obscure: obscurePass, onTap: onTogglePass), validator: (v) => v!.length >= 6 ? null : 'Min 6 characters'),
            const SizedBox(height: 18),

            _L('Confirm password'),
            const SizedBox(height: 6),
            CFTextField(controller: confirm, hint: '••••••••', prefixIcon: Icons.lock_outline_rounded, obscure: obscureConfirm, suffix: EyeToggle(obscure: obscureConfirm, onTap: onToggleConfirm), validator: (v) => v == pass.text ? null : "Passwords don't match"),
            const SizedBox(height: 18),

            _L('WhatsApp number'),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🇳🇬', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Text('+234', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CFTextField(
                    controller: phone,
                    hint: '0801 234 5678',
                    keyboardType: TextInputType.phone,
                    validator: (v) => v!.replaceAll(RegExp(r'\D'), '').length >= 10 ? null : 'Enter a valid number',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 13, color: AppColors.textMuted),
                const SizedBox(width: 5),
                Text('Students will use this to contact you directly.', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Step 2: Business profile ─────────────────────────────────────────────────

class _Step2 extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController bizName, bizDesc;
  final String? category;
  final File? pickedImage;
  final bool termsAccepted;
  final ValueChanged<String> onCategoryPicked;
  final ValueChanged<bool?> onTermsChanged;
  final ValueChanged<File?> onImagePicked;

  const _Step2({
    required this.formKey,
    required this.bizName, required this.bizDesc,
    required this.category,
    required this.pickedImage,
    required this.termsAccepted,
    required this.onCategoryPicked,
    required this.onTermsChanged,
    required this.onImagePicked,
  });

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 800,
    );
    if (picked != null) onImagePicked(File(picked.path));
  }

  void _pickCategory(BuildContext context) {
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
            ..._categories.map((cat) => ListTile(
              title: Text(cat, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary)),
              trailing: cat == category ? const Icon(Icons.check_rounded, size: 18, color: AppColors.orange) : null,
              onTap: () { onCategoryPicked(cat); Navigator.pop(context); },
            )),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your business profile', style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.5)),
            const SizedBox(height: 8),
            Text('Tell students what you sell and what makes you stand out.', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.55)),
            const SizedBox(height: 32),

            // ── Photo picker ───────────────────────────────────
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    Container(
                      width: 88, height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surfaceAlt,
                        border: Border.all(color: pickedImage != null ? AppColors.orange : AppColors.border, width: 2),
                      ),
                      clipBehavior: Clip.hardEdge,
                      child: pickedImage != null
                          ? Image.file(pickedImage!, fit: BoxFit.cover)
                          : Icon(Icons.storefront_rounded, size: 34, color: AppColors.textMuted),
                    ),
                    Positioned(
                      bottom: 0, right: 0,
                      child: Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.orange,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.background, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt_rounded, size: 14, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                pickedImage != null ? 'Tap to change photo' : 'Add logo (optional)',
                style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted),
              ),
            ),
            const SizedBox(height: 24),

            _L('Business name'),
            const SizedBox(height: 6),
            CFTextField(controller: bizName, hint: 'e.g. Zara Eats', prefixIcon: Icons.storefront_rounded, validator: (v) => v!.trim().length >= 2 ? null : 'Enter your business name'),
            const SizedBox(height: 18),

            _L('Category'),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: () => _pickCategory(context),
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: category != null ? AppColors.orange : AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.category_rounded, size: 18, color: category != null ? AppColors.orange : AppColors.textMuted),
                    const SizedBox(width: 12),
                    Expanded(child: Text(category ?? 'Select category', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: category != null ? AppColors.textPrimary : AppColors.textMuted))),
                    Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            _L('Short description'),
            const SizedBox(height: 6),
            CFTextField(controller: bizDesc, hint: 'What makes your business special?', prefixIcon: Icons.notes_rounded, maxLines: 3, validator: (v) => v!.trim().length >= 10 ? null : 'Add at least 10 characters'),
            const SizedBox(height: 20),

            // ── Bank details note ──────────────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.teal.withValues(alpha: 0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.account_balance_rounded, size: 16, color: AppColors.teal),
                  const SizedBox(width: 10),
                  Expanded(child: Text('Bank details for payouts are added later in your vendor dashboard — not required here.', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.teal, height: 1.6))),
                ],
              ),
            ),
            const SizedBox(height: 24),

            TermsRow(accepted: termsAccepted, onChanged: onTermsChanged),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

