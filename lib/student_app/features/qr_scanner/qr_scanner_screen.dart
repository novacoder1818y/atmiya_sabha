import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  late Future<PermissionStatus> _cameraPermissionFuture;

  @override
  void initState() {
    super.initState();
    _cameraPermissionFuture = Permission.camera.request();
  }

  @override
  Widget build(BuildContext context) {
    // --- MODIFIED: Added SafeArea with top: false ---
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Scan Event QR Code', style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.deepPurple,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: FutureBuilder<PermissionStatus>(
          future: _cameraPermissionFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasData && snapshot.data == PermissionStatus.granted) {
              return MobileScanner(
                onDetect: (capture) {
                  final String? scannedCode = capture.barcodes.first.rawValue;
                  if (scannedCode != null && context.mounted) {
                    Navigator.of(context).pop(scannedCode);
                  }
                },
              );
            } else {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.camera_alt, size: 60, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text('Camera Permission Required', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                      const SizedBox(height: 8),
                      const Text('To scan event QR codes, please grant camera access in your device settings.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey)),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: openAppSettings,
                        child: const Text('Open Settings'),
                      ),
                    ],
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}

