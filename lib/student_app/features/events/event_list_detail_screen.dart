import 'package:atmiya_sabha/models/event_model.dart';
import 'package:atmiya_sabha/services/firestore_service.dart';
import 'package:atmiya_sabha/student_app/features/qr_scanner/qr_scanner_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum EventStatus { upcoming, running, recent }

class EventDetailsScreen extends StatefulWidget {
  final Event event;
  final EventStatus status;

  const EventDetailsScreen({
    super.key,
    required this.event,
    required this.status,
  });

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final _manualIdController = TextEditingController();
  bool _isLoading = false;
  late Future<bool> _hasAttendedFuture;

  @override
  void initState() {
    super.initState();
    _refreshAttendanceStatus();
  }

  void _refreshAttendanceStatus() {
    setState(() {
      _hasAttendedFuture = _firestoreService.hasUserAttended(widget.event.id);
    });
  }

  Future<void> _markAttendance(String eventId) async {
    if (eventId.isEmpty) return;
    setState(() => _isLoading = true);
    final result = await _firestoreService.markAttendance(eventId);
    setState(() => _isLoading = false);

    if (mounted) {
      final message = result.replaceFirst("Info: ", "").replaceFirst("Error: ", "");
      Color backgroundColor = result == "Success" ? Colors.green : (result.startsWith("Info:") ? Colors.orange : Colors.red);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
      ));
      if (result == "Success") {
        _refreshAttendanceStatus();
      }
    }
  }

  Future<void> _onScanButtonPressed() async {
    final scannedCode = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const QrScannerScreen()));
    if (scannedCode != null) {
      await _markAttendance(scannedCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            pinned: true,
            backgroundColor: Colors.deepPurple,
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                  widget.event.name,
                  style: const TextStyle(color: Colors.white, shadows: [Shadow(blurRadius: 8)])
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.deepPurple.shade400, Colors.deepPurple.shade700],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(Icons.event_available, color: Colors.white24, size: 100),
              ),
            ),
            actions: [
              if (widget.status == EventStatus.running)
                FutureBuilder<bool>(
                  future: _hasAttendedFuture,
                  builder: (context, snapshot) {
                    if (snapshot.data == false) {
                      return IconButton(
                        icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                        tooltip: 'Scan QR Code',
                        onPressed: _onScanButtonPressed,
                      );
                    }
                    return const SizedBox.shrink();
                  },
                )
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.event.description, style: TextStyle(fontSize: 16, color: Colors.grey.shade700, height: 1.5)),
                  const SizedBox(height: 24),
                  const Divider(),
                  _buildInfoTile(Icons.calendar_today, 'Date', DateFormat.yMMMMd().format(widget.event.date)),
                  _buildInfoTile(Icons.access_time_filled, 'Time', '${widget.event.startTime} - ${widget.event.endTime}'),
                  // --- NEW: CONDITIONALLY SHOW ATTENDEE COUNT ---
                  if (widget.status == EventStatus.running)
                    _buildInfoTile(Icons.people, 'Current Attendees', widget.event.attendees.length.toString()),
                  const Divider(),
                  const SizedBox(height: 24),
                  _buildConditionalContent(),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildConditionalContent() {
    return FutureBuilder<bool>(
      future: _hasAttendedFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final hasAttended = snapshot.data ?? false;
        if (hasAttended) {
          return _buildAttendanceConfirmation();
        }

        switch (widget.status) {
          case EventStatus.running:
            return _buildManualAttendanceForm();
          case EventStatus.upcoming:
            return _buildStatusMessage('This event has not started yet. Check back when it\'s live to mark your attendance.');
          case EventStatus.recent:
            return _buildStatusMessage('This event has ended and you did not attend.');
        }
      },
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String subtitle) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.deepPurple),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 16)),
    );
  }

  Widget _buildStatusMessage(String message) {
    return Center(
      child: Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.black54)),
    );
  }

  Widget _buildAttendanceConfirmation() {
    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12)),
        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.check_circle, color: Colors.green),
          SizedBox(width: 12),
          Text('You have attended this event!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
        ]));
  }

  Widget _buildManualAttendanceForm() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Mark Attendance', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      Text("Enter the Event ID provided by the admin or tap the icon above to scan.", style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
      const SizedBox(height: 16),
      Row(children: [
        Expanded(child: TextField(controller: _manualIdController, decoration: const InputDecoration(labelText: 'Enter Event ID', border: OutlineInputBorder()))),
        const SizedBox(width: 12),
        _isLoading
            ? const CircularProgressIndicator()
            : ElevatedButton(
            onPressed: () => _markAttendance(_manualIdController.text.trim()),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)),
            child: const Icon(Icons.send)),
      ]),
    ]);
  }
}

