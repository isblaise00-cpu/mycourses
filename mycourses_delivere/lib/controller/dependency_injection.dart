import 'package:get/get.dart';
import 'package:mycourses_delivere/controller/network_controller.dart';

class DependencyInjection {
  static void init() {
    Get.put<NetworkController>(NetworkController(), permanent: true);
  }
}
