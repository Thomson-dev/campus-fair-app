import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/mock_data.dart'; // Order, Vendor, Product models
import '../services/api_service.dart';
import 'auth_controller.dart';

class StudentDataController extends GetxController {
  final _api = Get.find<ApiService>();

  final savedVendors  = <Vendor>[].obs;
  final allVendors    = <Vendor>[].obs;
  final studentOrders = <Order>[].obs;
  final events        = <TradeEvent>[].obs;
  final pendingCodes  = <String>[].obs;
  final feed          = <Announcement>[].obs;
  // Cross-tab signal: HomeTab sets this to jump into Explore pre-filtered by category.
  final pendingExploreCategory = Rxn<String>();

  final isLoadingSaved   = false.obs;
  final isLoadingVendors = false.obs;
  final isLoadingOrders  = false.obs;
  final isLoadingEvents  = false.obs;
  final isLoadingFeed    = false.obs;

  static const _pendingCodesKey = 'pending_save_codes';
  StreamSubscription<List<ConnectivityResult>>? _connSub;

  @override
  void onInit() {
    super.onInit();
    // Public data — load once, independent of role/login state.
    fetchVendors();
    fetchEvents();
    _loadPendingCodes();
    _connSub = Connectivity().onConnectivityChanged.listen((results) {
      if (!results.contains(ConnectivityResult.none)) syncPendingCodes();
    });

    final auth = Get.find<AuthController>();
    // React to every role change (login, logout, switching role within the same session) —
    // this fires reliably even for a restored session, since the listener is registered
    // before AuthController finishes restoring role.value from storage.
    ever(auth.role, (_) => _onRoleChange(auth));
  }

  @override
  void onClose() {
    _connSub?.cancel();
    super.onClose();
  }

  void _onRoleChange(AuthController auth) {
    if (auth.isStudent) {
      fetchSaved();
      fetchStudentOrders();
    } else {
      savedVendors.clear();
      studentOrders.clear();
    }
  }

  // ── Saved vendors ─────────────────────────────────────────────────────────

  Future<void> fetchSaved() async {
    isLoadingSaved.value = true;
    try {
      final res = await _api.get('/student/saved');
      savedVendors.value = (res['vendors'] as List<dynamic>? ?? [])
          .map((v) => Vendor.fromJson(v as Map<String, dynamic>))
          .toList();
    } catch (_) {}
    finally { isLoadingSaved.value = false; }
  }

  Future<Vendor> saveByCode(String code) async {
    final res = await _api.post('/student/save-by-code', {'code': code.trim().toUpperCase()});
    final vendor = Vendor.fromJson(res['profile'] as Map<String, dynamic>);
    final alreadySaved = res['alreadySaved'] as bool? ?? false;
    if (!alreadySaved) savedVendors.insert(0, vendor);
    return vendor;
  }

  Future<void> muteVendor(String vendorId, bool muted) async {
    await _api.patch('/student/saved/$vendorId/mute', {'muted': muted});
  }

  // ── Announcements ─────────────────────────────────────────────────────────

  Future<List<Announcement>> fetchVendorAnnouncements(String vendorId) async {
    final res = await _api.get('/announcements/vendor/$vendorId');
    return (res['announcements'] as List<dynamic>? ?? [])
        .map((a) => Announcement.fromJson(a as Map<String, dynamic>))
        .toList();
  }

