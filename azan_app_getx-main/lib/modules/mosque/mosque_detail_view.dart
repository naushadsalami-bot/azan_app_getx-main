import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_colors.dart';
import '../../routes/listener_app_routes.dart';
import 'mosque_controller.dart';

class MosqueDetailView extends GetView<MosqueController> {
  const MosqueDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final mosque = controller.selectedMosque;

    return Scaffold(
      backgroundColor: Colors.white70,
      appBar: AppBar(
        title: const Text(
          "Mosque Details",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradient),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// 🔹 Main Details Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Title
                  Center(
                    child: Text(
                      mosque['name'] ?? 'SUFI E HIND EIDGAH',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  /// Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      mosque['image'] ??
                          "https://images.unsplash.com/photo-1588072432836-e10032774350",
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),

                  const SizedBox(height: 14),

                  /// Address
                  Text(
                    mosque['address'] ??
                        "JVHC+V82, Ganesh Nagar, Dighi, Pimpri-Chinchwad",
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),

                  const SizedBox(height: 12),

                  /// Details
                  _infoRow(
                    "Opening Hours:",
                    mosque['timing'] ?? "6:00 AM - 10:00 PM",
                  ),
                  _infoRow("Capacity:", mosque['capacity'] ?? "500 people"),
                  _infoRow(
                    "Facilities:",
                    mosque['facilities'] ?? "Parking, Wudu Area, Prayer Mats",
                  ),

                  const SizedBox(height: 18),

                  /// Button
                  InkWell(
                    onTap: () {
                      _showAzanSettings(context);
                    },
                    child: Container(
                      width: double.infinity,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Text(
                          "Get Azan Alert",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// 🔹 About Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "About This Mosque",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Sufi E Hind Eidgah is a revered mosque located in the heart "
                    "of Ganesh Nagar. It serves as a spiritual hub for the local "
                    "community, offering daily prayers, Friday sermons, and "
                    "various religious classes. The mosque is known for its "
                    "peaceful ambience and welcoming environment.",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAzanSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return const AzanSettingsSheet();
      },
    );
  }

  /// 🔹 Reusable info row
  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 13, color: Colors.black),
          children: [
            TextSpan(
              text: "$title ",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class AzanSettingsSheet extends StatefulWidget {
  const AzanSettingsSheet({super.key});

  @override
  State<AzanSettingsSheet> createState() => _AzanSettingsSheetState();
}

class _AzanSettingsSheetState extends State<AzanSettingsSheet> {
  bool all = true;
  bool fajr = true;
  bool dhuhr = true;
  bool asr = true;
  bool maghrib = true;
  bool isha = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Azan Alert Settings",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const SizedBox(height: 10),

          _buildSwitch("All Azan Alert", all, (val) {
            setState(() {
              all = val;
              fajr = val;
              dhuhr = val;
              asr = val;
              maghrib = val;
              isha = val;
            });
          }),

          _buildSwitch("Fajr", fajr, (val) {
            setState(() => fajr = val);
          }),

          _buildSwitch("Dhuhr", dhuhr, (val) {
            setState(() => dhuhr = val);
          }),

          _buildSwitch("Asr", asr, (val) {
            setState(() => asr = val);
          }),

          _buildSwitch("Maghrib", maghrib, (val) {
            setState(() => maghrib = val);
          }),

          _buildSwitch("Isha", isha, (val) {
            setState(() => isha = val);
          }),

          const SizedBox(height: 20),

          /// Proceed Button
          InkWell(
            onTap: () {
              Get.toNamed(AppRoutes.liveAudio);
            },
            child: Container(
              width: 150,
              height: 45,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text(
                  "Proceed",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildSwitch(String title, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Switch(value: value, activeColor: Colors.green, onChanged: onChanged),
        ],
      ),
    );
  }
}
