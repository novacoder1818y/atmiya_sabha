// import 'package:atmiya_sabha/models/event_model.dart';
// import 'package:atmiya_sabha/services/firestore_service.dart';
// import 'package:atmiya_sabha/student_app/features/events/event_list_detail_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
//
//
// class EventListScreen extends StatefulWidget {
//   const EventListScreen({super.key});
//
//   @override
//   State<EventListScreen> createState() => _EventListScreenState();
// }
//
// class _EventListScreenState extends State<EventListScreen> {
//   late final Stream<List<Event>> _eventsStream;
//
//   @override
//   void initState() {
//     super.initState();
//     _eventsStream = FirestoreService().getUpcomingAndUnattendedEventsStream();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Upcoming Events'),
//       ),
//       body: StreamBuilder<List<Event>>(
//         stream: _eventsStream,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//           if (snapshot.hasError) {
//             return const Center(child: Text('Could not fetch events.'));
//           }
//           if (!snapshot.hasData || snapshot.data!.isEmpty) {
//             return const Center(
//               child: Text(
//                 'No new events available.',
//                 style: TextStyle(fontSize: 18, color: Colors.grey),
//               ),
//             );
//           }
//
//           final events = snapshot.data!;
//           return ListView.builder(
//             padding: const EdgeInsets.all(16),
//             itemCount: events.length,
//             itemBuilder: (context, index) {
//               final event = events[index];
//               return Card(
//                 margin: const EdgeInsets.only(bottom: 20),
//                 elevation: 3,
//                 shadowColor: Colors.deepPurple.withOpacity(0.1),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                 clipBehavior: Clip.antiAlias, // Ensures the image respects the border radius
//                 child: InkWell(
//                   onTap: () => Navigator.of(context).push(MaterialPageRoute(
//                     builder: (_) => EventDetailsScreen(event: event),
//                   )),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       if (event.imageUrl != null)
//                         Image.network(
//                           event.imageUrl!,
//                           height: 180,
//                           width: double.infinity,
//                           fit: BoxFit.cover,
//                           errorBuilder: (c, o, s) => _buildPlaceholderImage(180),
//                         )
//                       else
//                         _buildPlaceholderImage(180),
//                       Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               DateFormat('EEEE, MMM d • h:mm a').format(event.date),
//                               style: TextStyle(color: Colors.deepPurple.shade700, fontWeight: FontWeight.bold),
//                             ),
//                             const SizedBox(height: 8),
//                             Text(event.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildPlaceholderImage(double height) {
//     return Container(
//       height: height,
//       width: double.infinity,
//       color: Colors.deepPurple.shade50,
//       child: const Icon(Icons.event, size: 60, color: Colors.deepPurple),
//     );
//   }
// }
//
