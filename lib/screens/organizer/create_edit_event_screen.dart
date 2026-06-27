import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/organizer_data_controller.dart';
import '../../core/colors.dart';
import '../../widgets/cf_widgets.dart';

class CreateEditEventScreen extends StatefulWidget {
  final OrganizerEvent? existing;
  const CreateEditEventScreen({super.key, this.existing});

  @override
  State<CreateEditEventScreen> createState() => _CreateEditEventScreenState();
}

class _CreateEditEventScreenState extends State<CreateEditEventScreen> {
  final _ctrl = Get.find<OrganizerDataController>();
  late final _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
  late final _locationCtrl = TextEditingController(text: widget.existing?.location ?? '');
  DateTime? _date;
  bool _loading = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _date = widget.existing?.date;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final location = _locationCtrl.text.trim();
    if (name.isEmpty || location.isEmpty || _date == null) {
      Get.snackbar('Missing info', 'Fill in the event name, location, and date.',
        snackPosition: SnackPosition.TOP, backgroundColor: AppColors.surface,
        colorText: AppColors.textPrimary, margin: const EdgeInsets.all(16), borderRadius: 12,
      );
      return;
    }
    setState(() => _loading = true);
    try {
      if (_isEdit) {
        await _ctrl.updateEvent(widget.existing!.id, name: name, date: _date, location: location);
      } else {
        await _ctrl.createEvent(name: name, date: _date!, location: location);
      }
      Get.back();
    } catch (e) {
      Get.snackbar('Could not save event', e.toString(),
        snackPosition: SnackPosition.TOP, backgroundColor: AppColors.surface,
        colorText: AppColors.textPrimary, margin: const EdgeInsets.all(16), borderRadius: 12,
        icon: const Icon(Icons.error_outline_rounded, color: AppColors.red),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  static const _mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
        title: Text(_isEdit ? 'Edit Event' : 'Create Event', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          CFTextField(controller: _nameCtrl, label: 'Event name', hint: 'UNILAG Spring Trade Fair 2026', prefixIcon: Icons.event_rounded),
          const SizedBox(height: 14),
          CFTextField(controller: _locationCtrl, label: 'Location', hint: 'Main Campus, Faculty Square', prefixIcon: Icons.location_on_rounded),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _date != null ? AppColors.purple : AppColors.border),
              ),
              child: Row(children: [
                Icon(Icons.calendar_today_rounded, size: 18, color: _date != null ? AppColors.purple : AppColors.textMuted),
                const SizedBox(width: 12),
                Expanded(child: Text(
                  _date != null ? '${_mo[_date!.month - 1]} ${_date!.day}, ${_date!.year}' : 'Select event date',
                  style: GoogleFonts.plusJakartaSans(fontSize: 14, color: _date != null ? AppColors.textPrimary : AppColors.textMuted),
                )),
                Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: AppColors.textMuted),
              ]),
            ),
          ),
          const SizedBox(height: 28),
          CFButton(label: _isEdit ? 'Save Changes' : 'Create Event', onTap: _loading ? null : _save, loading: _loading, color: AppColors.purple),
        ],
      ),
    );
  }
}
