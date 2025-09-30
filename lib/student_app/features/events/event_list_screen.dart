import 'package:atmiya_sabha/shared/models/event_model.dart';
import 'package:atmiya_sabha/student_app/features/events/event_list_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class EventListScreen extends StatelessWidget {
  const EventListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // In a real app, this list would come from a provider (Riverpod)
    final List<Event> events = List.generate(
      5,
          (index) => Event(
        id: 'event_id_$index',
        name: 'Tech Symposium ${index + 1}',
        dateTime: "${index+1}/5/2025",
        description: 'A deep dive into the future of technology and innovation. Join us for an immersive experience with industry leaders.',
        imageUrl: 'assets/images/logo.png', time: '${11+index}:${7+index}',
      ),
    );

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => EventDetailsScreen(event: event),
            ));
          },
          child: Card(
            margin: const EdgeInsets.only(bottom: 20),
            elevation: 2,
            shadowColor: Colors.deepPurple.withOpacity(0.1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'event_image_${event.id}',
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                    child: Image.asset(
                      event.imageUrl,
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Correctly format the DateTime object for display
                      Text(
                          event.name,
                          style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)
                      ),
                      const SizedBox(height: 8),
                      Text(event.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

