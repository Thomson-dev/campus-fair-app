import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../core/colors.dart';
import '../../widgets/cf_widgets.dart';
import '../student/student_shell.dart';
import '../vendor/vendor_shell.dart';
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
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _auth = Get.find<AuthController>();
  bool _obscure = true;

  Color get _roleColor => switch (widget.role) {
    'vendor' => AppColors.orange,
    'organizer' => AppColors.purple,
    _ => AppColors.teal,
  };

  String get _roleLabel => switch (widget.role) {
    'vendor' => 'Vendor',
    'organizer' => 'Organizer',
    _ => 'Student',
  };

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await _auth.login(emailVal: _email.text, password: _pass.text, roleVal: widget.role);
    final dest = widget.role == 'vendor' ? const VendorShell() : const StudentShell();
    Get.offAll(() => dest);
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _roleColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _roleColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(_roleLabel, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: _roleColor)),
                ),
                const SizedBox(height: 20),
                Text('Welcome back', style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 6),
                Text('Sign in to your Campus Fair account.', style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 36),
                CFTextField(
                  controller: _email,
                  hint: 'you@university.edu',
                  label: 'Email address',
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => v!.contains('@') ? null : 'Enter a valid email',
                ),
                const SizedBox(height: 14),
                CFTextField(
                  controller: _pass,
                  hint: '••••••••',
                  label: 'Password',
                  prefixIcon: Icons.lock_outline_rounded,
                  obscure: _obscure,
                  suffix: GestureDetector(
                    onTap: () => setState(() => _obscure = !_obscure),
                    child: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18, color: AppColors.textMuted),
                  ),
                  validator: (v) => v!.length >= 6 ? null : 'Min 6 characters',
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text('Forgot password?', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.orange, fontWeight: FontWeight.w500)),
                ),
                const SizedBox(height: 28),
                // Reactive loading button
                Obx(() => SizedBox(
                  width: double.infinity,
                  child: CFButton(label: 'Sign In', onTap: _submit, loading: _auth.isLoading.value),
                )),
                const SizedBox(height: 20),
                if (widget.role == 'student') ...[
                  Row(children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('or', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted)),
                    ),
                    const Expanded(child: Divider()),
                  ]),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: CFButton(label: 'Continue with Google', onTap: _submit, outlined: true, icon: Icons.g_mobiledata_rounded, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 20),
                ],
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    final screen = switch (widget.role) {
                      'vendor' => const VendorRegisterScreen(),
                      'organizer' => const OrganizerRegisterScreen(),
                      _ => const StudentRegisterScreen(),
                    };
                    Get.to(() => screen);
                  },
                  child: Center(
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMuted),
                        children: [
                          const TextSpan(text: "Don't have an account? "),
                          TextSpan(text: 'Register', style: GoogleFonts.poppins(fontSize: 13, color: _roleColor, fontWeight: FontWeight.w600)),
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
    );
  }
}
