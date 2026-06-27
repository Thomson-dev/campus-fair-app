import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../controllers/student_data_controller.dart';
import '../../core/colors.dart';
import '../../services/api_service.dart';
import '../../widgets/cf_widgets.dart';
import '../vendor_profile_screen.dart';

class _EventVendorRow {
  final String id;
  final String name;
  final String category;
  final String code;
  const _EventVendorRow({required this.id, required this.name, required this.category, required this.code});

  factory _EventVendorRow.fromJson(Map<String, dynamic> j) => _EventVendorRow(
    id:       (j['_id'] ?? '').toString(),
    name:     j['businessName'] as String? ?? '',
    category: j['category']     as String? ?? '',
    code:     j['vendorCode']   as String? ?? '',
  );
}

class EventDetailScreen extends StatefulWidget {
  final String eventId;
  const EventDetailScreen({super.key, required this.eventId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _loading = true;
  String? _error;
  String _name = '';
  String _location = '';
  String _date = '';
  String _organizerName = '';
  List<_EventVendorRow> _vendors = const [];
  final _busyVendorId = ''.obs;

  static const _mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await Get.find<ApiService>().get('/events/${widget.eventId}');
      final event = res['event'] as Map<String, dynamic>;
      final dt = DateTime.tryParse(event['date'] as String? ?? '');
      final organizer = event['organizer'] as Map<String, dynamic>?;
      setState(() {
        _name          = event['name'] as String? ?? '';
        _location      = event['location'] as String? ?? '';
        _date          = dt != null ? '${_mo[dt.month - 1]} ${dt.day}, ${dt.year}' : '';
        _organizerName = organizer?['name'] as String? ?? '';
        _vendors = (event['vendors'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(_EventVendorRow.fromJson)
            .toList();
        _loading = false;
      });
    } catch (e) {
      setState(() { _loading = false; _error = 'Could not load this event.'; });
    }
  }

  Future<void> _openVendor(_EventVendorRow v) async {
    if (v.code.isEmpty) return;
    _busyVendorId.value = v.id;
    try {
      final vendor = await Get.find<StudentDataController>().fetchVendorByCode(v.code);
      _busyVendorId.value = '';
      Get.to(() => VendorProfileScreen(vendor: vendor));
    } catch (_) {
      _busyVendorId.value = '';
      Get.snackbar('Could not open vendor', 'Try again in a moment.',
        snackPosition: SnackPosition.TOP, backgroundColor: AppColors.surface,
        colorText: AppColors.textPrimary, margin: const EdgeInsets.all(16), borderRadius: 12,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: Get.back),
        title: Text('Event Details', style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ),
      body: _loading
          ? ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, _) => const VendorOrderCardSkeleton(),
            )
          : _error != null
              ? EmptyState(icon: Icons.error_outline_rounded, title: 'Something went wrong', subtitle: _error!)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_name, style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                          const SizedBox(height: 8),
                          Row(children: [
                            const Icon(Icons.calendar_today_rounded, size: 13, color: Colors.white),
                            const SizedBox(width: 6),
                            Text(_date, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white.withValues(alpha: 0.9))),
                          ]),
                          const SizedBox(height: 4),
                          Row(children: [
                            const Icon(Icons.location_on_rounded, size: 13, color: Colors.white),
                            const SizedBox(width: 6),
                            Expanded(child: Text(_location, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white.withValues(alpha: 0.9)))),
                          ]),
                          if (_organizerName.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Row(children: [
                              const Icon(Icons.badge_rounded, size: 13, color: Colors.white),
                              const SizedBox(width: 6),
                              Text('Hosted by $_organizerName', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.white.withValues(alpha: 0.9))),
                            ]),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('PARTICIPATING VENDORS (${_vendors.length})', style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.8)),
                    const SizedBox(height: 10),
                    if (_vendors.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
                        child: Text('Vendors for this event haven\'t been added yet.', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textMuted)),
                      )
                    else
                      ..._vendors.map((v) => Obx(() => _VendorRow(
                        vendor: v,
                        loading: _busyVendorId.value == v.id,
                        onTap: () => _openVendor(v),
                      ))),
                  ],
                ),
    );
  }
}

class _VendorRow extends StatelessWidget {
  final _EventVendorRow vendor;
  final bool loading;
  final VoidCallback onTap;
  const _VendorRow({required this.vendor, required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: loading ? null : onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(color: AppColors.orange.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.storefront_rounded, color: AppColors.orange, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(vendor.name, style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              Text(vendor.category, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted)),
            ],
          ),
        ),
        if (loading)
          const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
        else
          Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textMuted),
      ]),
    ),
  );
}
