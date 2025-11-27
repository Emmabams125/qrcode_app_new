import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import '../../controllers/event_controller.dart';

class ScanQrPage extends StatefulWidget {
  const ScanQrPage({super.key});

  static const path = '/scan-qr';

  @override
  State<ScanQrPage> createState() => _ScanQrPageState();
}

class _ScanQrPageState extends State<ScanQrPage> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  String? qrResult;
  bool isProcessing = false;
  bool hasScanned = false; // NEW flag

  final EventController eventC = Get.find<EventController>();

  @override
  void reassemble() {
    super.reassemble();
    if (mounted) {
      if (Theme.of(context).platform == TargetPlatform.android) {
        controller?.pauseCamera();
      }
      controller?.resumeCamera();
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Scan QR Code",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 300,
              decoration: BoxDecoration(
                color: const Color(0xFF9FD9C7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: QRView(
                  key: qrKey,
                  onQRViewCreated: _onQRViewCreated,
                  overlay: QrScannerOverlayShape(
                    borderColor: Colors.white.withOpacity(0.6),
                    borderRadius: 10,
                    borderLength: 20,
                    borderWidth: 4,
                    cutOutSize: 220,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 25),
            Expanded(
              child: Center(
                child:
                    qrResult == null
                        ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 20),
                            const Text(
                              'Position QR Code in Frame',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 15),
                            Text(
                              "Hold your device steady and align the QR code "
                              "within the frame. The scanner will automatically "
                              "detect and process the code.",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[700],
                                height: 1.3,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        )
                        : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Scanned Event ID:\n$qrResult",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            isProcessing
                                ? const CircularProgressIndicator(
                                  color: Color(0xFF007F5F),
                                )
                                : ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF007F5F),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: () async {
                                    if (qrResult != null &&
                                        qrResult!.isNotEmpty &&
                                        eventC.userId.isNotEmpty) {
                                      setState(() => isProcessing = true);
                                      await eventC.markAttendance(
                                        qrResult!,
                                        eventC.userId,
                                      );
                                      setState(() {
                                        isProcessing = false;
                                        qrResult = null;
                                      });
                                    }
                                  },
                                  icon: const Icon(Icons.check_circle_outline),
                                  label: const Text("Confirm Attendance"),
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

  void _onQRViewCreated(QRViewController controller) {
    setState(() => this.controller = controller);

    controller.scannedDataStream.listen((scanData) async {
      final studentId = eventC.userId;
      final scannedEventId = scanData.code;

      if (!isProcessing &&
          !hasScanned &&
          scannedEventId != null &&
          scannedEventId.isNotEmpty &&
          studentId.isNotEmpty) {
        setState(() {
          qrResult = scannedEventId;
          isProcessing = true;
          hasScanned = true; // mark as scanned
        });

        try {
          await eventC.markAttendance(scannedEventId, studentId);
          log(" Attendance marked for Event ID: $scannedEventId");
          Get.snackbar(
            "Success",
            "Attendance marked successfully",
            backgroundColor: Colors.green.withOpacity(0.8),
            colorText: Colors.white,
          );
        } catch (e) {
          log(" Error marking attendance: $e");
          Get.snackbar(
            "Error",
            "Failed to mark attendance",
            backgroundColor: Colors.red.withOpacity(0.8),
            colorText: Colors.white,
          );
        } finally {
          setState(() {
            isProcessing = false;
          });
        }
      }
    });
  }
}
