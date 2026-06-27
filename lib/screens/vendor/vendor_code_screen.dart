import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../controllers/vendor_data_controller.dart';
import '../../core/colors.dart';

class VendorCodeScreen extends StatefulWidget {
  const VendorCodeScreen({super.key});

  @override
  State<VendorCodeScreen> createState() => _VendorCodeScreenState();
}

class _VendorCodeScreenState extends State<VendorCodeScreen> {
  final _cardKey = GlobalKey();
  bool _downloading = false;

  Future<void> _downloadCard() async {
    setState(() => _downloading = true);
    try {
      final boundary = _cardKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final dir = await getTemporaryDirectory();
      final ctrl = Get.find<VendorDataController>();
      final file = File('${dir.path}/vendor-code-${ctrl.vendorCode.value}.png');
      await file.writeAsBytes(bytes!.buffer.asUint8List());
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path)],
        text: 'My Campus Fair vendor code: ${ctrl.vendorCode.value}',
      ));
    } catch (e) {
      Get.snackbar('Could not create card', e.toString(),
        snackPosition: SnackPosition.TOP, backgroundColor: AppColors.surface,
        colorText: AppColors.textPrimary, margin: const EdgeInsets.all(16), borderRadius: 12,
        icon: const Icon(Icons.error_outline_rounded, color: AppColors.red),
      );
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<VendorDataController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: Get.back,
        ),
        title: Text('Vendor Code', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        children: [
          // ── Code card ─────────────────────────────────────────────
          RepaintBoundary(
            key: _cardKey,
            child: Obx(() {
              final code = ctrl.vendorCode.value;
              final name = ctrl.profileName.value;
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Text(name, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.75))),
                    const SizedBox(height: 14),
                    Text(
                      code.isEmpty ? '——' : code,
                      style: GoogleFonts.plusJakartaSans(fontSize: 48, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 6, height: 1),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
                      child: Text('Your Vendor Code', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white.withValues(alpha: 0.85), letterSpacing: 0.5)),
                    ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 20),

          // ── Action buttons ────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _ActionBtn(
                  icon: Icons.copy_rounded,
                  label: 'Copy Code',
                  onTap: () {
                    final code = ctrl.vendorCode.value;
                    Clipboard.setData(ClipboardData(text: code));
                    Get.snackbar('', '',
                      titleText: Text('Copied!', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      messageText: Text('$code copied to clipboard', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                      icon: const Icon(Icons.check_circle_rounded, color: AppColors.teal, size: 20),
                      snackPosition: SnackPosition.TOP,
                      backgroundColor: AppColors.surface,
                      margin: const EdgeInsets.all(16),
                      borderRadius: 12,
                      duration: const Duration(seconds: 2),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionBtn(
                  icon: Icons.download_rounded,
                  label: 'Download Card',
                  loading: _downloading,
                  onTap: _downloading ? null : _downloadCard,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ── How it works ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(color: AppColors.orange.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.orange),
                    ),
                    const SizedBox(width: 10),
                    Text('How it works', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  ],
                ),
                const SizedBox(height: 14),
                _Step('1', 'Display your code at your booth during the trade fair.'),
                const SizedBox(height: 10),
                _Step('2', 'Students open Campus Fair, tap the orange button, and type your code.'),
                const SizedBox(height: 10),
                _Step('3', 'Your business is saved to their profile — they can order anytime.'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Booth tip ─────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.teal.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.teal.withValues(alpha: 0.2)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.tips_and_updates_rounded, size: 16, color: AppColors.teal),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Print and laminate your code card — place it on your booth table so students can save without asking.',
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.teal, height: 1.55),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  const _ActionBtn({required this.icon, required this.label, required this.onTap, this.loading = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.orange))
              : Icon(icon, size: 20, color: AppColors.orange),
          const SizedBox(height: 6),
          Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
        ],
      ),
    ),
  );
}

class _Step extends StatelessWidget {
  final String num;
  final String text;
  const _Step(this.num, this.text);

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 22, height: 22,
        decoration: BoxDecoration(color: AppColors.orange.withValues(alpha: 0.12), shape: BoxShape.circle),
        child: Center(child: Text(num, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.orange))),
      ),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary, height: 1.55))),
    ],
  );
}
