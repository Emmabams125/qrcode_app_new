import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../services/event_service.dart';

class EventController extends GetxController {
  var isLoading = false.obs;
  var events = [].obs;
  var errorMessage = ''.obs;

  String get userId {
    final box = Hive.box('authBox');
    return box.get('userId', defaultValue: '');
  }

  Future<bool> createEvent({
    required String courseName,
    required String date,
    required String startTime,
    required String endTime,
  }) async {
    if (userId.isEmpty) {
      errorMessage("User not logged in");
      return false;
    }

    try {
      print("🟦 Creating event...");
      isLoading(true);
      errorMessage('');

      final result = await EventService.createEvent(
        userId, // lecturerId
        courseName,
        date,
        startTime,
        endTime,
      );

      print("🟩 Event Created Successfully → ${result['event']}");
      return true;
    } catch (e) {
      errorMessage(e.toString());
      print("🔥 EventController createEvent error: $e");
      return false;
    } finally {
      isLoading(false);
    }
  }

  /// Fetch all events (for dropdown)
  Future<void> getAllEvents() async {
    try {
      print("🔹 [EventController] Fetching all events...");
      isLoading(true);
      errorMessage('');

      final result = await EventService.fetchAllEvents();
      events.assignAll(result);

      print(" [EventController] Events fetched successfully: ${events.length}");
    } catch (e, s) {
      errorMessage(e.toString());
      print(" [EventController] Error fetching all events: $e");
      print("StackTrace:\n$s");
    } finally {
      isLoading(false);
    }
  }

  /// Fetch student registered events
  Future<void> getStudentEvents() async {
    if (userId.isEmpty) {
      errorMessage('⚠️ User ID not found — please login again.');
      print("⚠️ [EventController] Missing userId in Hive");
      return;
    }

    try {
      print("🔹 [EventController] Fetching events for user $userId...");
      isLoading(true);
      errorMessage('');

      final result = await EventService.fetchStudentEvents(userId);
      events.assignAll(result);

      print("✅ [EventController] Student events fetched: ${events.length}");
    } catch (e, s) {
      errorMessage(e.toString());
      print("🔥 [EventController] Error fetching student events: $e");
      print("StackTrace:\n$s");
    } finally {
      isLoading(false);
    }
  }

  /// Fetch lecturer-created events
  Future<void> getLecturerEvents() async {
    if (userId.isEmpty) {
      errorMessage("⚠️ User ID not found — please login again.");
      print("[EventController] Missing lecturerId");
      return;
    }

    try {
      print("🔹 [EventController] Fetching lecturer events for $userId...");
      isLoading(true);
      errorMessage('');

      final result = await EventService.fetchLecturerEvents(userId);
      events.assignAll(result);

      print("✅ [EventController] Lecturer events fetched: ${events.length}");
    } catch (e, s) {
      errorMessage(e.toString());
      print("🔥 [EventController] Error fetching lecturer events: $e");
      print("StackTrace:\n$s");
    } finally {
      isLoading(false);
    }
  }

  /// Join event
  Future<void> joinEvent(String eventId) async {
    if (userId.isEmpty) {
      errorMessage('⚠️ User ID not found — please login again.');
      print("⚠️ [EventController] Missing userId for join");
      return;
    }

    try {
      print("🔹 [EventController] Joining event $eventId for user $userId...");
      isLoading(true);
      errorMessage('');

      await EventService.joinEvent(eventId, userId);
      await getStudentEvents(); // refresh after joining

      print("✅ [EventController] Successfully joined event $eventId");
    } catch (e, s) {
      errorMessage(e.toString());
      print("🔥 [EventController] Error joining event: $e");
      print("StackTrace:\n$s");
    } finally {
      isLoading(false);
    }
  }

  /// Leave event
  Future<void> leaveEvent(String eventId) async {
    if (userId.isEmpty) {
      errorMessage('⚠️ User ID not found — please login again.');
      print("⚠️ [EventController] Missing userId for leave");
      return;
    }

    try {
      print("🔹 [EventController] Leaving event $eventId for user $userId...");
      isLoading(true);
      errorMessage('');

      await EventService.leaveEvent(eventId, userId);
      await getStudentEvents();

      print("✅ [EventController] Successfully left event $eventId");
    } catch (e, s) {
      errorMessage(e.toString());
      print("🔥 [EventController] Error leaving event: $e");
      print("StackTrace:\n$s");
    } finally {
      isLoading(false);
    }
  }

  var qrCode = ''.obs;

  // EventController
  Future<String?> generateQrForEvent(String eventId) async {
    print("🔹 [EventController] Generating QR (local) for event $eventId...");
    return eventId; // QR will be generated in Flutter directly
  }

  Future<void> markAttendance(String eventId, String studentId) async {
    if (studentId.isEmpty) {
      errorMessage('⚠️ User ID not found — please login again.');
      return;
    }

    try {
      isLoading(true);
      errorMessage('');

      final result = await EventService.scanEvent(
        eventId: eventId,
        studentId: studentId,
        qrContent: eventId,
      );

      print("✅ Attendance marked: $result");
      Get.snackbar(
        "Success",
        "Attendance marked for ${result['courseName']}",
        backgroundColor: Colors.green.withOpacity(0.8),
        colorText: Colors.white,
      );
    } catch (e) {
      print("🔥 Error marking attendance: $e");
      Get.snackbar(
        "Error",
        e.toString(),
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading(false);
    }
  }
}
