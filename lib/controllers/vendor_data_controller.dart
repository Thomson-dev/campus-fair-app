import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../data/mock_data.dart';
import '../services/api_service.dart';
import 'auth_controller.dart';

class VendorEvent {
  final String id;
  final String name;
  final String location;
  final DateTime date;
  final String status;
  const VendorEvent({required this.id, required this.name, required this.location, required this.date, required this.status});

  static const _mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  String get dateLabel => '${_mo[date.month - 1]} ${date.day}, ${date.year}';

  factory VendorEvent.fromJson(Map<String, dynamic> j) => VendorEvent(
    id:       (j['_id'] ?? '').toString(),
    name:     j['name']     as String? ?? '',
    location: j['location'] as String? ?? '',
    date:     DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime.now(),
    status:   j['status']   as String? ?? 'upcoming',
  );
}

class VendorDataController extends GetxController {
  final _api = Get.find<ApiService>();

  final products        = <Product>[].obs;
  final orders          = <Order>[].obs;
  final announcements   = <Announcement>[].obs;
  final events          = <VendorEvent>[].obs;
  final vendorProfileId = ''.obs;
  // Cross-tab signal: DashboardTab sets this to jump VendorShell to another tab.
  final pendingTabIndex = Rxn<int>();

  // Cached profile fields
  final profileName        = ''.obs;
  final profileTagline     = ''.obs;
  final profileDescription = ''.obs;
  final profileCategory    = ''.obs;
  final vendorCode         = ''.obs;
  final profilePhotoUrl    = ''.obs;
  final profileSaveCount   = 0.obs;
  final profileRating      = 0.0.obs;
  final contactWhatsapp    = ''.obs;
  final contactInstagram   = ''.obs;
  final contactEmail       = ''.obs;
  final deliveryMethods    = <String>[].obs;
  final bankName           = ''.obs;
  final accountNumber      = ''.obs;
  final accountName        = ''.obs;

  final isLoadingProducts      = false.obs;
  final isLoadingOrders        = false.obs;
  final isLoadingAnnouncements = false.obs;

  @override
  void onInit() {
    super.onInit();
    final auth = Get.find<AuthController>();
    // React to every role change (login, logout, switching role within the same session) —
    // this fires reliably even for a restored session, since the listener is registered
    // before AuthController finishes restoring role.value from storage.
    ever(auth.role, (_) => _onRoleChange(auth));
  }

  void _onRoleChange(AuthController auth) {
    if (auth.isVendor) {
      _bootstrap();
    } else {
      _reset();
    }
  }

  void _reset() {
    products.clear();
    orders.clear();
    announcements.clear();
    events.clear();
    vendorProfileId.value    = '';
    profileName.value        = '';
    profileTagline.value     = '';
    profileDescription.value = '';
    profileCategory.value    = '';
    vendorCode.value         = '';
    profilePhotoUrl.value    = '';
    profileSaveCount.value   = 0;
    profileRating.value      = 0.0;
    contactWhatsapp.value    = '';
    contactInstagram.value   = '';
    contactEmail.value       = '';
    deliveryMethods.clear();
    bankName.value      = '';
    accountNumber.value = '';
    accountName.value   = '';
    announcementUsed.value     = 0;
    announcementLimit.value    = 0;
    announcementResetsOn.value = null;
  }

  Future<void> _bootstrap() async {
    try {
      final res = await _api.get('/vendor/profile');
      final profile = res['profile'] as Map<String, dynamic>;
      final id = profile['_id'] as String;
      vendorProfileId.value = id;
      _cacheProfileFields(profile);
      debugPrint('[VendorCtrl] profile id: $id');
      await Future.wait([fetchProducts(), fetchOrders(), fetchAnnouncements(), fetchMyEvents(), fetchAnnouncementUsage()]);
    } catch (e, st) {
      debugPrint('[VendorCtrl] _bootstrap error: $e\n$st');
    }
  }

