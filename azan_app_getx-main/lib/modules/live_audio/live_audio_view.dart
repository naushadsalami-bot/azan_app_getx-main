import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import 'live_audio_controller.dart';

class LiveAudioView extends StatelessWidget {
  const LiveAudioView({super.key});

  @override
  Widget build(BuildContext context) {
    // final controller = Get.find<LiveAudioController>();
    final controller = Get.put(LiveAudioController());

    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Audio"),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1BAA9E), Color(0xFF1B7FAA)],
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// 🔊 LIVE AUDIO CARD
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Obx(
                      () => Text(
                        "${controller.masjidName.value} - Live Audio",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Currently streaming audio from the mosque.",
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 20),

                    /// AUDIO CIRCLE
                    Obx(
                      () => Container(
                        height: 120,
                        width: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: controller.isPlaying.value
                              ? Colors.green.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                        ),
                        child: Icon(
                          controller.isPlaying.value
                              ? Icons.volume_up
                              : Icons.volume_off,
                          color: controller.isPlaying.value
                              ? Colors.green
                              : Colors.grey,
                          size: 40,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    /// PLAY / PAUSE
                    Obx(
                      () => IconButton(
                        iconSize: 40,
                        icon: Icon(
                          controller.isPlaying.value
                              ? Icons.pause
                              : Icons.play_arrow,
                        ),
                        onPressed: () {
                          if (controller.isPlaying.value) {
                            _showPauseConfirmDialog();
                          } else {
                            controller.togglePlay();
                          }
                        },
                      ),
                    ),

                    /// PROGRESS BAR
                    const SizedBox(height: 8),
                    Row(
                      children: const [
                        Text("0:00"),
                        Expanded(child: Slider(value: 0.0, onChanged: null)),
                        Text("∞"),
                      ],
                    ),

                    /// LIVE BADGE
                    const Align(
                      alignment: Alignment.centerRight,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: 10, color: Colors.green),
                          SizedBox(width: 4),
                          Text("Live", style: TextStyle(color: Colors.green)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// 📅 UPCOMING STREAMS
            _sectionCard(
              title: "Upcoming Audio Streams",
              child: Column(
                children: const [
                  _UpcomingItem("Fajr Prayer", "Tomorrow 5:30 AM"),
                  _UpcomingItem("Dhuhr Prayer", "Tomorrow 1:00 PM"),
                  _UpcomingItem("Asr Prayer", "Tomorrow 4:30 PM"),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// 🔔 UPDATE AZAN ALERT
            _sectionCard(
              title: "Update Azan Alert",
              child: Obx(
                () => Column(
                  children: [
                    _azanSwitch("All Azan Alert", controller.allAzan),
                    _azanSwitch("Fajr", controller.fajr),
                    _azanSwitch("Dhuhr", controller.dhuhr),
                    _azanSwitch("Asr", controller.asr),
                    _azanSwitch("Maghrib", controller.maghrib),
                    _azanSwitch("Isha", controller.isha),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: 120,
                      height: 40,
                      child: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1BAA9E),
                        ),
                        child: const Text("Update"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            /// 🎧 AUDIO STREAMING QUALITY
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Center(
                      child: Text(
                        "Audio Streaming Quality",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(
                      () => _qualityOption(
                        title: "High Quality (320 kbps)",
                        subtitle: "Best for clear sound, uses more data.",
                        value: "high",
                        groupValue: controller.audioQuality.value,
                        onTap: () => controller.setQuality("high"),
                      ),
                    ),
                    Obx(
                      () => _qualityOption(
                        title: "Standard Quality (128 kbps)",
                        subtitle: "Good balance of sound and data usage.",
                        value: "standard",
                        groupValue: controller.audioQuality.value,
                        onTap: () => controller.setQuality("standard"),
                      ),
                    ),
                    Obx(
                      () => _qualityOption(
                        title: "Low Quality (64 kbps)",
                        subtitle: "Saves data, suitable for poor connections.",
                        value: "low",
                        groupValue: controller.audioQuality.value,
                        onTap: () => controller.setQuality("low"),
                      ),
                    ),
                    Obx(
                      () => _qualityOption(
                        title: "Auto-adjust Quality",
                        subtitle:
                            "Adjusts quality based on network conditions.",
                        value: "auto",
                        groupValue: controller.audioQuality.value,
                        onTap: () => controller.setQuality("auto"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPauseConfirmDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Pause Session Confirm",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                "Are you sure you want to pause the session?",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _dialogButton(
                      text: "Cancel",
                      onTap: () => Get.back(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _dialogButton(
                      text: "Pause Session",
                      onTap: () {
                        Get.back();
                        Get.find<LiveAudioController>().togglePlay();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dialogButton({required String text, required VoidCallback onTap}) {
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
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _qualityOption({
    required String title,
    required String subtitle,
    required String value,
    required String groupValue,
    required VoidCallback onTap,
  }) {
    final bool selected = value == groupValue;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 24,
              width: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: selected ? AppColors.gradient : null,
                border: Border.all(
                  color: selected ? Colors.transparent : Colors.grey,
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _sectionCard({required String title, required Widget child}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }

  static Widget _azanSwitch(String title, RxBool value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title),
        Switch(
          value: value.value,
          activeColor: Colors.green,
          onChanged: (v) => value.value = v,
        ),
      ],
    );
  }
}

class _UpcomingItem extends StatelessWidget {
  final String title;
  final String time;

  const _UpcomingItem(this.title, this.time);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.calendar_month, color: Colors.green),
      title: Text(title),
      subtitle: Text(time),
    );
  }
}
