import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrcode_app/resources/Screens/scan_qr_page.dart';
import 'package:qrcode_app/resources/widgets/notification_tile.dart';
import 'package:qrcode_app/style/colours.dart';
import '../../controllers/auth_controllers.dart';
import '../../controllers/event_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final EventController eventC = Get.put(EventController());
  final AuthController authC = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    // Fetch student events only once
    eventC.getStudentEvents();
  }

  @override
  Widget build(BuildContext context) {
    final user = authC.user;
    final userName = user?['name'] ?? 'User';
    final userImage = user?['profileImage'];

    // Determine greeting
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good morning';
    } else if (hour < 18) {
      greeting = 'Good afternoon';
    } else {
      greeting = 'Good evening';
    }

    ImageProvider avatarImage;
    if (userImage != null && userImage.toString().isNotEmpty) {
      if (userImage.toString().startsWith('http')) {
        avatarImage = NetworkImage(userImage);
      } else {
        avatarImage = FileImage(File(userImage)) as ImageProvider;
      }
    } else {
      avatarImage =
          const AssetImage(
                "assets/images/—Pngtree—user vector avatar_4830521.png",
              )
              as ImageProvider;
    }
    return Scaffold(
      backgroundColor: Colours.backgroundLightGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          "$greeting, $userName",
          style: const TextStyle(
            color: Colors.black,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Profile avatar
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Colors.grey,
              backgroundImage: avatarImage,
            ),
          ),

          // Sign Out button
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => eventC.getStudentEvents(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔹 QR Code Section
              Center(
                child: Container(
                  width: 350,
                  height: 220,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF007F5F), Color(0xFF007F5F)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.qr_code, size: 40, color: Colors.white),
                      const SizedBox(height: 12),
                      const Text(
                        "Scan QR to Mark Attendance",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Tap to open camera and scan QR code",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF007F5F),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ScanQrPage(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.camera_alt_rounded,
                          size: 20,
                          color: Color(0xFF007F5F),
                        ),
                        label: const Text(
                          "Scan Now",
                          style: TextStyle(color: Color(0xFF007F5F)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              /// 🔹 Section Header
              Row(
                children: const [
                  Text(
                    "My Courses",
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Spacer(),
                  Text(
                    "View All",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF007F5F),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              /// 🔹 Courses List Section
              Obx(() {
                if (eventC.isLoading.value) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: CircularProgressIndicator(
                        color: Color(0xFF007F5F),
                      ),
                    ),
                  );
                }

                if (eventC.errorMessage.isNotEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        eventC.errorMessage.value,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }

                if (eventC.events.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        "No courses found yet.",
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: eventC.events.length,
                  itemBuilder: (context, index) {
                    final e = eventC.events[index];
                    return NotificationTile(
                      attendance: e["attendanceStatus"] ?? "N/A",
                      color:
                          e["attendanceStatus"] == "Attended"
                              ? Colors.green
                              : Colors.red,
                      title: e["courseName"] ?? "Unknown",
                      subtitle: e["date"] ?? "",
                      time: e["startTime"] ?? "",
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
