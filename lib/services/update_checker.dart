import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/colors.dart';
import 'api_service.dart';

// Compares dot-separated version strings, e.g. "1.2.0" vs "1.10.0".
bool _isNewer(String latest, String current) {
  final l = latest.split('.').map((p) => int.tryParse(p) ?? 0).toList();
  final c = current.split('.').map((p) => int.tryParse(p) ?? 0).toList();
  for (var i = 0; i < l.length || i < c.length; i++) {
    final lv = i < l.length ? l[i] : 0;
    final cv = i < c.length ? c[i] : 0;
    if (lv != cv) return lv > cv;
  }
  return false;
}

Future<void> checkForUpdate() async {
  try {
    final res = await Get.find<ApiService>().get('/app/version');
    final latest = res['latestVersion'] as String? ?? '';
    final apkUrl = res['apkUrl'] as String? ?? '';
    final notes  = res['releaseNotes'] as String? ?? '';
    if (latest.isEmpty || apkUrl.isEmpty) return;

    final info = await PackageInfo.fromPlatform();
    if (!_isNewer(latest, info.version)) return;

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Update available', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
        content: Text(
          notes.isNotEmpty ? notes : 'A new version of Campus Fair ($latest) is available.',
          style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text('Later', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              launchUrl(Uri.parse(apkUrl), mode: LaunchMode.externalApplication);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.orange, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: Text('Update Now', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      barrierDismissible: true,
    );
  } catch (_) {
    // Silent — update checks should never block or interrupt normal app use.
  }
}
