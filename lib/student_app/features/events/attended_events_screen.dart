import 'package:atmiya_sabha/models/event_model.dart';
import 'package:atmiya_sabha/services/firestore_service.dart';
import 'package:atmiya_sabha/student_app/features/events/event_list_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AttendedEventsScreen extends StatefulWidget {
  const AttendedEventsScreen({super.key});

  @override
  State<AttendedEventsScreen> createState() => _AttendedEventsScreenState();
}

class _AttendedEventsScreenState extends State<AttendedEventsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  late final Stream<List<Event>> _attendedEventsStream;

  @override
  void initState() {
    super.initState();
    // Use the correct method from the new Firestore service
    _attendedEventsStream = _firestoreService.getAttendedEvents();
  }

  @override
  Widget build(BuildContext context) {
    // This screen is designed to be used within the PageView of the HomeScreen,
    // so it doesn't need its own Scaffold or AppBar.
    return StreamBuilder<List<Event>>(
      stream: _attendedEventsStream,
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
            // Reusing the modern EventListCard for a consistent UI
            return EventListCard(event: event, status: EventStatus.recent);
          },
        );
      },
    );
  }
}

// NOTE: This is the same UI widget from home_screen.dart.
// For a larger app, you would move this to its own file in a 'widgets' folder.
class EventListCard extends StatelessWidget {
  final Event event;
  final EventStatus status;

  const EventListCard({super.key, required this.event, required this.status});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => EventDetailsScreen(event: event, status: status),
        )),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(event.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.check_circle, size: 16, color: Colors.green.shade700),
                  const SizedBox(width: 8),
                  Text(
                    'Attended on ${DateFormat.yMMMd().format(event.date)}',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 14),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
