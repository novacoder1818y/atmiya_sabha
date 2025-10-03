import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/event_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- USER METHODS ---

  // Create or update a user document in the 'users' collection
  Future<void> addUser(AppUser user) async {
    // Correctly uses the .toMap() method from your AppUser model
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  // Fetch a user document from Firestore using their UID
  Future<AppUser?> getUser(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        // Correctly uses the .fromMap() method from your AppUser model
        return AppUser.fromMap(doc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      print("Error fetching user: $e");
    }
    return null;
  }

  // Update the user's name in their Firestore document
  Future<void> updateUserName(String uid, String newName) async {
    try {
      await _db.collection('users').doc(uid).update({'fullName': newName});
    } catch (e) {
      print("Error updating user name: $e");
    }
  }

  // --- ATTENDANCE & EVENT FETCH METHODS ---

  // Gets a stream of UPCOMING events that the user has NOT attended.
  Stream<List<Event>> getUpcomingAndUnattendedEventsStream() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _db
        .collection('events')
        .where('date', isGreaterThanOrEqualTo: Timestamp.now())
        .orderBy('date')
        .withConverter(
      fromFirestore: Event.fromFirestore,
      toFirestore: (Event event, _) => event.toFirestore(),
    )
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => doc.data())
        .where((event) => !(event.attendeeUIDs?.contains(user.uid) ?? false))
        .toList());
  }

  // Gets a stream of only the events the user HAS attended.
  Stream<List<Event>> getAttendedEventsStream() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }

    // This query is now simpler and does NOT require a composite index.
    return _db
        .collection('events')
    // 1. Find all event documents where the 'attendeeUIDs' array contains the user's ID.
        .where('attendeeUIDs', arrayContains: user.uid)
    // NOTE: The .orderBy('date', descending: true) has been REMOVED from the query.
        .withConverter(
      fromFirestore: Event.fromFirestore,
      toFirestore: (Event event, _) => event.toFirestore(),
    )
        .snapshots()
        .map((snapshot) {
      final events = snapshot.docs.map((doc) => doc.data()).toList();
      // 2. We now sort the list manually in the app after receiving it.
      // This sorts with the newest (most recent) attended event first.
      events.sort((a, b) => b.date.compareTo(a.date));
      return events;
    });
  }

  // Checks if the current user has attended a SPECIFIC event.
  Future<bool> hasUserAttended(String eventId) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final doc = await _db.collection('events').doc(eventId).get();
    if (!doc.exists) return false;

    final List<dynamic> attendeeUIDs = doc.data()?['attendeeUIDs'] ?? [];
    return attendeeUIDs.contains(user.uid);
  }

  // Method to mark attendance
  Future<String> markAttendance(String eventId) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      return "Error: You must be logged in to mark attendance.";
    }

    final eventRef = _db.collection('events').doc(eventId);
    final eventDoc = await eventRef.get();

    if (!eventDoc.exists) {
      return "Error: Invalid Event ID. Please try again.";
    }

    final List<dynamic> attendeeUIDs = eventDoc.data()?['attendeeUIDs'] ?? [];
    if (attendeeUIDs.contains(user.uid)) {
      return "Info: Your attendance has already been marked for this event.";
    }

    final attendeeSubCollectionRef = eventRef.collection('attendees').doc(user.email);

    try {
      final batch = _db.batch();

      batch.set(attendeeSubCollectionRef, {
        'attended': true,
        'timestamp': FieldValue.serverTimestamp(),
        'user_uid': user.uid,
      });

      batch.update(eventRef, {
        'attendeeUIDs': FieldValue.arrayUnion([user.uid]),
        'attendeeCount': FieldValue.increment(1),
      });

      await batch.commit();

      return "Success";
    } catch (e) {
      return "Error: Could not mark attendance. Please try again later.";
    }
  }
}

