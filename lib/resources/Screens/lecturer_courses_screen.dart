import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/event_controller.dart';
import '../../resources/widgets/custom_app_button.dart';

class LecturerCoursesScreen extends StatefulWidget {
  const LecturerCoursesScreen({super.key});

  @override
  State<LecturerCoursesScreen> createState() => _LecturerCoursesScreenState();
}

class _LecturerCoursesScreenState extends State<LecturerCoursesScreen> {
  final eventC = Get.find<EventController>();

  final TextEditingController courseNameCtrl = TextEditingController();
  final TextEditingController dateCtrl = TextEditingController();
  final TextEditingController startTimeCtrl = TextEditingController();
  final TextEditingController endTimeCtrl = TextEditingController();

  /// DATE PICKER
  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        dateCtrl.text = picked.toIso8601String().split("T")[0];
      });
    }
  }

  /// TIME PICKER
  Future<void> pickTime(TextEditingController controller) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        controller.text = picked.format(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Event"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// COURSE NAME
            const Text("Course Name", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            _greyTextField(
              controller: courseNameCtrl,
              hint: "Enter course name",
              icon: Icons.book_outlined,
            ),

            const SizedBox(height: 20),

            /// DATE
            const Text("Date", style: TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: pickDate,
              child: _greyPickerField(
                text: dateCtrl.text.isEmpty ? "Pick date" : dateCtrl.text,
                icon: Icons.calendar_today,
              ),
            ),

            const SizedBox(height: 20),

            /// TIME ROW
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Start Time", style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => pickTime(startTimeCtrl),
                        child: _greyPickerField(
                          text:
                              startTimeCtrl.text.isEmpty
                                  ? "Start Time"
                                  : startTimeCtrl.text,
                          icon: Icons.access_time,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("End Time", style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => pickTime(endTimeCtrl),
                        child: _greyPickerField(
                          text:
                              endTimeCtrl.text.isEmpty
                                  ? "End Time"
                                  : endTimeCtrl.text,
                          icon: Icons.access_time,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 40),

            /// BUTTON
            Obx(() {
              return CustomAppButton(
                text:
                    eventC.isLoading.value
                        ? "Please wait..."
                        : "Generate QR Code",
                onTap:
                    eventC.isLoading.value
                        ? null
                        : () async {
                          final success = await eventC.createEvent(
                            courseName: courseNameCtrl.text,
                            date: dateCtrl.text,
                            startTime: startTimeCtrl.text,
                            endTime: endTimeCtrl.text,
                          );

                          if (success) {
                            Get.snackbar(
                              "Success",
                              "Event created successfully",
                            );
                            Get.back();
                          }
                        },
              );
            }),
          ],
        ),
      ),
    );
  }

  // ------------------------------
  // GREY TEXTFIELD WIDGET
  // ------------------------------
  Widget _greyTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          hintText: hint,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 18,
          ),
        ),
      ),
    );
  }

  // ------------------------------
  // GREY PICKER FIELD (DATE & TIME)
  // ------------------------------
  Widget _greyPickerField({required String text, required IconData icon}) {
    return Container(
      height: 55,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(text, style: const TextStyle(fontSize: 15)),
          Icon(icon),
        ],
      ),
    );
  }
}
