import 'package:azan_app_getx/routes/listener_app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import 'mosque_controller.dart';

class MosqueListView extends GetView<MosqueController> {
  const MosqueListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Nearby Mosque",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradient),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.mosques.isEmpty) {
          return const Center(child: Text('Koi Masjid nahi mili!'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              "If you can't find the mosque according to the predefined area, "
              "then search for the mosque by selecting area by kilometers from below.",
              style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.4),
            ),
            const SizedBox(height: 16),

            ...controller.mosques.map(
              (mosque) => _mosqueCard(
                name: mosque['name'],
                address: mosque['address'],
                distance: mosque['distance'],
                hasLive: mosque['isLive'] ?? false,
                onTap: () => controller.openMosqueDetails(mosque),
                onLiveTap: () => controller.goToLiveAudio(mosque),
              ),
            ),
          ],
        );
      }),
    );
  }
}

Widget _mosqueCard({
  required String name,
  required String address,
  required String distance,
  required bool hasLive,
  required VoidCallback onTap,
  required VoidCallback onLiveTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    distance,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  const Text(
                    "Km",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            address,
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          ),

          // Live badge
          if (hasLive) ...[
            const SizedBox(height: 6),
            Row(
              children: const [
                Icon(Icons.circle, size: 10, color: Colors.green),
                SizedBox(width: 4),
                Text(
                  'Live Now',
                  style: TextStyle(color: Colors.green, fontSize: 12),
                ),
              ],
            ),
          ],

          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _GradientButton(
                  text: hasLive ? "Join Live" : "Get Azan Alert",
                  onTap: hasLive ? onLiveTap : onTap,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _GradientButton(text: "Get Directions", onTap: () {}),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _GradientButton({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: AppColors.gradient,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
