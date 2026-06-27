import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../core/colors.dart';
import '../../widgets/cf_widgets.dart';
import '../student/student_shell.dart';
import 'auth_widgets.dart';

// ─── Nigerian universities ────────────────────────────────────────────────────

const _universities = [
  'University of Lagos (UNILAG)',
  'University of Ibadan (UI)',
  'University of Nigeria, Nsukka (UNN)',
  'Obafemi Awolowo University (OAU)',
  'Ahmadu Bello University (ABU)',
  'University of Benin (UNIBEN)',
  'University of Port Harcourt (UNIPORT)',
  'University of Abuja',
  'University of Ilorin (UNILORIN)',
  'University of Jos',
  'University of Calabar (UNICAL)',
  'University of Maiduguri (UNIMAID)',
  'Nnamdi Azikiwe University (NAU)',
  'University of Agriculture, Abeokuta (FUNAAB)',
  'Federal University of Technology, Akure (FUTA)',
  'Federal University of Technology, Minna',
  'Federal University of Technology, Owerri (FUTO)',
  'Federal University, Oye-Ekiti (FUOYE)',
  'Federal University, Kashere',
  'Federal University, Lokoja',
  'Federal University, Dutse',
  'Federal University, Birnin Kebbi',
  'Federal University, Lafia',
  'Federal University, Wukari',
  'Lagos State University (LASU)',
  'Rivers State University',
  'Enugu State University of Science and Technology (ESUT)',
  'Imo State University',
  'Delta State University',
  'Anambra State University',
  'Kwara State University',
  'Ekiti State University',
  'Osun State University',
  'Ogun State University',
  'Kano University of Science and Technology',
  'Adekunle Ajasin University',
  'Ambrose Alli University',
  'Covenant University',
  'Babcock University',
  'Pan-Atlantic University',
  "Redeemer's University",
  'Landmark University',
  'Bowen University',
  'American University of Nigeria',
  'Afe Babalola University (ABUAD)',
  'Lead City University',
  'Caleb University',
  'Benson Idahosa University',
  'Crawford University',
  'Mountain Top University',
  'Elizade University',
  'Joseph Ayo Babalola University',
  'Hallmark University',
  'Southwestern University',
  'Adeleke University',
  'Augustine University',
  'Ajayi Crowther University',
  'Salem University',
  'Madonna University',
  'Veritas University',
  'Godfrey Okoye University',
  'Western Delta University',
  'Fountain University',
  'Tansian University',
  'Wellspring University',
  'Paul University',
  'Achievers University',
  'Al-Hikmah University',
];

class StudentRegisterScreen extends StatefulWidget {
  const StudentRegisterScreen({super.key});

  @override
  State<StudentRegisterScreen> createState() => _StudentRegisterScreenState();
}

