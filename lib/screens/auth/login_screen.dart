import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../core/colors.dart';
import '../../widgets/cf_widgets.dart';
import '../organizer/organizer_shell.dart';
import '../student/student_shell.dart';
import '../vendor/vendor_shell.dart';
import 'auth_widgets.dart';
import 'organizer_register_screen.dart';
import 'student_register_screen.dart';
import 'vendor_register_screen.dart';

class LoginScreen extends StatefulWidget {
  final String role;
  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email   = TextEditingController();
  final _pass    = TextEditingController();
  final _auth    = Get.find<AuthController>();
  bool _obscure  = true;

  Color get _roleColor => switch (widget.role) {
    'vendor'    => AppColors.orange,
    'organizer' => AppColors.purple,
    _           => AppColors.teal,
  };

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    try {
      await _auth.login(
        emailVal: _email.text.trim(),
        password: _pass.text,
        roleVal: widget.role,
      );
      final dest = switch (widget.role) {
        'vendor'    => const VendorShell(),
        'organizer' => const OrganizerShell(),
        _           => const StudentShell(),
      };
      Get.offAll(() => dest);
    } catch (e) {
      _snack('Sign In Failed', e.toString(), icon: Icons.error_outline_rounded, iconColor: AppColors.red);
    }
  }

  Future<void> _googleSignIn() async {
    try {
      final ok = await _auth.googleSignIn();
      if (ok) Get.offAll(() => const StudentShell());
    } catch (e) {
      _snack('Google Sign-In Failed', e.toString(), icon: Icons.error_outline_rounded, iconColor: AppColors.red);
    }
  }

  Future<void> _forgotPassword() async {
    if (_email.text.trim().isEmpty) {
      _snack('Enter your email first', 'Type your email above, then tap Forgot password.');
      return;
    }
    try {
      await _auth.sendPasswordReset(_email.text.trim());
      _snack('Reset email sent', 'Check your inbox for a password reset link.',
          icon: Icons.mark_email_read_outlined, iconColor: AppColors.teal);
    } catch (e) {
      _snack('Failed', e.toString(), icon: Icons.error_outline_rounded, iconColor: AppColors.red);
    }
  }

  void _snack(String title, String msg, {IconData icon = Icons.info_rounded, Color iconColor = AppColors.orange}) {
    Get.snackbar('', '',
      titleText: Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      messageText: Text(msg, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
      icon: Icon(icon, color: iconColor, size: 20),
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.surface,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: Get.back,
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),

                      // ── Heading ──────────────────────────────────────────
                      Text('Welcome back', style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.5)),
                      const SizedBox(height: 8),
                      Text('Sign in to your Campus Fair account.', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.55)),
                      const SizedBox(height: 32),

                      // ── Email ────────────────────────────────────────────
                      _Label('Email address'),
                      const SizedBox(height: 6),
                      CFTextField(
                        controller: _email,
                        hint: 'you@university.edu',
                        prefixIcon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) => v!.contains('@') ? null : 'Enter a valid email',
                      ),
                      const SizedBox(height: 18),

                      // ── Password ─────────────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _Label('Password'),
                          GestureDetector(
                            onTap: _forgotPassword,
                            child: Text('Forgot password?', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: _roleColor, fontWeight: FontWeight.w500)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      CFTextField(
                        controller: _pass,
                        hint: '••••••••',
                        prefixIcon: Icons.lock_outline_rounded,
                        obscure: _obscure,
                        suffix: EyeToggle(obscure: _obscure, onTap: () => setState(() => _obscure = !_obscure)),
                        validator: (v) => v!.length >= 6 ? null : 'Min 6 characters',
                      ),
                      const SizedBox(height: 32),

                      // ── Sign In button ───────────────────────────────────
                      Obx(() => SizedBox(
                        width: double.infinity,
                        child: CFButton(
                          label: 'Sign In',
                          onTap: _submit,
                          loading: _auth.isLoading.value,
                          color: _roleColor,
                        ),
                      )),

                      // ── Google (student only) ────────────────────────────
                      if (widget.role == 'student') ...[
                        const SizedBox(height: 20),
                        Row(children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text('or', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted)),
                          ),
                          const Expanded(child: Divider()),
                        ]),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: CFButton(
                            label: 'Continue with Google',
                            onTap: _googleSignIn,
                            outlined: true,
                            iconWidget: Image.asset('assets/google.png', width: 20, height: 20),
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],

                      const SizedBox(height: 28),

                      // ── Register link ────────────────────────────────────
                      GestureDetector(
                        onTap: () {
                          final screen = switch (widget.role) {
                            'vendor'    => const VendorRegisterScreen(),
                            'organizer' => const OrganizerRegisterScreen(),
                            _           => const StudentRegisterScreen(),
                          };
                          Get.to(() => screen);
                        },
                        child: Center(
                          child: RichText(
                            text: TextSpan(
                              style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted),
                              children: [
                                const TextSpan(text: "Don't have an account? "),
                                TextSpan(text: 'Register', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: _roleColor, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Local helpers (mirrors student_register_screen pattern) ──────────────────

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
  );
}

