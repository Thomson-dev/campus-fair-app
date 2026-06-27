import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/student_data_controller.dart';
import '../../core/colors.dart';
import '../../data/mock_data.dart';
import '../../services/notification_service.dart';
import '../../widgets/cf_widgets.dart';
import 'announcement_detail_screen.dart';
import 'home_tab.dart';
import 'explore_tab.dart';
import 'saved_tab.dart';
import 'orders_tab.dart';

class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int _index = 0;
  Worker? _announcementWorker;
  Worker? _exploreCategoryWorker;

  static const _tabs = [HomeTab(), ExploreTab(), SavedTab(), OrdersTab()];

  void _showCodeEntry() => showCodeEntrySheet(context);

  void _openAnnouncement(Map<String, String> data) {
    Get.to(() => AnnouncementDetailScreen(
      announcement: Announcement.fromJson({
        'id': data['announcementId'],
        'text': data['text'],
        'imageUrl': (data['imageUrl']?.isEmpty ?? true) ? null : data['imageUrl'],
        'createdAt': data['createdAt'],
      }),
      vendorId: data['vendorId'] ?? '',
      vendorName: data['vendorName'] ?? 'Vendor',
    ));
  }

  @override
  void initState() {
    super.initState();

    final studentCtrl = Get.find<StudentDataController>();
    _exploreCategoryWorker = ever<String?>(studentCtrl.pendingExploreCategory, (cat) {
      if (cat == null) return;
      setState(() => _index = 1);
    });

    // NotificationService is registered via Get.putAsync — it may not have
    // finished initialising yet (permission prompt + token registration are
    // awaited steps), so don't crash if it isn't ready.
    if (!Get.isRegistered<NotificationService>()) return;
    final notif = Get.find<NotificationService>();
    _announcementWorker = ever<Map<String, String>?>(notif.pendingAnnouncement, (data) {
      if (data == null) return;
      notif.pendingAnnouncement.value = null;
      _openAnnouncement(data);
    });
    // Cold start: the notification may have already been consumed into
    // pendingAnnouncement before this widget existed to react via `ever`.
    final initial = notif.pendingAnnouncement.value;
    if (initial != null) {
      notif.pendingAnnouncement.value = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => _openAnnouncement(initial));
    }
  }

  @override
  void dispose() {
    _announcementWorker?.dispose();
    _exploreCategoryWorker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // subscribe to theme InheritedWidget — forces rebuild on dark/light toggle
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: _BottomBar(
        index: _index,
        onTap: (i) => setState(() => _index = i),
        onCode: _showCodeEntry,
      ),
    );
  }
}

// ─── Bottom Bar ───────────────────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  final int index;
  final void Function(int) onTap;
  final VoidCallback onCode;

  const _BottomBar({required this.index, required this.onTap, required this.onCode});

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      padding: EdgeInsets.only(bottom: bottomPad),
      height: 76 + bottomPad,
      child: Row(
        children: [
          _NavItem(icon: Icons.home_rounded,         outline: Icons.home_outlined,          label: 'Home',    active: index == 0, onTap: () => onTap(0)),
          _NavItem(icon: Icons.explore_rounded,      outline: Icons.explore_outlined,       label: 'Explore', active: index == 1, onTap: () => onTap(1)),
          _CodeItem(onTap: onCode),
          _NavItem(icon: Icons.bookmark_rounded,     outline: Icons.bookmark_border_rounded, label: 'Saved',  active: index == 2, onTap: () => onTap(2)),
          _NavItem(icon: Icons.receipt_long_rounded, outline: Icons.receipt_long_outlined,  label: 'Orders',  active: index == 3, onTap: () => onTap(3)),
        ],
      ),
    );
  }
}

class _CodeItem extends StatelessWidget {
  final VoidCallback onTap;
  const _CodeItem({required this.onTap});

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.orange,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.dialpad_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(height: 3),
          Text(
            'Code',
            style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.orange),
          ),
        ],
      ),
    ),
  );
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData outline;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.outline,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              active ? icon : outline,
              size: 24,
              color: active ? AppColors.orange : AppColors.textMuted,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                color: active ? AppColors.orange : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Code Entry Sheet ─────────────────────────────────────────────────────────

void showCodeEntrySheet(BuildContext context) {
  HapticFeedback.mediumImpact();
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (_) => const CodeEntrySheet(),
  );
}

class CodeEntrySheet extends StatefulWidget {
  const CodeEntrySheet({super.key});

  @override
  State<CodeEntrySheet> createState() => _CodeEntrySheetState();
}

class _CodeEntrySheetState extends State<CodeEntrySheet> {
  final _ctrl = TextEditingController();
  bool _error   = false;
  bool _loading = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _ctrl.text.trim().toUpperCase();
    if (code.length < 4) { setState(() => _error = true); return; }
    setState(() => _loading = true);
    try {
      final synced = await Get.find<StudentDataController>().saveByCodeOrQueue(code);
      Get.back();
      HapticFeedback.lightImpact();
      Get.snackbar('', '',
        titleText: Text(synced ? 'Vendor Saved!' : 'Saved offline', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
        messageText: Text(
          synced ? '$code added to your Saved tab.' : "$code will sync to your Saved tab once you're back online.",
          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary),
        ),
        icon: Icon(synced ? Icons.bookmark_added_rounded : Icons.cloud_off_rounded, color: synced ? AppColors.teal : AppColors.amber, size: 22),
        backgroundColor: AppColors.surface,
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(16),
        borderRadius: 14,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      setState(() { _error = true; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(24, 20, 24, 32 + bottom),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 24),
          // Icon
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: AppColors.orange,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.dialpad_rounded, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 18),
          Text(
            'Enter Vendor Code',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Find the code on the vendor's booth table card",
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          // Code field
          TextField(
            controller: _ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            textAlign: TextAlign.center,
            maxLength: 7,
            onChanged: (_) => setState(() => _error = false),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              letterSpacing: 10,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: 'MK–2091',
              hintStyle: GoogleFonts.plusJakartaSans(
                fontSize: 26,
                fontWeight: FontWeight.w300,
                letterSpacing: 8,
                color: AppColors.textMuted,
              ),
              filled: true,
              fillColor: AppColors.surfaceAlt,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: _error ? AppColors.red : AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.orange, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.red),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.red, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              errorText: _error ? 'Enter a valid vendor code' : null,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: CFButton(
              label: 'Save Vendor',
              onTap: _loading ? null : _submit,
              loading: _loading,
              icon: Icons.bookmark_add_rounded,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Codes are 6–7 characters · printed on the booth table card',
            style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted, height: 1.4),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
