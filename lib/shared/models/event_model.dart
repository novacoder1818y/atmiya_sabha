import 'package:cloud_firestore/cloud_firestore.dart';

class Event {
  final String id;
  final String name;
  final String description;
  final Timestamp date;
  final String? imageUrl;
  final int attendeeCount;
  final List<String>? attendeeUIDs; // <-- ADDED THIS LINE

  Event({
    required this.id,
    required this.name,
    required this.description,
    required this.date,
    this.imageUrl,
    this.attendeeCount = 0,
    this.attendeeUIDs, // <-- ADDED THIS LINE
  });

  // Updated factory constructor
  factory Event.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> snapshot,
      SnapshotOptions? options,
      ) {
    final data = snapshot.data();

    // Safely cast the list of UIDs from Firestore
    final uids = data?['attendeeUIDs'] as List<dynamic>?;
    final attendeeUIDsList = uids?.map((uid) => uid as String).toList();

    return Event(
      id: snapshot.id,
      name: data?['name'] ?? 'No Name',
      description: data?['description'] ?? 'No Description',
      date: data?['date'] ?? Timestamp.now(),
      imageUrl: data?['imageUrl'],
      attendeeCount: data?['attendeeCount'] ?? 0,
      attendeeUIDs: attendeeUIDsList, // <-- ADDED THIS LINE
    );
  }

  // Updated toFirestore method
  Map<String, dynamic> toFirestore() {
    return {
      "name": name,
      "description": description,
      "date": date,
      if (imageUrl != null) "imageUrl": imageUrl,
      "attendeeCount": attendeeCount,
      // Ensure the list is included when writing to Firestore
      if (attendeeUIDs != null) "attendeeUIDs": attendeeUIDs, // <-- ADDED THIS LINE
    };
  }
}

