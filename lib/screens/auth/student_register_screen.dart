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
  // Federal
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
  // State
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
  // Private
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

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  String? _university;
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _termsAccepted = false;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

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
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 4),
                  width: 36, height: 4,
                  decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Text('Select University', style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: TextField(
                    controller: searchCtrl,
                    autofocus: true,
                    onChanged: (_) => setSheet(() {}),
                    style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search university…',
                      hintStyle: GoogleFonts.poppins(fontSize: 13, color: AppColors.textMuted),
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
                      title: Text(filtered[i], style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textPrimary)),
                      trailing: filtered[i] == _university
                          ? const Icon(Icons.check_rounded, size: 18, color: AppColors.teal)
                          : null,
                      onTap: () {
                        setState(() => _university = filtered[i]);
                        Navigator.pop(context);
                      },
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

  void _snack(String title, String msg, {Color iconColor = AppColors.orange, IconData icon = Icons.info_rounded}) {
    Get.snackbar('', '',
      titleText: Text(title, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      messageText: Text(msg, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
      icon: Icon(icon, color: iconColor, size: 20),
      snackPosition: SnackPosition.TOP,
      backgroundColor: AppColors.surface,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_university == null) {
      _snack('Pick a university', 'Please select your institution.', icon: Icons.school_rounded, iconColor: AppColors.teal);
      return;
    }
    if (!_termsAccepted) {
      _snack('Terms required', 'Please accept the terms to continue.');
      return;
    }
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    _auth.role.value = 'student';
    _auth.name.value = _name.text.trim();
    _auth.email.value = _email.text.trim();
    Get.offAll(() => const StudentShell());
  }

  Future<void> _googleSignIn() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    _auth.role.value = 'student';
    _auth.name.value = 'Google User';
    _auth.email.value = 'user@gmail.com';
    Get.offAll(() => const StudentShell());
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
                      const SizedBox(height: 4),
                      RoleBadge('Student', AppColors.teal),
                      const SizedBox(height: 20),
                      Text('Create your account', style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.textPrimary, letterSpacing: -0.3)),
                      const SizedBox(height: 6),
                      Text('Discover vendors at the next campus fair.', style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
                      const SizedBox(height: 32),

                      CFTextField(controller: _name, label: 'Full name', hint: 'Adaeze Okonkwo', prefixIcon: Icons.person_outline_rounded, validator: (v) => v!.trim().length >= 2 ? null : 'Enter your full name'),
                      const SizedBox(height: 14),

                      // University picker
                      GestureDetector(
                        onTap: _pickUniversity,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceAlt,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _university != null ? AppColors.teal : AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.school_rounded, size: 18, color: _university != null ? AppColors.teal : AppColors.textMuted),
                              const SizedBox(width: 12),
                              Expanded(child: Text(_university ?? 'Select university', style: GoogleFonts.poppins(fontSize: 13, color: _university != null ? AppColors.textPrimary : AppColors.textMuted))),
                              Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: AppColors.textMuted),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      CFTextField(controller: _email, label: 'Email address', hint: 'you@university.edu', prefixIcon: Icons.mail_outline_rounded, keyboardType: TextInputType.emailAddress, validator: (v) => v!.contains('@') ? null : 'Enter a valid email'),
                      const SizedBox(height: 14),

                      CFTextField(controller: _pass, label: 'Password', hint: '••••••••', prefixIcon: Icons.lock_outline_rounded, obscure: _obscurePass, suffix: EyeToggle(obscure: _obscurePass, onTap: () => setState(() => _obscurePass = !_obscurePass)), validator: (v) => v!.length >= 6 ? null : 'Min 6 characters'),
                      const SizedBox(height: 14),

                      CFTextField(controller: _confirm, label: 'Confirm password', hint: '••••••••', prefixIcon: Icons.lock_outline_rounded, obscure: _obscureConfirm, suffix: EyeToggle(obscure: _obscureConfirm, onTap: () => setState(() => _obscureConfirm = !_obscureConfirm)), validator: (v) => v == _pass.text ? null : "Passwords don't match"),
                      const SizedBox(height: 24),

                      // Google alternative
                      Row(children: [
                        const Expanded(child: Divider()),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('or', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textMuted))),
                        const Expanded(child: Divider()),
                      ]),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: CFButton(label: 'Continue with Google', onTap: _loading ? null : _googleSignIn, outlined: true, icon: Icons.g_mobiledata_rounded, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 24),

                      TermsRow(accepted: _termsAccepted, onChanged: (v) => setState(() => _termsAccepted = v ?? false)),
                      const SizedBox(height: 28),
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
