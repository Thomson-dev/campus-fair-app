import 'package:get/get.dart';
import 'cart_controller.dart';

class AuthController extends GetxController {
  final role = ''.obs;
  final name = 'Adaeze Okonkwo'.obs;
  final email = ''.obs;
  final isLoading = false.obs;

  bool get isStudent => role.value == 'student';
  bool get isVendor => role.value == 'vendor';

  Future<void> login({
    required String emailVal,
    required String password,
    required String roleVal,
  }) async {
    isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 1200));
    role.value = roleVal;
    email.value = emailVal;
    isLoading.value = false;
  }

  void logout() {
    role.value = '';
    email.value = '';
    Get.find<CartController>().clear();
  }
}
