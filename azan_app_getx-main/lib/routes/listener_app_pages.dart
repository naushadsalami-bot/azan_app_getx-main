import 'package:azan_app_getx/login/login_view.dart';
import 'package:azan_app_getx/routes/listener_app_routes.dart';
import 'package:get/get.dart';

import '../modules/mosque/mosque_binding.dart';
import '../modules/mosque/mosque_list_view.dart';
import '../modules/mosque/mosque_detail_view.dart';
import '../modules/live_audio/live_audio_view.dart';
import '../modules/live_audio/live_audio_controller.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.login, page: () => const LoginView()),
    GetPage(
      name: AppRoutes.mosqueList,
      page: () => const MosqueListView(),
      binding: MosqueBinding(),
    ),
    GetPage(name: AppRoutes.mosqueDetail, page: () => const MosqueDetailView()),
    GetPage(
      name: AppRoutes.liveAudio,
      page: () => const LiveAudioView(),
      binding: BindingsBuilder(() {
        Get.put(LiveAudioController());
      }),
    ),
  ];
}
