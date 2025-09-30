import 'package:flutter/material.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});
  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  bool _isScanning = true;

  @override
  void initState() {
    super.initState();
    _simulateScan();
  }

  void _simulateScan() {
    // Simulate a successful scan after 2.5 seconds
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
        // After showing success, wait a moment and then pop the screen
        Future.delayed(const Duration(milliseconds: 800), () {
          Navigator.of(context).pop(true); // Pop with a 'true' result
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 250,
                height: 250,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _isScanning ? Colors.white54 : Colors.green,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _isScanning ? Icons.qr_code_scanner_rounded : Icons.check_circle_outline_rounded,
                  color: _isScanning ? Colors.white : Colors.green,
                  size: 100,
                ),
              ),
              const SizedBox(height: 30),
              Text(
                _isScanning ? 'Point camera at the event QR code...' : 'Scan Successful!',
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

