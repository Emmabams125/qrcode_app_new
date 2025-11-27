import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qrcode_app/services/event_service.dart';
import 'package:qrcode_app/style/colours.dart';
import '../widgets/custom_app_button.dart';
import 'package:hive/hive.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  String? studentId;
  String? selectedCourse;
  bool _isLoading = true;
  bool _isRegistering = false;

  final RxList<Map<String, dynamic>> _availableCourses =
      <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> _registeredCourses =
      <Map<String, dynamic>>[].obs;

  @override
  void initState() {
    super.initState();
    _initUserAndLoadData();
  }

  Future<void> _initUserAndLoadData() async {
    try {
      final box = await Hive.openBox('authBox');
      studentId = box.get('userId');
      if (studentId == null) {
        Get.snackbar('Error', 'User ID not found. Please log in again.');
        return;
      }
      await _loadCourses();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load user data: $e');
    }
  }

  Future<void> _loadCourses() async {
    setState(() => _isLoading = true);
    try {
      // Increased timeout for slower connections
      final all = await EventService.fetchAllEvents();
      final mine = await EventService.fetchStudentEvents(studentId!);

      _availableCourses.assignAll(List<Map<String, dynamic>>.from(all));
      _registeredCourses.assignAll(List<Map<String, dynamic>>.from(mine));
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _registerCourse(Map<String, dynamic> course) async {
    if (studentId == null) {
      Get.snackbar('Error', 'No student ID found.');
      return;
    }

    setState(() => _isRegistering = true);
    try {
      await EventService.joinEvent(course['_id'], studentId!);
      Get.snackbar(
        'Success',
        'You have successfully registered for ${course['title']}',
      );
      await _loadCourses();
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      setState(() => _isRegistering = false);
    }
  }

  Future<void> _unregisterCourse(String eventId, String title) async {
    try {
      await EventService.leaveEvent(eventId, studentId!);
      Get.snackbar('Removed', '$title has been unregistered.');
      await _loadCourses();
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  // 🔹 Bottom sheet for selecting a course
  // 🔹 Full-screen bottom sheet for selecting a course
  void _showCourseSelectionSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        height:
            MediaQuery.of(context).size.height * 0.9, // 🧩 90% of screen height
        decoration: BoxDecoration(
          color: Colours.backgroundWhite,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Small grab handle
            Container(
              width: 60,
              height: 5,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(3),
              ),
            ),

            const Text(
              'Select a Course',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),

            Expanded(
              child: Obx(() {
                if (_availableCourses.isEmpty) {
                  return const Center(
                    child: Text(
                      'No available courses found.',
                      style: TextStyle(fontSize: 16),
                    ),
                  );
                }

                return ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: _availableCourses.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final course = _availableCourses[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      title: Text(
                        course['courseName'] ?? 'Untitled Course',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        course['date'] ?? '',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                      ),
                      onTap: () {
                        setState(() {
                          selectedCourse = course['_id'].toString();
                        });
                        Get.back();
                      },
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colours.backgroundWhite),
      backgroundColor: Colours.backgroundWhite,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔹 Top Section (Register New Course)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colours.backgroundWhite,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Register New Course',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 🔹 Course Selector
                  GestureDetector(
                    onTap: () {
                      _showCourseSelectionSheet(context);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colours.backgroundLightGrey,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              selectedCourse == null
                                  ? 'Select a course'
                                  : _availableCourses
                                      .firstWhere(
                                        (c) =>
                                            c['_id'].toString() ==
                                            selectedCourse,
                                        orElse:
                                            () => {'title': 'Unknown Course'},
                                      )['courseName']
                                      .toString(),
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 16,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Colors.black54,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 🔹 Register Button
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colours.primaryGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: CustomAppButton(
                      text:
                          _isRegistering ? 'Registering...' : 'Register Course',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      onTap:
                          _isRegistering
                              ? null
                              : () {
                                if (selectedCourse != null) {
                                  final selected = _availableCourses.firstWhere(
                                    (c) =>
                                        c['_id'].toString() == selectedCourse,
                                  );
                                  _registerCourse(selected);
                                } else {
                                  Get.snackbar(
                                    'Error',
                                    'Please select a course.',
                                  );
                                }
                              },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 🔹 Registered Courses
            Expanded(
              child:
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : Obx(() {
                        if (_registeredCourses.isEmpty) {
                          return const Center(
                            child: Text('No registered courses yet.'),
                          );
                        }

                        return ListView.separated(
                          itemCount: _registeredCourses.length,
                          separatorBuilder:
                              (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final course = _registeredCourses[index];
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colours.backgroundLightGrey,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      course['courseName'] ?? 'Untitled Course',

                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.redAccent,
                                    ),
                                    onPressed:
                                        () => _unregisterCourse(
                                          course['_id'].toString(),
                                          course['title'] ?? '',
                                        ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      }),
            ),
          ],
        ),
      ),
    );
  }
}
