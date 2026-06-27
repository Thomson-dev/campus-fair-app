import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/organizer_data_controller.dart';
import '../../core/colors.dart';
import 'create_edit_event_screen.dart';

class EventManageScreen extends StatelessWidget {
  final String eventId;
  const EventManageScreen({super.key, required this.eventId});

  OrganizerEvent? _findEvent(OrganizerDataController ctrl) {
    for (final e in ctrl.events) {
      if (e.id == eventId) return e;
    }
    return null;
  }

  void _showAddVendorSheet(BuildContext context, OrganizerDataController ctrl) {
    final codeCtrl = TextEditingController();
    bool loading = false;
    String? error;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(20))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                Text('Add Vendor to Event', style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text("Enter the vendor's booth code (e.g. MK-2091).", style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                TextField(
                  controller: codeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textPrimary, letterSpacing: 2),
                  decoration: InputDecoration(
                    hintText: 'MK-2091',
                    errorText: error,
                    filled: true,
                    fillColor: AppColors.surfaceAlt,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: loading ? null : () async {
                      final code = codeCtrl.text.trim();
                      if (code.isEmpty) { setSheetState(() => error = 'Enter a vendor code'); return; }
                      setSheetState(() { loading = true; error = null; });
                      try {
                        final vendor = await ctrl.addVendorByCode(eventId, code);
                        Navigator.pop(ctx);
                        Get.snackbar('', '',
                          titleText: Text('Vendor added', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          messageText: Text('${vendor.name} joined the event.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary)),
                          icon: const Icon(Icons.check_circle_rounded, color: AppColors.teal, size: 20),
                          backgroundColor: AppColors.surface, snackPosition: SnackPosition.TOP,
                          margin: const EdgeInsets.all(16), borderRadius: 12,
                        );
                      } catch (_) {
                        setSheetState(() { loading = false; error = 'No vendor found with that code'; });
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.purple, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                    child: loading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text('Add Vendor', style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<OrganizerDataController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
        title: Text('Manage Event', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ),
      body: Obx(() {
        final event = _findEvent(ctrl);
        if (event == null) return const SizedBox.shrink();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(child: Text(event.name, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
                    IconButton(
                      icon: Icon(Icons.edit_outlined, size: 18, color: AppColors.textMuted),
                      onPressed: () => Get.to(() => CreateEditEventScreen(existing: event)),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  Text('${event.dateLabel} · ${event.location}', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(children: [
              Text('VENDOR ROSTER (${event.vendors.length})', style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.8)),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _showAddVendorSheet(context, ctrl),
                icon: const Icon(Icons.add_rounded, size: 16, color: AppColors.purple),
                label: Text('Add Vendor', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.purple)),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              ),
            ]),
            const SizedBox(height: 10),
            if (event.vendors.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
                child: Text('No vendors added yet. Tap "Add Vendor" and enter their booth code.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted)),
              )
            else
              ...event.vendors.map((v) => _VendorRow(
                vendor: v,
                onRemove: () => ctrl.removeVendor(eventId, v.id),
              )),
          ],
        );
      }),
    );
  }
}

class _VendorRow extends StatelessWidget {
  final OrganizerEventVendor vendor;
  final VoidCallback onRemove;
  const _VendorRow({required this.vendor, required this.onRemove});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
    child: Row(children: [
      Container(
        width: 38, height: 38,
        decoration: BoxDecoration(color: AppColors.purple.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
        child: const Icon(Icons.storefront_rounded, color: AppColors.purple, size: 18),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(vendor.name, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            Text('${vendor.category} · ${vendor.code}', style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
          ],
        ),
      ),
      IconButton(
        icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.red),
        onPressed: onRemove,
      ),
    ]),
  );
}
