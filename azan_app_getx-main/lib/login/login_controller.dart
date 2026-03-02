import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginController extends GetxController {
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  final dio = Dio();
  // final String baseUrl = 'http://10.35.67.232:8000/api';
  final String baseUrl =
      'https://curtis-nonocclusive-rotatably.ngrok-free.dev/api';

  void login() async {
    if (emailCtrl.text.isEmpty || passwordCtrl.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter email & password',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      final response = await dio.post(
        '$baseUrl/login',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          'email': emailCtrl.text.trim(),
          'password': passwordCtrl.text.trim(),
        },
      );

      if (response.data['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', response.data['token']);
        await prefs.setString('name', response.data['user']['name']);

        // DEBUG - baad mein hata dena
        final savedToken = prefs.getString('token');
        print('✅ Token saved: $savedToken');

        Get.offAllNamed('/mosque-list');
      }
    } on DioException catch (e) {
      Get.snackbar(
        'Error',
        e.response?.data['message'] ?? 'Login failed!',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}
