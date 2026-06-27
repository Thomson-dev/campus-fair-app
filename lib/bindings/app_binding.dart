import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/cart_controller.dart';
import '../controllers/organizer_data_controller.dart';
import '../controllers/student_data_controller.dart';
import '../controllers/theme_controller.dart';
import '../controllers/vendor_data_controller.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ApiService(),              permanent: true);
    Get.put(CartController(),          permanent: true);
    Get.put(AuthController(),          permanent: true);
    Get.put(ThemeController(),         permanent: true);
    Get.put(StudentDataController(),   permanent: true);
    Get.put(VendorDataController(),    permanent: true);
    Get.put(OrganizerDataController(), permanent: true);
    Get.putAsync<NotificationService>(() => NotificationService().init(), permanent: true);
  }
}
