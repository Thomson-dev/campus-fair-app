import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../core/colors.dart';
import '../../widgets/cf_widgets.dart';
import '../organizer/organizer_shell.dart';
import 'auth_widgets.dart';

class OrganizerRegisterScreen extends StatefulWidget {
  const OrganizerRegisterScreen({super.key});

  @override
  State<OrganizerRegisterScreen> createState() => _OrganizerRegisterScreenState();
}

class _OrganizerRegisterScreenState extends State<OrganizerRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _auth = Get.find<AuthController>();

  final _name = TextEditingController();
  final _institution = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final _phone = TextEditingController();

  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _termsAccepted = false;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _institution.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _snack(String title, String msg) {
    Get.snackbar('', '',
      titleText: Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      messageText: Text(msg, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
      icon: const Icon(Icons.info_rounded, color: AppColors.purple, size: 20),
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.surface,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_termsAccepted) {
      _snack('Terms required', 'Please accept the terms to continue.');
      return;
    }
    setState(() => _loading = true);
    try {
      await _auth.registerOrganizer(
        nameVal: _name.text.trim(),
        emailVal: _email.text.trim(),
        password: _pass.text,
        phone: _phone.text.trim(),
        institution: _institution.text.trim(),
      );
      Get.offAll(() => const OrganizerShell());
    } catch (e) {
      _snack('Registration Failed', e.toString());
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
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: Get.back),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      Text('Create your account', style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.textPrimary, letterSpacing: -0.3)),
                      const SizedBox(height: 6),
                      Text('Host and manage campus trade fair events.', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
                      const SizedBox(height: 32),

                      CFTextField(
                        controller: _name,
                        label: 'Full name',
                        hint: 'Chioma Nwosu',
                        prefixIcon: Icons.person_outline_rounded,
                        validator: (v) => v!.trim().length >= 2 ? null : 'Enter your full name',
                      ),
                      const SizedBox(height: 14),

                      CFTextField(
                        controller: _institution,
                        label: 'Institution name',
                        hint: 'University of Lagos',
                        prefixIcon: Icons.account_balance_rounded,
                        validator: (v) => v!.trim().length >= 2 ? null : 'Enter your institution',
                      ),
                      const SizedBox(height: 14),

                      CFTextField(
                        controller: _email,
                        label: 'Official email',
                        hint: 'you@institution.edu.ng',
                        prefixIcon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => v!.contains('@') ? null : 'Enter a valid email',
                      ),
                      const SizedBox(height: 14),

                      CFTextField(
                        controller: _pass,
                        label: 'Password',
                        hint: '••••••••',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscure: _obscurePass,
                        suffix: EyeToggle(obscure: _obscurePass, onTap: () => setState(() => _obscurePass = !_obscurePass)),
                        validator: (v) => v!.length >= 6 ? null : 'Min 6 characters',
                      ),
                      const SizedBox(height: 14),

                      CFTextField(
                        controller: _confirm,
                        label: 'Confirm password',
                        hint: '••••••••',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscure: _obscureConfirm,
                        suffix: EyeToggle(obscure: _obscureConfirm, onTap: () => setState(() => _obscureConfirm = !_obscureConfirm)),
                        validator: (v) => v == _pass.text ? null : "Passwords don't match",
                      ),
                      const SizedBox(height: 14),

                      CFTextField(
                        controller: _phone,
                        label: 'Phone number',
                        hint: '0801 234 5678',
                        prefixIcon: Icons.phone_rounded,
                        keyboardType: TextInputType.phone,
                        validator: (v) => v!.replaceAll(RegExp(r'\D'), '').length >= 10 ? null : 'Enter a valid phone number',
                      ),
                      const SizedBox(height: 28),

                      TermsRow(accepted: _termsAccepted, onChanged: (v) => setState(() => _termsAccepted = v ?? false)),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),
            ),
            RegisterBottomBar(label: 'Create Account', loading: _loading, onTap: _submit, role: 'organizer'),
          ],
        ),
      ),
    );
  }
}
