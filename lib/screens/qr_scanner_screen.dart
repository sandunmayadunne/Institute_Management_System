import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import '../utils/ui_utils.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  bool _isProcessing = false;
  final MobileScannerController _scannerController = MobileScannerController();

  Future<void> _processBarcode(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final barcode = barcodes.first;
    if (barcode.rawValue == null) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      String rawData = barcode.rawValue!;
      Map<String, dynamic> data = jsonDecode(rawData);

      if (data['type'] == 'attendance' && data.containsKey('date')) {
        String qrDate = data['date'];
        
        // Ensure the QR date matches today's date
        String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
        
        if (qrDate != today) {
          throw Exception("This QR code is not for today ($today)!");
        }

        User? user = FirebaseAuth.instance.currentUser;
        if (user == null) throw Exception("User not logged in");

        // Fetch User Role
        DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        String role = userDoc.exists ? (userDoc.data() as Map<String, dynamic>)['role'] ?? 'student' : 'student';

        // Check if already marked attendance today
        String docId = "${user.uid}_$qrDate";
        DocumentReference attendanceRef = FirebaseFirestore.instance.collection('attendance').doc(docId);
        
        DocumentSnapshot existing = await attendanceRef.get();
        if (existing.exists) {
          throw Exception("Attendance already marked for today!");
        }

        // Save Attendance
        await attendanceRef.set({
          'userId': user.uid,
          'role': role,
          'date': qrDate,
          'timestamp': FieldValue.serverTimestamp(),
        });

        // Show Success and pop
        if (mounted) {
          _scannerController.stop();
          UIUtils.showSuccessSnackbar(context, 'Attendance marked successfully!');
          Navigator.pop(context);
        }
      } else {
        throw Exception("Invalid QR Code Format");
      }
    } catch (e) {
      if (mounted) {
        UIUtils.showErrorSnackbar(context, e.toString().replaceAll('Exception: ', ''));
      }
      // Allow trying again after a short delay
      await Future.delayed(const Duration(seconds: 3));
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _processBarcode,
          ),
          
          // Custom Overlay
          SafeArea(
            child: Column(
              children: [
                // Custom App Bar
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(12)),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Text(
                        "Scan QR",
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Container(
                        decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(12)),
                        child: IconButton(
                          icon: const Icon(Icons.flash_on, color: Colors.white),
                          onPressed: () => _scannerController.toggleTorch(),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const Spacer(),
                
                // Scanner Frame
                if (!_isProcessing)
                  Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 2),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Stack(
                      children: [
                        // Animated Scanning Line could be added here
                        Center(
                          child: Container(
                            width: 220,
                            height: 220,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),

                const Spacer(),
                
                // Bottom Instruction
                if (!_isProcessing)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    margin: const EdgeInsets.only(bottom: 40),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Align the QR code within the frame",
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  )
              ],
            ),
          ),
          
          // Processing Overlay
          if (_isProcessing)
            Container(
              color: Colors.black.withOpacity(0.8),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 60, width: 60, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)),
                    SizedBox(height: 24),
                    Text("Processing Attendance...", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
