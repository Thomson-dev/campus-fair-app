import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/auth_controller.dart';
import '../core/colors.dart';
import '../services/update_checker.dart';
import 'auth/role_select_screen.dart';
import 'organizer/organizer_shell.dart';
import 'student/student_shell.dart';
import 'vendor/vendor_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _fade;
  late Animation<double> _taglineFade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
    _scale = Tween(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.6, curve: Curves.elasticOut)));
    _fade = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.4, 0.75, curve: Curves.easeOut)));
    _taglineFade = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.65, 1.0, curve: Curves.easeOut)));
    _ctrl.forward();
    
    // Remove native splash after a brief delay
    Future.delayed(const Duration(milliseconds: 500), () {
      FlutterNativeSplash.remove();
    });
    
    Future.delayed(const Duration(milliseconds: 3000), () async {
      final auth = Get.find<AuthController>();
      await auth.sessionReady;
      _navigate(auth);
      checkForUpdate();
    });
  }

  void _navigate(AuthController auth) {
    if (!auth.isLoggedIn) {
      Get.off(() => const RoleSelectScreen());
      return;
    }
    final dest = switch (auth.role.value) {
      'vendor'    => const VendorShell(),
      'organizer' => const OrganizerShell(),
      _           => const StudentShell(),
    };
    Get.off(() => dest);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.scale(
                scale: _scale.value,
                child: Container(
                  width: 88, height: 88,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    color: AppColors.orange,
                  ),
                  child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 44),
                ),
              ),
              const SizedBox(height: 28),
              Opacity(
                opacity: _fade.value,
                child: Text('Campus Fair', style: GoogleFonts.plusJakartaSans(fontSize: 30, fontWeight: FontWeight.w600, color: AppColors.textPrimary, letterSpacing: -0.5)),
              ),
              const SizedBox(height: 8),
              Opacity(
                opacity: _taglineFade.value,
                child: Text('Discover · Save · Order', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted, letterSpacing: 1.5)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