  void _cacheProfileFields(Map<String, dynamic> profile) {
    profileName.value        = profile['businessName'] as String? ?? '';
    profileTagline.value     = profile['tagline']      as String? ?? '';
    profileDescription.value = profile['description']  as String? ?? '';
    profileCategory.value    = profile['category']     as String? ?? '';
    vendorCode.value         = profile['vendorCode']   as String? ?? '';
    profilePhotoUrl.value    = (profile['photo'] as Map<String, dynamic>?)?['url'] as String? ?? '';
    profileSaveCount.value   = profile['saveCount']    as int?    ?? 0;
    profileRating.value      = (profile['rating'] as num?)?.toDouble() ?? 0.0;
    final contact = profile['contact'] as Map<String, dynamic>? ?? {};
    contactWhatsapp.value  = contact['whatsapp']  as String? ?? '';
    contactInstagram.value = contact['instagram'] as String? ?? '';
    contactEmail.value     = contact['email']     as String? ?? '';
    final dmList = profile['deliveryMethods'] as List<dynamic>? ?? [];
    deliveryMethods.value = dmList
        .map((m) => (m as Map<String, dynamic>)['name'] as String? ?? '')
        .where((n) => n.isNotEmpty)
        .toList();
    final bank = profile['bankDetails'] as Map<String, dynamic>? ?? {};
    bankName.value      = bank['bankName']      as String? ?? '';
    accountNumber.value = bank['accountNumber'] as String? ?? '';
    accountName.value   = bank['accountName']   as String? ?? '';
  }

  // ── Products ──────────────────────────────────────────────────────────────

  Future<void> fetchProducts() async {
    if (vendorProfileId.isEmpty) {
      debugPrint('[VendorCtrl] fetchProducts skipped — vendorProfileId is empty');
      return;
    }
    isLoadingProducts.value = true;
    try {
      debugPrint('[VendorCtrl] fetching products for vendor ${vendorProfileId.value}');
      final res = await _api.get('/products/vendor/${vendorProfileId.value}');
      products.value = (res['products'] as List<dynamic>? ?? [])
          .map((p) => Product.fromJson(p as Map<String, dynamic>))
          .toList();
      debugPrint('[VendorCtrl] loaded ${products.length} products');
    } catch (e, st) {
      debugPrint('[VendorCtrl] fetchProducts error: $e\n$st');
    }
    finally { isLoadingProducts.value = false; }
  }

  Future<Product> createProduct(String name, int price, String description, {String? imageUrl}) async {
    final res = await _api.post('/products', {
      'name': name,
      'price': price,
      'description': description,
      if (imageUrl != null) 'imageUrl': imageUrl,
    });
    final product = Product.fromJson(res['product'] as Map<String, dynamic>);
    products.insert(0, product);
    return product;
  }

  Future<void> updateProduct(String productId, String name, int price, String description, {String? imageUrl}) async {
    final res = await _api.patch('/products/$productId', {
      'name': name,
      'price': price,
      'description': description,
      if (imageUrl != null) 'imageUrl': imageUrl,
    });
    final updated = Product.fromJson(res['product'] as Map<String, dynamic>);
    final idx = products.indexWhere((p) => p.id == productId);
    if (idx != -1) products[idx] = updated;
  }

  Future<void> deleteProduct(String productId) async {
    await _api.delete('/products/$productId');
    products.removeWhere((p) => p.id == productId);
  }

  Future<void> toggleProductAvailability(String productId) async {
    await _api.patch('/products/$productId/availability', {});
    final idx = products.indexWhere((p) => p.id == productId);
    if (idx != -1) {
      final p = products[idx];
      products[idx] = Product(
        id: p.id, name: p.name, price: p.price,
        description: p.description, available: !p.available,
        icon: p.icon, imageUrl: p.imageUrl,
      );
    }
  }

  // ── Orders ────────────────────────────────────────────────────────────────

  Future<void> fetchOrders() async {
    isLoadingOrders.value = true;
    try {
      final res = await _api.get('/orders/vendor');
      orders.value = (res['orders'] as List<dynamic>? ?? [])
          .map((o) => Order.fromJson(o as Map<String, dynamic>))
          .toList();
    } catch (_) {}
    finally { isLoadingOrders.value = false; }
  }

