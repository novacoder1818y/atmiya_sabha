import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/models/event_model.dart';
import '../../../shared/services/firestore_service.dart';
import 'event_list_detail_screen.dart';

// Converted to a StatelessWidget for simplicity as it no longer manages state.
class AttendedEventsScreen extends StatelessWidget {
  const AttendedEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // A single FirestoreService instance.
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Attended Events'),
        centerTitle: true,
      ),
      // The body is now directly the StreamBuilder without the search bar Column.
      body: StreamBuilder<List<Event>>(
        stream: firestoreService.getAttendedEventsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load attended events.'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'You have not attended any events yet.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          // No filtering is needed anymore. The 'events' list is used directly.
          final events = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: Colors.green.shade50,
                elevation: 2,
                shadowColor: Colors.green.withOpacity(0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: Text(event.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Attended on ${DateFormat.yMMMd().format(event.date.toDate())}'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => EventDetailScreen(event: event),
                  )),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