class _StudentRegisterScreenState extends State<StudentRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _auth = Get.find<AuthController>();

  final _firstName = TextEditingController();
  final _lastName  = TextEditingController();
  final _email     = TextEditingController();
  final _pass      = TextEditingController();
  final _confirm   = TextEditingController();

  String? _university;
  bool _obscurePass    = true;
  bool _obscureConfirm = true;
  bool _termsAccepted  = false;
  bool _loading        = false;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String get _fullName => '${_firstName.text.trim()} ${_lastName.text.trim()}'.trim();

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

  // ── University bottom sheet ───────────────────────────────────────────────

  void _pickUniversity() {
    final searchCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final query = searchCtrl.text.toLowerCase();
          final filtered = _universities.where((u) => u.toLowerCase().contains(query)).toList();
          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Container(margin: const EdgeInsets.only(top: 12, bottom: 4), width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2))),
                Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 12), child: Text('Select University', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: TextField(
                    controller: searchCtrl,
                    autofocus: true,
                    onChanged: (_) => setSheet(() {}),
                    style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search university…',
                      hintStyle: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted),
                      prefixIcon: Icon(Icons.search_rounded, size: 18, color: AppColors.textMuted),
                      filled: true,
                      fillColor: AppColors.surfaceAlt,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                Divider(height: 1, color: AppColors.border),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 32),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => Divider(height: 1, color: AppColors.border, indent: 16, endIndent: 16),
                    itemBuilder: (_, i) => ListTile(
                      dense: true,
                      title: Text(filtered[i], style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textPrimary)),
                      trailing: filtered[i] == _university ? const Icon(Icons.check_rounded, size: 18, color: AppColors.teal) : null,
                      onTap: () { setState(() => _university = filtered[i]); Navigator.pop(context); },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Submit ────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_university == null) { _snack('Pick a university', 'Please select your institution.', icon: Icons.school_rounded, iconColor: AppColors.teal); return; }
    if (!_termsAccepted) { _snack('Terms required', 'Please accept the terms to continue.'); return; }
    setState(() => _loading = true);
    try {
      await _auth.registerStudent(
        nameVal: _fullName,
        emailVal: _email.text.trim(),
        password: _pass.text,
        university: _university!,
      );
      Get.offAll(() => const StudentShell());
    } catch (e) {
      _snack('Registration Failed', e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _googleSignIn() async {
    setState(() => _loading = true);
    try {
      final ok = await _auth.googleSignIn();
      if (ok) Get.offAll(() => const StudentShell());
    } catch (e) {
      _snack('Google Sign-In Failed', e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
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
                      // ── Header ───────────────────────────────────────────
                      Text("Let's get started", style: GoogleFonts.plusJakartaSans(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary, letterSpacing: -0.5)),
                      const SizedBox(height: 8),
                      Text("We just need a bit more information.\nEnter your details to get started.", style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.55)),
                      const SizedBox(height: 28),

                      // ── Email ─────────────────────────────────────────────
                      _Label('Email address'),
                      const SizedBox(height: 6),
                      CFTextField(controller: _email, hint: 'example@email.com', prefixIcon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress, validator: (v) => v!.contains('@') ? null : 'Enter a valid email'),
                      const SizedBox(height: 18),

                      // ── First + Last name ─────────────────────────────────
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _Label('First name'),
                                const SizedBox(height: 6),
                                CFTextField(
                                  controller: _firstName,
                                  hint: 'e.g John',
                                  validator: (v) => v!.trim().isNotEmpty ? null : 'Required',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _Label('Last name'),
                                const SizedBox(height: 6),
                                CFTextField(
                                  controller: _lastName,
                                  hint: 'e.g Doe',
                                  validator: (v) => v!.trim().isNotEmpty ? null : 'Required',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // ── University ────────────────────────────────────────
                      _Label('University'),
                      const SizedBox(height: 6),
                      GestureDetector(
                        onTap: _pickUniversity,
                        child: Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceAlt,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _university != null ? AppColors.teal : AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.school_rounded, size: 18, color: _university != null ? AppColors.teal : AppColors.textMuted),
                              const SizedBox(width: 10),
                              Expanded(child: Text(_university ?? 'Select university', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: _university != null ? AppColors.textPrimary : AppColors.textMuted))),
                              Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: AppColors.textMuted),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // ── Password ──────────────────────────────────────────
                      _Label('Password'),
                      const SizedBox(height: 6),
                      CFTextField(controller: _pass, hint: '••••••••', prefixIcon: Icons.lock_outline_rounded, obscure: _obscurePass, suffix: EyeToggle(obscure: _obscurePass, onTap: () => setState(() => _obscurePass = !_obscurePass)), validator: (v) => v!.length >= 6 ? null : 'Min 6 characters'),
                      const SizedBox(height: 18),

                      _Label('Confirm password'),
                      const SizedBox(height: 6),
                      CFTextField(controller: _confirm, hint: '••••••••', prefixIcon: Icons.lock_outline_rounded, obscure: _obscureConfirm, suffix: EyeToggle(obscure: _obscureConfirm, onTap: () => setState(() => _obscureConfirm = !_obscureConfirm)), validator: (v) => v == _pass.text ? null : "Passwords don't match"),
                      const SizedBox(height: 18),

                      // ── Google ────────────────────────────────────────────
                      Row(children: [
                        const Expanded(child: Divider()),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('or sign up with', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted))),
                        const Expanded(child: Divider()),
                      ]),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: CFButton(label: 'Continue with Google', onTap: _loading ? null : _googleSignIn, outlined: true, icon: Icons.g_mobiledata_rounded, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 24),

                      // ── Terms ─────────────────────────────────────────────
                      TermsRow(accepted: _termsAccepted, onChanged: (v) => setState(() => _termsAccepted = v ?? false)),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            RegisterBottomBar(label: 'Create Account', loading: _loading, onTap: _submit, role: 'student'),
          ],
        ),
      ),
    );
  }
}

// ─── Local helpers ────────────────────────────────────────────────────────────

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
      const SizedBox(width: 3),
      const Text('*', style: TextStyle(color: AppColors.orange, fontSize: 13, fontWeight: FontWeight.w600)),
    ],
  );
}