  Future<void> fetchFeed() async {
    isLoadingFeed.value = true;
    try {
      final res = await _api.get('/student/feed');
      feed.value = (res['announcements'] as List<dynamic>? ?? [])
          .map((a) => Announcement.fromJson(a as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[StudentCtrl] fetchFeed error: $e');
    } finally {
      isLoadingFeed.value = false;
    }
  }

  // ── Offline queue — save-by-code works offline and syncs later ───────────

  static const _connectivityErrors = {
    'Connection timed out. Check your internet.',
    'Cannot reach server. Is the backend running?',
  };

  // Returns true if saved immediately, false if queued for later sync.
  Future<bool> saveByCodeOrQueue(String code) async {
    final normalized = code.trim().toUpperCase();
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity.contains(ConnectivityResult.none)) {
      await _queueCode(normalized);
      return false;
    }
    try {
      await saveByCode(normalized);
      return true;
    } catch (e) {
      if (_connectivityErrors.contains(e.toString())) {
        await _queueCode(normalized);
        return false;
      }
      rethrow;
    }
  }

  Future<void> _queueCode(String code) async {
    if (!pendingCodes.contains(code)) pendingCodes.add(code);
    await _persistPendingCodes();
  }

  Future<void> _loadPendingCodes() async {
    final prefs = await SharedPreferences.getInstance();
    pendingCodes.value = prefs.getStringList(_pendingCodesKey) ?? [];
    if (pendingCodes.isNotEmpty) syncPendingCodes();
  }

  Future<void> _persistPendingCodes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_pendingCodesKey, pendingCodes);
  }

  Future<void> syncPendingCodes() async {
    if (pendingCodes.isEmpty) return;
    for (final code in List<String>.from(pendingCodes)) {
      try {
        await saveByCode(code);
        pendingCodes.remove(code);
      } catch (_) {
        break; // still offline or server unreachable — stop, retry on next trigger
      }
    }
    await _persistPendingCodes();
  }

  Future<void> unsaveVendor(String vendorId) async {
    await _api.delete('/student/saved/$vendorId');
    savedVendors.removeWhere((v) => v.id == vendorId);
  }

  // ── Vendor products (public — used by VendorProfileScreen) ───────────────

  Future<List<Product>> fetchVendorProducts(String vendorId) async {
    final res = await _api.get('/products/vendor/$vendorId');
    return (res['products'] as List<dynamic>? ?? [])
        .map((p) => Product.fromJson(p as Map<String, dynamic>))
        .toList();
  }

  // ── Vendor lookup by code (public — used by event vendor roster) ─────────

  Future<Vendor> fetchVendorByCode(String code) async {
    final res = await _api.get('/vendor/by-code/${code.trim().toUpperCase()}');
    return Vendor.fromJson(res['profile'] as Map<String, dynamic>);
  }

  // ── Browse vendors ────────────────────────────────────────────────────────

  Future<void> fetchVendors({String? category, String? query}) async {
    isLoadingVendors.value = true;
    try {
      final params = <String>[];
      if (category != null && category != 'All') params.add('category=${Uri.encodeComponent(category)}');
      if (query != null && query.isNotEmpty) params.add('q=${Uri.encodeComponent(query)}');
      final path = '/student/vendors${params.isNotEmpty ? '?${params.join('&')}' : ''}';
      final res = await _api.get(path);
      allVendors.value = (res['vendors'] as List<dynamic>? ?? [])
          .map((v) => Vendor.fromJson(v as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      debugPrint('fetchVendors error: $e\n$st');
    } finally { isLoadingVendors.value = false; }
  }

  // ── Orders ────────────────────────────────────────────────────────────────

  Future<void> fetchStudentOrders() async {
    isLoadingOrders.value = true;
    try {
      final res = await _api.get('/orders/student');
      studentOrders.value = (res['orders'] as List<dynamic>? ?? [])
          .map((o) => Order.fromJson(o as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[StudentCtrl] fetchStudentOrders error: $e');
    } finally {
      isLoadingOrders.value = false;
    }
  }

  Future<Order> placeOrder({
    required String vendorId,
    required List<Map<String, dynamic>> items,
    required String deliveryMethod,
    required int deliveryFee,
    String? deliveryAddress,
    String? studentNote,
  }) async {
    final res = await _api.post('/orders', {
      'vendorId': vendorId,
      'items': items,
      'deliveryMethod': deliveryMethod,
      'deliveryFee': deliveryFee,
      if (deliveryAddress != null && deliveryAddress.isNotEmpty) 'deliveryAddress': deliveryAddress,
      if (studentNote != null && studentNote.isNotEmpty) 'studentNote': studentNote,
    });
    final order = Order.fromJson(res['order'] as Map<String, dynamic>);
    studentOrders.insert(0, order);
    return order;
  }

  Future<Order> cancelOrder(String orderId) async {
    final res = await _api.patch('/orders/$orderId/action', {'action': 'cancel'});
    final updated = Order.fromJson(res['order'] as Map<String, dynamic>);
    final idx = studentOrders.indexWhere((o) => o.id == orderId);
    if (idx != -1) studentOrders[idx] = updated;
    return updated;
  }

  Future<Order> raiseDispute(String orderId, String reason) async {
    final res = await _api.patch('/orders/$orderId/action', {
      'action': 'dispute',
      'reason': reason,
    });
    final updated = Order.fromJson(res['order'] as Map<String, dynamic>);
    final idx = studentOrders.indexWhere((o) => o.id == orderId);
    if (idx != -1) studentOrders[idx] = updated;
    return updated;
  }

  // ── Events (public — no auth needed) ─────────────────────────────────────

  Future<void> fetchEvents() async {
    isLoadingEvents.value = true;
    try {
      final res = await _api.get('/events');
      events.value = (res['events'] as List<dynamic>? ?? [])
          .map((e) => TradeEvent.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[StudentCtrl] fetchEvents error: $e');
    } finally {
      isLoadingEvents.value = false;
    }
  }
}
