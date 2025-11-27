import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'network_constants.dart';

class EventService {
  /// Timeout duration (now 30 seconds)
  static const Duration timeoutDuration = Duration(seconds: 30);

  /// Helper to log
  static void log(String message) {
    print("🔹 [EventService] $message");
  }

  /// Fetch all events
  static Future<List<dynamic>> fetchAllEvents() async {
    final url = Uri.parse('${NetworkConstants.baseUrl}/events');
    log("Fetching all events from $url");

    try {
      final response = await http
          .get(url, headers: NetworkConstants.headers)
          .timeout(timeoutDuration);

      log("Response Status: ${response.statusCode}");
      log("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to fetch events: ${response.body}');
      }
    } on TimeoutException {
      log("⚠️ Timeout occurred while fetching all events");
      throw Exception('Request timed out. Please check your connection.');
    } catch (e, s) {
      log("🔥 Exception while fetching all events: $e");
      log("StackTrace: $s");
      throw Exception('An error occurred: $e');
    }
  }

  /// Fetch events for a specific student
  static Future<List<dynamic>> fetchStudentEvents(String studentId) async {
    final url = Uri.parse('${NetworkConstants.baseUrl}/events/my/$studentId');

    log("Fetching student events for ID: $studentId");

    try {
      final response = await http
          .get(url, headers: NetworkConstants.headers)
          .timeout(timeoutDuration);

      log("Response Status: ${response.statusCode}");
      log("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load student events: ${response.body}');
      }
    } on TimeoutException {
      log("⚠️ Timeout occurred while fetching student events");
      throw Exception('Request timed out while fetching student events.');
    } catch (e, s) {
      log("🔥 Exception while fetching student events: $e");
      log("StackTrace: $s");
      throw Exception('An error occurred: $e');
    }
  }

  /// Fetch events created by a lecturer
  static Future<List<dynamic>> fetchLecturerEvents(String lecturerId) async {
    final url = Uri.parse(
      '${NetworkConstants.baseUrl}/events/lecturer/$lecturerId',
    );

    log("Fetching lecturer events for ID: $lecturerId");

    try {
      final response = await http
          .get(url, headers: NetworkConstants.headers)
          .timeout(timeoutDuration);

      log("Response Status: ${response.statusCode}");
      log("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load lecturer events: ${response.body}');
      }
    } on TimeoutException {
      log("⚠️ Timeout occurred while fetching lecturer events");
      throw Exception('Request timed out while fetching lecturer events.');
    } catch (e, s) {
      log("🔥 Exception while fetching lecturer events: $e");
      log("StackTrace: $s");
      throw Exception('An error occurred: $e');
    }
  }

  /// Create a new event
  /// Create a new event
  static Future<Map<String, dynamic>> createEvent(
    String lecturerId,
    String courseName,
    String date,
    String startTime,
    String endTime,
  ) async {
    final url = Uri.parse('${NetworkConstants.baseUrl}/events/create');

    final Map<String, dynamic> eventData = {
      'lecturerId': lecturerId,
      'courseName': courseName,
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
    };

    log("📤 Creating event: $eventData");

    try {
      final response = await http
          .post(
            url,
            headers: NetworkConstants.headers,
            body: jsonEncode(eventData),
          )
          .timeout(timeoutDuration);

      log("📥 Status: ${response.statusCode}");
      log("📥 Body: ${response.body}");

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create event: ${response.body}');
      }
    } on TimeoutException {
      throw Exception('Request timed out while creating event.');
    } catch (e) {
      throw Exception('Error creating event: $e');
    }
  }

  /// Join event
  static Future<Map<String, dynamic>> joinEvent(
    String eventId,
    String studentId,
  ) async {
    final url = Uri.parse(
      '${NetworkConstants.baseUrl}/events/$eventId/register',
    );
    log("Joining event $eventId for student $studentId");

    try {
      final response = await http
          .post(
            url,
            headers: NetworkConstants.headers,
            body: jsonEncode({'studentId': studentId}),
          )
          .timeout(timeoutDuration);

      log("Response Status: ${response.statusCode}");
      log("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to join event: ${response.body}');
      }
    } on TimeoutException {
      log("Timeout occurred while joining event");
      throw Exception('Request timed out while joining event.');
    } catch (e, s) {
      log(" Exception while joining event: $e");
      log("StackTrace: $s");
      throw Exception('An error occurred: $e');
    }
  }

  /// Leave event
  static Future<Map<String, dynamic>> leaveEvent(
    String eventId,
    String studentId,
  ) async {
    final url = Uri.parse(
      '${NetworkConstants.baseUrl}/events/$eventId/unregister',
    );
    log("Leaving event $eventId for student $studentId");

    try {
      final response = await http
          .post(
            url,
            headers: NetworkConstants.headers,
            body: jsonEncode({'studentId': studentId}),
          )
          .timeout(timeoutDuration);

      log("Response Status: ${response.statusCode}");
      log("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to leave event: ${response.body}');
      }
    } on TimeoutException {
      log("⚠️ Timeout occurred while leaving event");
      throw Exception('Request timed out while leaving event.');
    } catch (e, s) {
      log("🔥 Exception while leaving event: $e");
      log("StackTrace: $s");
      throw Exception('An error occurred: $e');
    }
  }

  /// Generate QR code for a specific event
  static Future<String> generateQrForEvent(String eventId) async {
    final url = Uri.parse(
      '${NetworkConstants.baseUrl}/event/$eventId/generate-qr',
    );
    log("Generating QR code for event $eventId");

    try {
      final response = await http
          .get(url, headers: NetworkConstants.headers)
          .timeout(timeoutDuration);

      log("Response Status: ${response.statusCode}");
      log("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['qrCode'] ?? '';
      } else {
        throw Exception('Failed to generate QR code: ${response.body}');
      }
    } on TimeoutException {
      log("⚠️ Timeout occurred while generating QR code");
      throw Exception('Request timed out while generating QR code.');
    } catch (e, s) {
      log("🔥 Exception while generating QR code: $e");
      log("StackTrace: $s");
      throw Exception('An error occurred: $e');
    }
  }

  /// Mark attendance for scanned event
  static Future<Map<String, dynamic>> scanEvent({
    required String eventId,
    required String studentId,
    required String qrContent, // <-- add this
  }) async {
    final url = Uri.parse('${NetworkConstants.baseUrl}/events/$eventId/scan');
    log(
      "Marking attendance for student $studentId on event $eventId with QR: $qrContent",
    );

    try {
      final response = await http
          .post(
            url,
            headers: NetworkConstants.headers,
            body: jsonEncode({
              'studentId': studentId,
              'qrContent': qrContent, // <-- include qrContent
            }),
          )
          .timeout(timeoutDuration);

      log("Response Status: ${response.statusCode}");
      log("Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to mark attendance: ${response.body}');
      }
    } on TimeoutException {
      throw Exception('Request timed out while marking attendance.');
    } catch (e, s) {
      log("🔥 Exception while scanning event: $e");
      log("StackTrace: $s");
      throw Exception('An error occurred: $e');
    }
  }
}
