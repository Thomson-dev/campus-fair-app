import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'cart_controller.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

class AuthController extends GetxController {
  final _firebaseAuth = FirebaseAuth.instance;
  final _googleSignIn = GoogleSignIn();

  final role  = ''.obs;
  final name  = ''.obs;
  final email = ''.obs;
  final isLoading = false.obs;

  late final Future<void> sessionReady;

  ApiService get _api => Get.find<ApiService>();

  bool get isLoggedIn  => role.value.isNotEmpty;
  bool get isStudent   => role.value == 'student';
  bool get isVendor    => role.value == 'vendor';
  bool get isOrganizer => role.value == 'organizer';

  // ── Restore session on app start ──────────────────────────────────────────

  @override
  void onInit() {
    super.onInit();
    sessionReady = _restoreSession();
  }

  Future<void> _restoreSession() async {
    final session = await _api.readSession();
    if (session['jwt'] != null && session['role'] != null) {
      role.value  = session['role']!;
      name.value  = session['name'] ?? '';
      email.value = session['email'] ?? '';
    }
  }

  // ── Student registration (email/password) ─────────────────────────────────

  Future<void> registerStudent({
    required String nameVal,
    required String emailVal,
    required String password,
    required String university,
  }) async {
    isLoading.value = true;
    try {
      final res = await _api.post('/auth/register/student', {
        'name': nameVal, 'email': emailVal, 'password': password, 'university': university,
      });
      await _applyResponse(res);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Vendor registration ───────────────────────────────────────────────────

  Future<void> registerVendor({
    required String nameVal,
    required String emailVal,
    required String password,
    required String phone,
    required String businessName,
    required String category,
    required String description,
    String? photoUrl,
    String? photoPublicId,
  }) async {
    isLoading.value = true;
    try {
      final body = <String, dynamic>{
        'name': nameVal, 'email': emailVal, 'password': password, 'phone': phone,
        'businessName': businessName, 'category': category, 'description': description,
      };
      if (photoUrl != null)      body['photoUrl']      = photoUrl;
      if (photoPublicId != null) body['photoPublicId'] = photoPublicId;
      final res = await _api.post('/auth/register/vendor', body);
      await _applyResponse(res);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Organizer registration ────────────────────────────────────────────────

  Future<void> registerOrganizer({
    required String nameVal,
    required String emailVal,
    required String password,
    required String phone,
    required String institution,
  }) async {
    isLoading.value = true;
    try {
      final res = await _api.post('/auth/register/organizer', {
        'name': nameVal, 'email': emailVal, 'password': password,
        'phone': phone, 'institution': institution,
      });
      await _applyResponse(res);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Login (all roles, email/password) ─────────────────────────────────────

  Future<void> login({
    required String emailVal,
    required String password,
    required String roleVal,
  }) async {
    isLoading.value = true;
    try {
      final res = await _api.post('/auth/login', {
        'email': emailVal, 'password': password, 'role': roleVal,
      });
      await _applyResponse(res);
    } finally {
      isLoading.value = false;
    }
  }

  // ── Google Sign-In (student only) ─────────────────────────────────────────
  // Returns true = signed in, false = cancelled. Throws on error.

  Future<bool> googleSignIn() async {
    isLoading.value = true;
    try {
      final GoogleSignInAccount? account = await _googleSignIn.signIn();
      if (account == null) return false;

      final GoogleSignInAuthentication googleAuth = await account.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await _firebaseAuth.signInWithCredential(credential);

      final res = await _api.post('/auth/google', {
        'idToken': googleAuth.idToken!,
        'role': 'student',
      });
      await _applyResponse(res);
      return true;
    } on Exception catch (e) {
      final msg = e.toString();
      if (msg.contains('sign_in_cancelled') || msg.contains('canceled')) return false;
      if (msg.contains('network_error')) throw 'No internet connection.';
      if (msg.contains('sign_in_failed') || msg.contains('10:')) {
        throw 'Google Sign-In setup error — check SHA-1 in Firebase Console.';
      }
      rethrow;
    } finally {
      isLoading.value = false;
    }
  }

  // ── Password reset (backend sends reset email) ────────────────────────────

  Future<void> sendPasswordReset(String emailVal) async {
    await _api.post('/auth/forgot-password', {'email': emailVal.trim()});
  }

  // ── Logout ────────────────────────────────────────────────────────────────

  Future<void> logout() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      _googleSignIn.signOut(),
      _api.clearSession(),
    ]);
    role.value  = '';
    name.value  = '';
    email.value = '';
    Get.find<CartController>().clear();
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  Future<void> _applyResponse(Map<String, dynamic> res) async {
    final token = res['token'] as String;
    final user  = res['user']  as Map<String, dynamic>;
    final r     = user['role']  as String;
    final n     = user['name']  as String;
    final e     = user['email'] as String;

    await _api.saveSession(token, r, n, e);
    role.value  = r;
    name.value  = n;
    email.value = e;

    // Register FCM token now that we have a valid JWT
    Get.find<NotificationService>().registerToken();
  }
}
