import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../shared/models/event_model.dart';
import '../../../shared/services/firestore_service.dart';
import 'event_list_detail_screen.dart';

class AttendedEventsScreen extends StatefulWidget {
  const AttendedEventsScreen({super.key});

  @override
  State<AttendedEventsScreen> createState() => _AttendedEventsScreenState();
}

class _AttendedEventsScreenState extends State<AttendedEventsScreen> {
  late final Stream<List<Event>> _attendedEventsStream;

  @override
  void initState() {
    super.initState();
    _attendedEventsStream = FirestoreService().getAttendedEventsStream();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Attended Events'),
      ),
      body: StreamBuilder<List<Event>>(
        stream: _attendedEventsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Could not load events. Please ensure you have created the required Firestore index (check the console for a link).',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red),
                ),
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'You have not attended any events yet.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          final events = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: Colors.green.shade50,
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