  Future<Order> updateOrderStatus(String orderId, String status, {String? rejectionReason}) async {
    final body = <String, dynamic>{'status': status.toLowerCase()};
    if (rejectionReason != null) body['rejectionReason'] = rejectionReason;
    final res = await _api.patch('/orders/$orderId/status', body);
    final updated = Order.fromJson(res['order'] as Map<String, dynamic>);
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx != -1) orders[idx] = updated;
    return updated;
  }

  // ── Profile update ────────────────────────────────────────────────────────

  Future<void> updateProfile({
    required String businessName,
    required String tagline,
    required String description,
    required String category,
    required String whatsapp,
    required String instagram,
    required String email,
  }) async {
    await Future.wait([
      _api.put('/vendor/profile', {
        'businessName': businessName,
        'tagline': tagline,
        'description': description,
        'category': category,
      }),
      _api.put('/vendor/profile/contact', {
        'whatsapp': whatsapp,
        'instagram': instagram,
        'email': email,
      }),
    ]);
    profileName.value        = businessName;
    profileTagline.value     = tagline;
    profileDescription.value = description;
    profileCategory.value    = category;
    contactWhatsapp.value    = whatsapp;
    contactInstagram.value   = instagram;
    contactEmail.value       = email;
  }

  Future<void> uploadProfilePhoto(File file) async {
    final upload = await _api.uploadToCloudinary(file, folder: 'campus_fair/vendors/${vendorProfileId.value}/photo');
    final res = await _api.put('/vendor/profile/photo', {'url': upload.url, 'publicId': upload.publicId});
    final photo = res['photo'] as Map<String, dynamic>?;
    profilePhotoUrl.value = photo?['url'] as String? ?? upload.url;
  }

  // ── Delivery & bank ───────────────────────────────────────────────────────

  static const _deliveryFees = {
    'Campus Delivery':   500,
    'Trade Fair Pickup': 0,
    'Courier':           1500,
  };

  Future<void> updateDelivery(List<String> selected) async {
    final methods = selected.map((name) => {
      'name': name,
      'fee':  _deliveryFees[name] ?? 0,
    }).toList();
    await _api.put('/vendor/profile/delivery', {'deliveryMethods': methods});
    deliveryMethods.value = selected;
  }

  Future<void> updateBankDetails({
    required String bankNameVal,
    required String accountNumberVal,
    required String accountNameVal,
  }) async {
    await _api.put('/vendor/profile/bank', {
      'bankName':      bankNameVal,
      'accountNumber': accountNumberVal,
      'accountName':   accountNameVal,
    });
    bankName.value      = bankNameVal;
    accountNumber.value = accountNumberVal;
    accountName.value   = accountNameVal;
  }

  // ── Events (read-only — organizers add vendors by code) ──────────────────

  Future<void> fetchMyEvents() async {
    if (vendorProfileId.isEmpty) return;
    try {
      final res = await _api.get('/events');
      final all = (res['events'] as List<dynamic>? ?? []).whereType<Map<String, dynamic>>();
      events.value = all
          .where((e) => (e['vendors'] as List<dynamic>? ?? [])
              .whereType<Map<String, dynamic>>()
              .any((v) => (v['_id'] ?? '').toString() == vendorProfileId.value))
          .map(VendorEvent.fromJson)
          .toList();
    } catch (e) {
      debugPrint('[VendorCtrl] fetchMyEvents error: $e');
    }
  }

  // ── Announcements ─────────────────────────────────────────────────────────

  Future<void> fetchAnnouncements() async {
    if (vendorProfileId.isEmpty) return;
    isLoadingAnnouncements.value = true;
    try {
      final res = await _api.get('/announcements/vendor/${vendorProfileId.value}');
      announcements.value = (res['announcements'] as List<dynamic>? ?? [])
          .map((a) => Announcement.fromJson(a as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[VendorCtrl] fetchAnnouncements error: $e');
    } finally {
      isLoadingAnnouncements.value = false;
    }
  }

  Future<Announcement> createAnnouncement(String text, {String? imageUrl, String? imagePublicId}) async {
    final res = await _api.post('/announcements', {
      'text': text,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (imagePublicId != null) 'imagePublicId': imagePublicId,
    });
    final ann = Announcement.fromJson(res['announcement'] as Map<String, dynamic>);
    announcements.insert(0, ann);
    await fetchAnnouncementUsage();
    return ann;
  }

  Future<void> deleteAnnouncement(String id) async {
    await _api.delete('/announcements/$id');
    announcements.removeWhere((a) => a.id == id);
    await fetchAnnouncementUsage();
  }

  // ── Monthly announcement usage ────────────────────────────────────────────

  final announcementUsed     = 0.obs;
  final announcementLimit    = 0.obs;
  final announcementResetsOn = Rxn<DateTime>();

  Future<void> fetchAnnouncementUsage() async {
    try {
      final res = await _api.get('/announcements/usage');
      announcementUsed.value     = res['used'] as int? ?? 0;
      announcementLimit.value    = res['limit'] as int? ?? 0;
      announcementResetsOn.value = DateTime.tryParse(res['resetsOn'] as String? ?? '');
    } catch (e) {
      debugPrint('[VendorCtrl] fetchAnnouncementUsage error: $e');
    }
  }
}
