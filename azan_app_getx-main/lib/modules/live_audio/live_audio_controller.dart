import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/webrtc_service.dart';

class LiveAudioController extends GetxController {
  /// ▶️ Live audio play / pause
  RxBool isPlaying = false.obs;
  RxBool isConnecting = false.obs;

  /// 🔔 Azan alerts
  RxBool allAzan = true.obs;
  RxBool fajr = true.obs;
  RxBool dhuhr = false.obs;
  RxBool asr = true.obs;
  RxBool maghrib = true.obs;
  RxBool isha = false.obs;

  /// 🎧 Audio streaming quality
  RxString audioQuality = "high".obs;

  /// Masjid info
  RxString masjidName = ''.obs;
  RxString roomId = ''.obs;

  final webrtcService = WebRTCService();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null && args is Map) {
      masjidName.value = args['name'] ?? '';
      roomId.value = args['roomId']?.toString() ?? '1';
    }
  }

  void togglePlay() async {
    if (isPlaying.value) {
      // Pause — WebRTC disconnect
      await webrtcService.dispose();
      isPlaying.value = false;
    } else {
      // Play — WebRTC join as listener
      try {
        isConnecting.value = true;

        // Token SharedPreferences se lo
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('token');

        // Remote stream callback
        webrtcService.onRemoteStream = (stream) {
          print('✅ Audio playing from masjid!');
          isPlaying.value = true;
          isConnecting.value = false;
        };

        await webrtcService.joinAsListener(roomId.value, token: token);

        // Agar 5 second mein stream nahi aya, phir bhi playing true karo
        await Future.delayed(const Duration(seconds: 5));
        if (isConnecting.value) {
          isPlaying.value = true;
          isConnecting.value = false;
        }
      } catch (e) {
        isConnecting.value = false;
        Get.snackbar(
          'Error',
          'Connection failed: $e',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  void setQuality(String value) {
    audioQuality.value = value;
  }

  @override
  void onClose() {
    webrtcService.dispose();
    super.onClose();
  }
}
