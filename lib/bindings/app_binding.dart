import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/cart_controller.dart';
import '../controllers/theme_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(CartController(),  permanent: true);
    Get.put(AuthController(),  permanent: true);
    Get.put(ThemeController(), permanent: true);
  }
}
