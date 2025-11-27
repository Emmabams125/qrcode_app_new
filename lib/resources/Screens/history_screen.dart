import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/event_controller.dart';
import '../widgets/notification_tile.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final EventController eventC = Get.put(EventController());
  final RxString selectedFilter = "All".obs;

  @override
  void initState() {
    super.initState();
    eventC.getStudentEvents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Attendance History',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () => eventC.getStudentEvents(),
        child: Obx(() {
          if (eventC.isLoading.value) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF007F5F)),
            );
          }

          if (eventC.errorMessage.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  eventC.errorMessage.value,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (eventC.events.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  "No attendance history found yet.",
                  style: TextStyle(color: Colors.black54),
                ),
              ),
            );
          }

          // ✅ Count stats
          final attendedCount =
              eventC.events
                  .where((e) => e["attendanceStatus"] == "Attended")
                  .length;
          final missedCount =
              eventC.events
                  .where((e) => e["attendanceStatus"] != "Attended")
                  .length;

          // ✅ Filter data
          List filteredEvents;
          if (selectedFilter.value == "All") {
            filteredEvents = eventC.events;
          } else if (selectedFilter.value == "Attended") {
            filteredEvents =
                eventC.events
                    .where((e) => e["attendanceStatus"] == "Attended")
                    .toList();
          } else {
            filteredEvents =
                eventC.events
                    .where((e) => e["attendanceStatus"] != "Attended")
                    .toList();
          }

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              // 🔹 Top Summary Cards
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: "Attended",
                      count: attendedCount,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      title: "Missed",
                      count: missedCount,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 🔹 New Filter Bar (Segmented Control)
              Obx(
                () => Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children:
                        ["All", "Attended", "Missed"].map((filter) {
                          final isSelected = selectedFilter.value == filter;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => selectedFilter.value = filter,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      isSelected
                                          ? Colors.white
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow:
                                      isSelected
                                          ? [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.05,
                                              ),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                          : [],
                                ),
                                child: Center(
                                  child: Text(
                                    filter,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color:
                                          isSelected
                                              ? Colors.black
                                              : Colors.grey.shade600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 🔹 Filtered List
              if (filteredEvents.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: Text(
                      "No records found for this filter.",
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                )
              else
                ...filteredEvents.map((e) {
                  final status = e["attendanceStatus"] ?? "N/A";
                  final color =
                      status == "Attended"
                          ? Colors.green
                          : status == "Late"
                          ? Colors.orange
                          : Colors.red;

                  return NotificationTile(
                    color: color,
                    title: e["courseName"] ?? "Unknown",
                    subtitle: e["date"] ?? "",
                    time: "${e["startTime"] ?? ""} - ${e["endTime"] ?? ""}",
                    attendance: status,
                    moreInfo: e["location"] ?? "Marked via QR code",
                  );
                }).toList(),
            ],
          );
        }),
      ),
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
        border: Border.all(color: color, width: 1),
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
}
