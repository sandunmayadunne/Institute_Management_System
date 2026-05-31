import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'dart:convert';
import 'package:universal_html/html.dart' as html;
import 'dart:ui' as ui;
import 'dart:typed_data';

class QrGeneratorScreen extends StatefulWidget {
  const QrGeneratorScreen({super.key});

  @override
  State<QrGeneratorScreen> createState() => _QrGeneratorScreenState();
}

class _QrGeneratorScreenState extends State<QrGeneratorScreen> {
  String _qrData = "";
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _generateQrData();
  }

  void _generateQrData() {
    String formattedDate = "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";
    Map<String, dynamic> data = {
      "date": formattedDate,
      "type": "attendance"
    };
    setState(() {
      _qrData = jsonEncode(data);
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _generateQrData();
      });
    }
  }

  Future<void> _downloadQR() async {
    try {
      final qrValidationResult = QrValidator.validate(
        data: _qrData,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.L,
      );

      if (qrValidationResult.status == QrValidationStatus.valid) {
        final qrCode = qrValidationResult.qrCode;
        final painter = QrPainter.withQr(
          qr: qrCode!,
          color: const Color(0xFF000000),
          emptyColor: const Color(0xFFFFFFFF),
          gapless: true,
        );

        final picData = await painter.toImageData(300, format: ui.ImageByteFormat.png);
        if (picData != null) {
          final Uint8List pngBytes = picData.buffer.asUint8List();
          final blob = html.Blob([pngBytes]);
          final url = html.Url.createObjectUrlFromBlob(blob);
          final anchor = html.AnchorElement(href: url)
            ..setAttribute("download", "attendance_qr_${_selectedDate.year}_${_selectedDate.month}_${_selectedDate.day}.png")
            ..click();
          html.Url.revokeObjectUrl(url);
          
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("QR Code Downloaded"), backgroundColor: Colors.green));
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to download QR: $e"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    String displayDate = "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";

    return Container(
      padding: const EdgeInsets.all(40.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Daily Attendance QR",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2B3674),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _downloadQR,
                icon: const Icon(Icons.download),
                label: const Text("Download QR Code"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              )
            ],
          ),
          const SizedBox(height: 40),
          
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Settings Column
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("QR Settings", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2B3674))),
                        const SizedBox(height: 24),
                        const Text("Generate a unique QR code for attendance. Students and staff will scan this code to mark their presence for the selected day.", style: TextStyle(color: Colors.grey, height: 1.5)),
                        const SizedBox(height: 32),
                        const Text("Target Date", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2B3674))),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () => _selectDate(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(displayDate, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                                Icon(Icons.calendar_today, color: Colors.blue[700]),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline, color: Colors.orange[700]),
                              const SizedBox(width: 12),
                              const Expanded(child: Text("Ensure this QR code is displayed prominently at the entrance for scanning.", style: TextStyle(fontSize: 12, color: Colors.orange))),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(width: 32),
                
                // QR Display Column
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text("Scan to Mark Attendance", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF2B3674))),
                          const SizedBox(height: 8),
                          Text("Date: $displayDate", style: TextStyle(fontSize: 18, color: Colors.blue[700], fontWeight: FontWeight.w600)),
                          const SizedBox(height: 48),
                          
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: Colors.grey[200]!, width: 2),
                              boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.1), blurRadius: 40, spreadRadius: 10)],
                            ),
                            child: QrImageView(
                              data: _qrData,
                              version: QrVersions.auto,
                              size: 300.0,
                              backgroundColor: Colors.white,
                            ),
                          ),
                          
                          const SizedBox(height: 48),
                          Text("Powered by InstituteSys", style: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
