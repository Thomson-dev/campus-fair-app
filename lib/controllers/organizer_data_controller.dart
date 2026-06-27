import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../services/api_service.dart';
import 'auth_controller.dart';

class OrganizerEventVendor {
  final String id;
  final String name;
  final String category;
  final String code;
  const OrganizerEventVendor({required this.id, required this.name, required this.category, required this.code});

  factory OrganizerEventVendor.fromJson(Map<String, dynamic> j) => OrganizerEventVendor(
    id:       (j['_id'] ?? '').toString(),
    name:     j['businessName'] as String? ?? '',
    category: j['category']     as String? ?? '',
    code:     j['vendorCode']   as String? ?? '',
  );
}

class OrganizerEvent {
  final String id;
  final String name;
  final String location;
  final DateTime date;
  final String status; // upcoming, active, past
  final List<OrganizerEventVendor> vendors;

  const OrganizerEvent({
    required this.id,
    required this.name,
    required this.location,
    required this.date,
    required this.status,
    required this.vendors,
  });

  static const _mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  String get dateLabel => '${_mo[date.month - 1]} ${date.day}, ${date.year}';

  OrganizerEvent copyWith({List<OrganizerEventVendor>? vendors}) => OrganizerEvent(
    id: id, name: name, location: location, date: date, status: status,
    vendors: vendors ?? this.vendors,
  );

  factory OrganizerEvent.fromJson(Map<String, dynamic> j) => OrganizerEvent(
    id:       (j['_id'] ?? '').toString(),
    name:     j['name']     as String? ?? '',
    location: j['location'] as String? ?? '',
    date:     DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime.now(),
    status:   j['status']   as String? ?? 'upcoming',
    vendors: (j['vendors'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(OrganizerEventVendor.fromJson)
        .toList(),
  );
}

class OrganizerDataController extends GetxController {
  final _api = Get.find<ApiService>();

  final events          = <OrganizerEvent>[].obs;
  final isLoadingEvents = false.obs;

  @override
  void onInit() {
    super.onInit();
    final auth = Get.find<AuthController>();
    // React to every role change (login, logout, switching role within the same session).
    ever(auth.role, (_) => _onRoleChange(auth));
  }

  void _onRoleChange(AuthController auth) {
    if (auth.isOrganizer) {
      fetchEvents();
    } else {
      events.clear();
    }
  }

  Future<void> fetchEvents() async {
    isLoadingEvents.value = true;
    try {
      final res = await _api.get('/events/mine');
      events.value = (res['events'] as List<dynamic>? ?? [])
          .map((e) => OrganizerEvent.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[OrganizerCtrl] fetchEvents error: $e');
    } finally {
      isLoadingEvents.value = false;
    }
  }

  Future<OrganizerEvent> createEvent({
    required String name,
    required DateTime date,
    required String location,
  }) async {
    final res = await _api.post('/events', {
      'name': name,
      'date': date.toIso8601String(),
      'location': location,
    });
    final event = OrganizerEvent.fromJson(res['event'] as Map<String, dynamic>);
    events.insert(0, event);
    return event;
  }

  Future<void> updateEvent(String id, {String? name, DateTime? date, String? location, String? status}) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (date != null) body['date'] = date.toIso8601String();
    if (location != null) body['location'] = location;
    if (status != null) body['status'] = status;
    final res = await _api.put('/events/$id', body);
    final updated = OrganizerEvent.fromJson(res['event'] as Map<String, dynamic>);
    final idx = events.indexWhere((e) => e.id == id);
    if (idx != -1) events[idx] = updated;
  }

  /// Looks up a vendor by their booth code, then adds them to the event.
  Future<OrganizerEventVendor> addVendorByCode(String eventId, String code) async {
    final lookup = await _api.get('/vendor/by-code/${code.trim().toUpperCase()}');
    final profile = lookup['profile'] as Map<String, dynamic>;
    final vendorId = (profile['_id'] ?? '').toString();

    final res = await _api.post('/events/$eventId/vendors', {'vendorId': vendorId});
    final vendors = (res['vendors'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(OrganizerEventVendor.fromJson)
        .toList();

    final idx = events.indexWhere((e) => e.id == eventId);
    if (idx != -1) events[idx] = events[idx].copyWith(vendors: vendors);

    return vendors.firstWhere(
      (v) => v.id == vendorId,
      orElse: () => OrganizerEventVendor(
        id: vendorId,
        name: profile['businessName'] as String? ?? '',
        category: profile['category'] as String? ?? '',
        code: profile['vendorCode'] as String? ?? '',
      ),
    );
  }

  Future<void> removeVendor(String eventId, String vendorId) async {
    final res = await _api.delete('/events/$eventId/vendors/$vendorId');
    final vendors = (res['vendors'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(OrganizerEventVendor.fromJson)
        .toList();

    final idx = events.indexWhere((e) => e.id == eventId);
    if (idx != -1) events[idx] = events[idx].copyWith(vendors: vendors);
  }
}
