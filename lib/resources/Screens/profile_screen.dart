import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../../services/route_names.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Helper to get user from Hive
  Map<String, dynamic>? get user {
    final box = Hive.box('authBox');
    final userData = box.get('user');
    if (userData == null) return null;
    return Map<String, dynamic>.from(userData);
  }

  @override
  Widget build(BuildContext context) {
    final userData = user;

    final String name = userData?['name'] ?? 'John Doe';
    final String email = userData?['email'] ?? 'johndoe@example.com';
    final String role = userData?['role'] ?? 'Student';
    final String? profileImagePath =
        userData?['profileImage']; // local path or null

    ImageProvider profileImage;

    if (profileImagePath != null && File(profileImagePath).existsSync()) {
      profileImage = FileImage(File(profileImagePath));
    } else {
      // fallback to network avatar
      profileImage = const NetworkImage("https://i.pravatar.cc/150?img=3");
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile picture + edit button
          Center(
            child: Stack(
              children: [
                CircleAvatar(radius: 45, backgroundImage: profileImage),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      Get.snackbar(
                        "Info",
                        "Profile image update not implemented yet.",
                      );
                    },
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.green,
                      child: const Icon(
                        Icons.camera_alt,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Personal Info Section
          _buildSection(
            title: "Personal Information",
            children: [
              _buildTile(
                icon: Icons.person,
                title: "Full Name",
                subtitle: name,
                iconColor: Colors.green,
                bgColor: Colors.teal.shade50,
              ),
              _buildTile(
                icon: Icons.email,
                title: "Email Address",
                subtitle: email,
                iconColor: Colors.green,
                bgColor: Colors.teal.shade50,
              ),
              _buildTile(
                icon: Icons.school,
                title: "Role",
                subtitle: role,
                iconColor: Colors.green,
                bgColor: Colors.teal.shade50,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "Active",
                    style: TextStyle(color: Colors.green[700], fontSize: 12),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Settings Section
          _buildSection(
            title: "Settings",
            children: [
              _buildTile(
                icon: Icons.lock,
                title: "Change Password",
                subtitle: "Update your account password",
                iconColor: Colors.blue,
                bgColor: Colors.blue.shade50,
              ),
              _buildTile(
                icon: Icons.notifications,
                title: "Notifications",
                subtitle: "Manage notification preferences",
                iconColor: Colors.orange,
                bgColor: Colors.orange.shade50,
              ),
              _buildTile(
                icon: Icons.shield,
                title: "Privacy & Security",
                subtitle: "Manage your privacy settings",
                iconColor: Colors.purple,
                bgColor: Colors.purple.shade50,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Support Section
          _buildSection(
            title: "Support",
            children: [
              _buildTile(
                icon: Icons.help,
                title: "Help Center",
                subtitle: "Get help and support",
                iconColor: Colors.green,
                bgColor: Colors.green.shade50,
              ),
              _buildTile(
                icon: Icons.support_agent,
                title: "Contact Support",
                subtitle: "Reach out to our team",
                iconColor: Colors.red,
                bgColor: Colors.red.shade50,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Sign Out Button
          Center(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              onPressed: () async {
                final box = Hive.box('authBox');
                await box.clear();
                Get.offAllNamed(Routes.login);
              },
              icon: const Icon(Icons.logout),
              label: const Text("Sign Out"),
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget for section card
  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  // Helper widget for list items
  Widget _buildTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    required Color iconColor,
    required Color bgColor,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: trailing ?? const Icon(Icons.chevron_right),
    );
  }
}
