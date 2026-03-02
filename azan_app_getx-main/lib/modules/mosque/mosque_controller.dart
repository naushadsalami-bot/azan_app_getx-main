import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'mosque_detail_view.dart';

class MosqueController extends GetxController {
  final selectedMosque = <String, dynamic>{}.obs;
  final mosques = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;

  final dio = Dio();
  // final String baseUrl = 'http://10.35.67.232:8000/api';
  final String baseUrl =
      'https://curtis-nonocclusive-rotatably.ngrok-free.dev/api';

  @override
  void onInit() {
    super.onInit();
    fetchMosques();
  }

  void fetchMosques() async {
    try {
      isLoading.value = true;
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final response = await dio.get(
        '$baseUrl/masjids',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.data['success'] == true) {
        final list = response.data['masjids'] as List;
        mosques.value = list
            .map(
              (m) => {
                'id': m['id'],
                'name': m['name'],
                'address': m['location'],
                'isLive': m['is_live'],
                'distance': '---',
                'image':
                    'https://images.unsplash.com/photo-1588072432836-e10032774350',
                'timing': '6:00 AM - 10:00 PM',
                'capacity': '500 people',
                'facilities': 'Parking, Wudu Area, Prayer Mats',
                'about': '${m['name']} is a mosque in your area.',
              },
            )
            .toList();
      }
    } on DioException catch (e) {
      Get.snackbar(
        'Error',
        e.response?.data['message'] ?? 'Failed to load!',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void openMosqueDetails(Map<String, dynamic> mosque) {
    selectedMosque.value = mosque;
    Get.to(() => const MosqueDetailView());
  }

  void goToLiveAudio(Map<String, dynamic> mosque) {
    Get.toNamed(
      '/live-audio',
      arguments: {'name': mosque['name'], 'roomId': mosque['id']},
    );
  }
}
