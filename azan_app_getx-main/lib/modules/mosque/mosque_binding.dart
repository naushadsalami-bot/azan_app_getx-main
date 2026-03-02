import 'package:get/get.dart';
import 'mosque_controller.dart';

class MosqueBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(MosqueController());
  }
}