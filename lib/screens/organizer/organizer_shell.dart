import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/auth_controller.dart';
import '../../core/colors.dart';
import '../auth/role_select_screen.dart';
import 'organizer_events_screen.dart';

class OrganizerShell extends StatelessWidget {
  const OrganizerShell({super.key});

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Log out?', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        content: Text('You\'ll need to log back in to manage your events.', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary)),
        actions: [
          TextButton(onPressed: Get.back, child: Text('Cancel', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textMuted))),
          TextButton(
            onPressed: () {
              Get.find<AuthController>().logout();
              Get.offAll(() => const RoleSelectScreen());
            },
            child: Text('Log Out', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.red, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My Events', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            Text(auth.name.value, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
          ],
        )),
        actions: [
          IconButton(
            icon: Icon(Icons.logout_rounded, color: AppColors.textSecondary, size: 20),
            onPressed: () => _confirmSignOut(context),
          ),
        ],
      ),
      body: const OrganizerEventsScreen(),
    );
  }
}
