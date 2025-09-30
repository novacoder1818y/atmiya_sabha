import 'package:atmiya_sabha/shared/models/event_model.dart';
import 'package:atmiya_sabha/student_app/features/qr_scanner/qr_scanner_screen.dart';
import 'package:flutter/material.dart';

class EventDetailsScreen extends StatelessWidget {
  final Event event;

  const EventDetailsScreen({super.key, required this.event});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(event.name),actions: [IconButton(onPressed: (){
        Navigator.push(context,MaterialPageRoute(builder: (context) => QrScannerScreen(),));
      }, icon: Icon(Icons.qr_code))],),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Image
            Image.asset(
              event.imageUrl,
              height: 250,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Event Title
                  Text(
                    event.name,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Date and Time Info
                  InfoRow(
                    icon: Icons.calendar_today,
                    text:event.dateTime,
                  ),
                  const SizedBox(height: 12),
                  InfoRow(
                    icon: Icons.access_time_filled_rounded,
                    text: event.time,
                  ),
                  const SizedBox(height: 24),

                  // Event Description
                  const Text('About Event', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(
                    event.description,
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade700, height: 1.5),
                  ),
                  const Divider(height: 40),

                  // Attendee Information
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Attendees', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text(
                        '10', // Display attendee count
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'This is where a list of students who have scanned the QR code would appear.',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  // In a real app, you would have a ListView here showing attendee names.
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper widget for consistent styling
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const InfoRow({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.deepPurple, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
      ],
    );
  }
}


