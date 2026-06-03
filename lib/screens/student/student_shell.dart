import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/colors.dart';
import '../../widgets/cf_widgets.dart';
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

  static const _tabs = [HomeTab(), ExploreTab(), SavedTab(), OrdersTab()];

  void _showCodeEntry() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _CodeEntrySheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context); // subscribe to theme InheritedWidget — forces rebuild on dark/light toggle
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _index, children: _tabs),
      floatingActionButton: _CodeFab(onTap: _showCodeEntry),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: _BottomBar(
        index: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

// ─── Center FAB ───────────────────────────────────────────────────────────────

class _CodeFab extends StatelessWidget {
  final VoidCallback onTap;
  const _CodeFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 62,
        height: 62,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.orange, Color(0xFFD94040)],
          ),
          shape: BoxShape.circle,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.dialpad_rounded, color: Colors.white, size: 24),
            const SizedBox(height: 2),
            Text(
              'Code',
              style: GoogleFonts.poppins(
                fontSize: 8,
                color: Colors.white.withValues(alpha: 0.9),
                fontWeight: FontWeight.w500,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Bottom Bar ───────────────────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  final int index;
  final void Function(int) onTap;

  const _BottomBar({required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: AppColors.surface,
      elevation: 0,
      notchMargin: 10,
      shape: const CircularNotchedRectangle(),
      padding: EdgeInsets.zero,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        height: 60,
        child: Row(
          children: [
            _NavItem(icon: Icons.home_rounded, outline: Icons.home_outlined, label: 'Home', active: index == 0, onTap: () => onTap(0)),
            _NavItem(icon: Icons.explore_rounded, outline: Icons.explore_outlined, label: 'Explore', active: index == 1, onTap: () => onTap(1)),
            const Spacer(),
            _NavItem(icon: Icons.bookmark_rounded, outline: Icons.bookmark_border_rounded, label: 'Saved', active: index == 2, onTap: () => onTap(2)),
            _NavItem(icon: Icons.receipt_long_rounded, outline: Icons.receipt_long_outlined, label: 'Orders', active: index == 3, onTap: () => onTap(3)),
          ],
        ),
      ),
    );
  }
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
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: active ? AppColors.orange.withValues(alpha: 0.12) : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                active ? icon : outline,
                size: 22,
                color: active ? AppColors.orange : AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(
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

class _CodeEntrySheet extends StatefulWidget {
  const _CodeEntrySheet();

  @override
  State<_CodeEntrySheet> createState() => _CodeEntrySheetState();
}

class _CodeEntrySheetState extends State<_CodeEntrySheet> {
  final _ctrl = TextEditingController();
  bool _error = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _ctrl.text.trim().toUpperCase();
    if (code.length < 4) {
      setState(() => _error = true);
      return;
    }
    Get.back();
    HapticFeedback.lightImpact();
    Get.snackbar(
      '',
      '',
      titleText: Text(
        'Vendor Saved!',
        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
      ),
      messageText: Text(
        'Code $code accepted — check your Saved tab.',
        style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
      ),
      icon: const Icon(Icons.bookmark_added_rounded, color: AppColors.teal, size: 22),
      backgroundColor: AppColors.surface,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
      duration: const Duration(seconds: 2),
      borderColor: AppColors.border,
      borderWidth: 1,
    );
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
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.orange, Color(0xFFD94040)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.dialpad_rounded, color: Colors.white, size: 32),
          ),
          const SizedBox(height: 18),
          Text(
            'Enter Vendor Code',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Find the code on the vendor's booth table card",
            style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary, height: 1.5),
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
            style: GoogleFonts.poppins(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              letterSpacing: 10,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: 'MK–2091',
              hintStyle: GoogleFonts.poppins(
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
              onTap: _submit,
              icon: Icons.bookmark_add_rounded,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Codes are 6–7 characters · printed on the booth table card',
            style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textMuted, height: 1.4),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
