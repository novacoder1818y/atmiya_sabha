import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../shared/models/event_model.dart';
import '../../../shared/services/firestore_service.dart';
import '../qr_scanner/qr_scanner_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final Event event;
  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final _manualIdController = TextEditingController();
  bool _isLoading = false;
  late Future<bool> _hasAttendedFuture;

  @override
  void initState() {
    super.initState();
    // Check the attendance status when the screen first loads
    _hasAttendedFuture = _firestoreService.hasUserAttended(widget.event.id);
  }

  // --- ATTENDANCE LOGIC ---
  Future<void> _markAttendance(String eventId) async {
    setState(() => _isLoading = true);
    final result = await _firestoreService.markAttendance(eventId);
    setState(() => _isLoading = false);
    if (mounted) {
      _showResultSnackbar(result);
      if (result == "Success") {
        _refreshAttendanceStatus(); // Refresh the UI to hide the forms
      }
    }
  }

  void _showResultSnackbar(String result) {
    Color backgroundColor = Colors.red;
    if (result == "Success") backgroundColor = Colors.green;
    if (result.startsWith("Info:")) backgroundColor = Colors.orange;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(result.replaceFirst("Info: ", "")),
      backgroundColor: backgroundColor,
    ));
  }

  // This method tells the screen to re-check the attendance status
  void _refreshAttendanceStatus() {
    setState(() {
      _hasAttendedFuture = _firestoreService.hasUserAttended(widget.event.id);
    });
  }

  // --- UI ACTION HANDLERS ---
  Future<void> _onScanButtonPressed() async {
    final scannedCode = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );
    if (scannedCode != null) {
      if (scannedCode == widget.event.id) {
        await _markAttendance(scannedCode);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Scanned QR code does not match this event.'),
          backgroundColor: Colors.orange,
        ));
      }
    }
  }

  Future<void> _onManualSubmit() async {
    final enteredId = _manualIdController.text.trim();
    if (enteredId.isEmpty) return;
    await _markAttendance(enteredId);
    _manualIdController.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Event Details"),
        actions: [
          // This FutureBuilder conditionally shows the scan button
          FutureBuilder<bool>(
            future: _hasAttendedFuture,
            builder: (context, snapshot) {
              // If attended (true) or still loading, show nothing.
              if (snapshot.data == true || snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox.shrink();
              }
              // Only show the button if NOT attended (false).
              return IconButton(
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 28),
                onPressed: _onScanButtonPressed,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ... (Image and basic event info UI remains the same)
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ... (Title, Date, Description UI remains the same)
                  const Divider(height: 40),

                  // This FutureBuilder decides which widget to show:
                  // the confirmation message or the manual entry form.
                  FutureBuilder<bool>(
                    future: _hasAttendedFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (snapshot.data == true) {
                        return _buildAttendanceConfirmation();
                      } else {
                        return _buildManualAttendanceForm();
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget to show when the user HAS attended the event
  Widget _buildAttendanceConfirmation() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 28),
          SizedBox(width: 12),
          Text(
            'You have attended this event!',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
          ),
        ],
      ),
    );
  }

  // Widget to show the manual entry form when the user has NOT attended
  Widget _buildManualAttendanceForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Mark Attendance Manually', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Text("Enter the Event ID provided by the admin.", style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _manualIdController,
                decoration: const InputDecoration(labelText: 'Enter Event ID', border: OutlineInputBorder()),
              ),
            ),
            const SizedBox(width: 12),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _onManualSubmit,
              child: const Icon(Icons.send),
            ),
          ],
        ),
      ],
    );
  }
}

