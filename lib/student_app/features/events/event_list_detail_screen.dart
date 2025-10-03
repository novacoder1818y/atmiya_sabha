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
    _hasAttendedFuture = _firestoreService.hasUserAttended(widget.event.id);
  }

  void _refreshAttendanceStatus() {
    setState(() {
      _hasAttendedFuture = _firestoreService.hasUserAttended(widget.event.id);
    });
  }

  Future<void> _markAttendance(String eventId) async {
    setState(() => _isLoading = true);
    final result = await _firestoreService.markAttendance(eventId);
    setState(() => _isLoading = false);
    if (mounted) {
      _showResultSnackbar(result);
      if (result == "Success") {
        _refreshAttendanceStatus();
      }
    }
  }

  void _showResultSnackbar(String result) {
    Color backgroundColor = result == "Success" ? Colors.green : (result.startsWith("Info:") ? Colors.orange : Colors.red);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(result.replaceFirst("Info: ", "")),
      backgroundColor: backgroundColor,
    ));
  }

  Future<void> _onScanButtonPressed() async {
    final scannedCode = await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const QrScannerScreen()));
    if (scannedCode != null) {
      if (scannedCode == widget.event.id) {
        await _markAttendance(scannedCode);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Scanned QR code does not match this event.'), backgroundColor: Colors.orange));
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
          FutureBuilder<bool>(
            future: _hasAttendedFuture,
            builder: (context, snapshot) {
              if (snapshot.data == true || snapshot.connectionState != ConnectionState.done) {
                return const SizedBox.shrink();
              }
              return IconButton(icon: const Icon(Icons.qr_code_scanner_rounded, size: 28), onPressed: _onScanButtonPressed);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.event.imageUrl != null)
              Image.network(widget.event.imageUrl!, height: 250, width: double.infinity, fit: BoxFit.cover, errorBuilder: (c, o, s) => _buildPlaceholderImage())
            else
              _buildPlaceholderImage(),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.event.name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  InfoRow(icon: Icons.calendar_today, title: 'DATE', value: DateFormat.yMMMMEEEEd().format(widget.event.date.toDate())),
                  const SizedBox(height: 16),
                  InfoRow(icon: Icons.access_time_filled_rounded, title: 'TIME', value: DateFormat.jm().format(widget.event.date.toDate())),
                  const Divider(height: 40),
                  const Text('About Event', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(widget.event.description, style: TextStyle(fontSize: 16, color: Colors.grey.shade700, height: 1.5)),
                  const Divider(height: 40),
                  FutureBuilder<bool>(
                    future: _hasAttendedFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return snapshot.data == true ? _buildAttendanceConfirmation() : _buildManualAttendanceForm();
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

  Widget _buildPlaceholderImage() => Container(height: 250, width: double.infinity, color: Colors.deepPurple.shade50, child: const Icon(Icons.event, size: 80, color: Colors.deepPurple));

  Widget _buildAttendanceConfirmation() => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.green.shade200)),
      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.check_circle, color: Colors.green, size: 28),
        SizedBox(width: 12),
        Text('You have attended this event!', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
      ]));

  Widget _buildManualAttendanceForm() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Mark Attendance Manually', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    Text("Enter the Event ID provided by the admin.", style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
    const SizedBox(height: 16),
    Row(children: [
      Expanded(child: TextField(controller: _manualIdController, decoration: const InputDecoration(labelText: 'Enter Event ID', border: OutlineInputBorder()))),
      const SizedBox(width: 12),
      _isLoading ? const CircularProgressIndicator() : ElevatedButton(onPressed: _onManualSubmit, style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(16)), child: const Icon(Icons.send)),
    ]),
  ]);
}

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  const InfoRow({super.key, required this.icon, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: Colors.deepPurple, size: 20),
      const SizedBox(width: 16),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 16)),
      ])),
    ]);
  }
}

