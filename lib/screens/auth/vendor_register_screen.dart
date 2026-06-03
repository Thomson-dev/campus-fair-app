import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../core/colors.dart';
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
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final _phone = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  // Step 2
  final _step2Key = GlobalKey<FormState>();
  final _bizName = TextEditingController();
  final _bizDesc = TextEditingController();
  String? _category;
  bool _termsAccepted = false;
  bool _loading = false;

  @override
  void dispose() {
    _pageCtrl.dispose();
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    _phone.dispose();
    _bizName.dispose();
    _bizDesc.dispose();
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
      titleText: Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      messageText: Text(msg, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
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
    await Future.delayed(const Duration(milliseconds: 1300));
    _auth.role.value = 'vendor';
    _auth.name.value = _name.text.trim();
    _auth.email.value = _email.text.trim();
    Get.offAll(() => const VendorShell());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: _handleBack),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: _VendorStepBar(page: _page),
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
                    name: _name, email: _email, pass: _pass, confirm: _confirm, phone: _phone,
                    obscurePass: _obscurePass,
                    obscureConfirm: _obscureConfirm,
                    onTogglePass: () => setState(() => _obscurePass = !_obscurePass),
                    onToggleConfirm: () => setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                  _Step2(
                    formKey: _step2Key,
                    bizName: _bizName, bizDesc: _bizDesc,
                    category: _category,
                    termsAccepted: _termsAccepted,
                    onCategoryPicked: (c) => setState(() => _category = c),
                    onTermsChanged: (v) => setState(() => _termsAccepted = v ?? false),
                  ),
                ],
              ),
            ),

            // Bottom bar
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
                        ? CFButton(label: 'Next', onTap: _next, icon: Icons.arrow_forward_rounded, color: AppColors.orange)
                        : CFButton(label: 'Create Account', onTap: _loading ? null : _submit, loading: _loading, color: AppColors.orange),
                  ),
                  if (_page == 0) ...[
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Text.rich(
                        TextSpan(
                          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMuted),
                          children: [
                            const TextSpan(text: 'Already have an account? '),
                            TextSpan(text: 'Log in', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.orange, fontWeight: FontWeight.w600)),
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

class _VendorStepBar extends StatelessWidget {
  final int page;
  const _VendorStepBar({required this.page});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(height: 1, color: AppColors.border),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
          child: Row(
            children: [
              Expanded(child: _StepLabel('Account', active: true)),
              Expanded(child: _StepLabel('Business Profile', active: page >= 1)),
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
                  decoration: BoxDecoration(color: page >= 1 ? AppColors.orange : AppColors.surfaceAlt, borderRadius: BorderRadius.circular(2)),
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
  const _StepLabel(this.label, {required this.active});

  @override
  Widget build(BuildContext context) => Text(label,
    style: GoogleFonts.poppins(fontSize: 12, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: active ? AppColors.textPrimary : AppColors.textMuted));
}

// ─── Step 1: Account ─────────────────────────────────────────────────────────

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
            RoleBadge('Vendor', AppColors.orange),
            const SizedBox(height: 20),
            Text("Let's set up your account", style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimary, letterSpacing: -0.3)),
            const SizedBox(height: 6),
            Text('Step 1 of 2 — your personal details.', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
            const SizedBox(height: 32),

            CFTextField(controller: name, label: "Owner's full name", hint: 'Tunde Adeyemi', prefixIcon: Icons.person_outline_rounded, validator: (v) => v!.trim().length >= 2 ? null : 'Enter your full name'),
            const SizedBox(height: 14),

            CFTextField(controller: email, label: 'Email address', hint: 'business@email.com', prefixIcon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress, validator: (v) => v!.contains('@') ? null : 'Enter a valid email'),
            const SizedBox(height: 14),

            CFTextField(controller: pass, label: 'Password', hint: '••••••••', prefixIcon: Icons.lock_outline_rounded, obscure: obscurePass, suffix: EyeToggle(obscure: obscurePass, onTap: onTogglePass), validator: (v) => v!.length >= 6 ? null : 'Min 6 characters'),
            const SizedBox(height: 14),

            CFTextField(controller: confirm, label: 'Confirm password', hint: '••••••••', prefixIcon: Icons.lock_outline_rounded, obscure: obscureConfirm, suffix: EyeToggle(obscure: obscureConfirm, onTap: onToggleConfirm), validator: (v) => v == pass.text ? null : "Passwords don't match"),
            const SizedBox(height: 14),

            CFTextField(
              controller: phone,
              label: 'WhatsApp number',
              hint: '0801 234 5678',
              prefixIcon: Icons.phone_rounded,
              keyboardType: TextInputType.phone,
              validator: (v) => v!.replaceAll(RegExp(r'\D'), '').length >= 10 ? null : 'Enter a valid phone number',
            ),
            const SizedBox(height: 8),
            Text('Students will use this to contact you.', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}

// ─── Step 2: Business Profile ─────────────────────────────────────────────────

class _Step2 extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController bizName, bizDesc;
  final String? category;
  final bool termsAccepted;
  final ValueChanged<String> onCategoryPicked;
  final ValueChanged<bool?> onTermsChanged;

  const _Step2({
    required this.formKey,
    required this.bizName, required this.bizDesc,
    required this.category,
    required this.termsAccepted,
    required this.onCategoryPicked,
    required this.onTermsChanged,
  });

  void _pickCategory(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(margin: const EdgeInsets.only(top: 12, bottom: 4), width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
            Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 12), child: Text('Business Category', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
            Divider(height: 1, color: AppColors.border),
            ..._categories.map((cat) => ListTile(
              title: Text(cat, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textPrimary)),
              trailing: cat == category ? const Icon(Icons.check_rounded, size: 18, color: AppColors.orange) : null,
              onTap: () {
                onCategoryPicked(cat);
                Navigator.pop(context);
              },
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
            RoleBadge('Vendor', AppColors.orange),
            const SizedBox(height: 20),
            Text('Your business profile', style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600, color: AppColors.textPrimary, letterSpacing: -0.3)),
            const SizedBox(height: 6),
            Text('Step 2 of 2 — what you sell and who you are.', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
            const SizedBox(height: 32),

            CFTextField(controller: bizName, label: 'Business name', hint: 'e.g. Zara Eats', prefixIcon: Icons.storefront_rounded, validator: (v) => v!.trim().length >= 2 ? null : 'Enter your business name'),
            const SizedBox(height: 14),

            // Category picker
            GestureDetector(
              onTap: () => _pickCategory(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: category != null ? AppColors.orange : AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.category_rounded, size: 18, color: category != null ? AppColors.orange : AppColors.textMuted),
                    const SizedBox(width: 12),
                    Expanded(child: Text(category ?? 'Select category', style: GoogleFonts.poppins(fontSize: 13, color: category != null ? AppColors.textPrimary : AppColors.textMuted))),
                    Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            CFTextField(controller: bizDesc, label: 'Short description', hint: 'What makes your business special?', prefixIcon: Icons.notes_rounded, maxLines: 3, validator: (v) => v!.trim().length >= 10 ? null : 'Add at least 10 characters'),
            const SizedBox(height: 14),

            // Logo placeholder
            _LogoPlaceholder(),
            const SizedBox(height: 8),
            Text('You can update your logo anytime from the dashboard.', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted)),
            const SizedBox(height: 28),

            // Bank details note
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.teal.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.teal.withValues(alpha: 0.2)),
              ),
              child: Row(children: [
                const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.teal),
                const SizedBox(width: 10),
                Expanded(child: Text('Bank details are collected after registration in your dashboard — not here.', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.teal, height: 1.5))),
              ]),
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

// ─── Business logo placeholder ────────────────────────────────────────────────

class _LogoPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1.5, style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_rounded, size: 28, color: AppColors.textMuted),
            const SizedBox(height: 6),
            Text('Tap to add business logo', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted)),
            Text('PNG, JPG — optional', style: GoogleFonts.poppins(fontSize: 10, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}
