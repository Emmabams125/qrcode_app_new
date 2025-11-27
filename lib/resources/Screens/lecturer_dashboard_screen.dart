import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qrcode_app/controllers/event_controller.dart';
import 'package:qrcode_app/controllers/auth_controllers.dart';
import 'package:qrcode_app/style/colours.dart';
import '../../services/route_names.dart';
import '../widgets/custom_app_button.dart';
import '../widgets/class_tile.dart';

class LecturerDashboardScreen extends StatefulWidget {
  const LecturerDashboardScreen({super.key});

  @override
  State<LecturerDashboardScreen> createState() =>
      _LecturerDashboardScreenState();
}

class _LecturerDashboardScreenState extends State<LecturerDashboardScreen> {
  final EventController eventC = Get.put(EventController());
  final AuthController authC = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    eventC.getLecturerEvents();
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
      body: Obx(() {
        if (eventC.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF007F5F)),
          );
        }

        if (eventC.errorMessage.isNotEmpty) {
          return Center(
            child: Text(
              eventC.errorMessage.value,
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        if (eventC.events.isEmpty) {
          return const Center(
            child: Text(
              "No course history found yet.",
              style: TextStyle(color: Colors.black54),
            ),
          );
        }

        final totalClasses = eventC.events.length;
        final totalStudents = eventC.events.fold<int>(0, (sum, event) {
          final students = event["students"] as List<dynamic>? ?? [];
          return sum + students.length;
        });

        return RefreshIndicator(
          onRefresh: () => eventC.getLecturerEvents(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: "Active Classes",
                      count: totalClasses,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      title: "Total Students",
                      count: totalStudents,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              CustomAppButton(
                onTap: () {
                  Get.toNamed("/create-event");
                },
                text: "Register New Event",
              ),
              const SizedBox(height: 30),
              const Text(
                "Upcoming Classes",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              ...eventC.events.map((event) {
                final title = event["courseName"] ?? "No title";
                final description = event["description"] ?? "No description";
                final dateString =
                    event["date"] ?? DateTime.now().toIso8601String();
                final startTime = event["startTime"] ?? "00:00";
                final endTime = event["endTime"] ?? "00:00";
                final studentsList = event["students"] as List<dynamic>? ?? [];

                DateTime parsedDate;
                try {
                  parsedDate = DateTime.parse(dateString);
                } catch (_) {
                  parsedDate = DateTime.now();
                }

                final durationMinutes = calculateDuration(startTime, endTime);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ClassTile(
                    title: title,
                    subtitle: description,
                    date: parsedDate,
                    duration: durationMinutes,
                    students: studentsList.length,
                    onQrTap: () async {
                      final qrResponse = await eventC.generateQrForEvent(
                        event["_id"],
                      );

                      // ✅ Add this line to debug
                      print(
                        "Generated QR content: $qrResponse",
                      ); // should match _id

                      if (qrResponse != null && qrResponse.isNotEmpty) {
                        _showQrCodeDialog(qrResponse);
                      } else {
                        Get.snackbar("Error", "QR code not available");
                      }
                    },

                    onViewDetails: () {
                      Get.toNamed(Routes.eventDetailsPage, arguments: event);
                    },
                  ),
                );
              }).toList(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Column(
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  int calculateDuration(String startTime, String endTime) {
    try {
      final start = TimeOfDay(
        hour: int.parse(startTime.split(":")[0]),
        minute: int.parse(startTime.split(":")[1].split(" ")[0]),
      );
      final end = TimeOfDay(
        hour: int.parse(endTime.split(":")[0]),
        minute: int.parse(endTime.split(":")[1].split(" ")[0]),
      );

      int startMinutes = start.hour * 60 + start.minute;
      int endMinutes = end.hour * 60 + end.minute;

      int durationMinutes = endMinutes - startMinutes;
      return durationMinutes > 0 ? durationMinutes : 0;
    } catch (_) {
      return 0;
    }
  }

  void _showQrCodeDialog(String qrData) {
    // Remove the "data:image/png;base64," part
    String cleanBase64 = qrData.replaceFirst("data:image/png;base64,", "");
    final qrBytes = base64Decode(cleanBase64);

    showDialog(
      context: context,
      builder: (context) {
        final size = MediaQuery.of(context).size.width * 0.7;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Event QR Code",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                QrImageView(
                  data: qrData, // the eventId passed to the dialog
                  version: QrVersions.auto,
                  size: 250,
                  backgroundColor: Colors.white,
                ),

                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.download),
                      onPressed: () => _saveQrToFile(qrBytes),
                    ),
                    IconButton(
                      icon: const Icon(Icons.share),
                      onPressed: () => _shareQrFile(qrBytes),
                    ),
                    IconButton(
                      icon: const Icon(Icons.print),
                      onPressed: () => _printQr(qrBytes),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveQrToFile(Uint8List qrBytes) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File("${dir.path}/event_qr.png");
      await file.writeAsBytes(qrBytes);
      Get.snackbar("Success", "QR Code saved to ${dir.path}");
    } catch (e) {
      Get.snackbar("Error", "Failed to save QR: $e");
    }
  }

  Future<void> _shareQrFile(Uint8List qrBytes) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File("${dir.path}/event_qr.png");
      await file.writeAsBytes(qrBytes);
      await Share.shareFiles([file.path], text: "Event QR Code");
    } catch (e) {
      Get.snackbar("Error", "Failed to share QR: $e");
    }
  }

  Future<void> _printQr(Uint8List qrBytes) async {
    try {
      await Printing.layoutPdf(onLayout: (format) async => qrBytes);
    } catch (e) {
      Get.snackbar("Error", "Failed to print QR: $e");
    }
  }
}
