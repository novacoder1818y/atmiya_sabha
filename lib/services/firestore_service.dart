import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/event_model.dart';
import '../models/user_model.dart';
import 'package:intl/intl.dart';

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

  /// Parses a time string using a robust, non-locale-dependent format.
  DateTime? _parseTime(String timeStr, DateTime onDate) {
    final format = DateFormat('h:mm a', 'en_US');
    try {
      final dt = format.parse(timeStr);
      return DateTime(onDate.year, onDate.month, onDate.day, dt.hour, dt.minute);
    } catch (e) {
      print('Could not parse time string "$timeStr": $e');
      return null;
    }
  }

  // --- User-Specific Event Fetching ---

  /// Fetches events that are upcoming and the user has NOT attended yet.
  Stream<List<Event>> getUpcomingEvents() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currentUser = _auth.currentUser;

    return _db
        .collection('events')
        .where('date', isGreaterThanOrEqualTo: today)
        .snapshots()
        .map((snapshot) {
      final events = snapshot.docs
          .map((doc) => Event.fromFirestore(doc.data(), doc.id))
          .toList();

      final upcoming = events.where((event) {
        if (currentUser != null && event.attendees.contains(currentUser.uid)) {
          return false;
        }

        final startTime = _parseTime(event.startTime, event.date);
        if (startTime == null) return false;

        if (event.date.isAfter(today)) return true;

        return now.isBefore(startTime);
      }).toList();

      upcoming.sort((a, b) {
        final aStartTime = _parseTime(a.startTime, a.date);
        final bStartTime = _parseTime(b.startTime, b.date);
        if (aStartTime == null || bStartTime == null) return 0;
        return aStartTime.compareTo(bStartTime);
      });

      return upcoming;
    });
  }

  /// Fetches events that are currently running.
  Stream<List<Event>> getRunningEvents() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _db
        .collection('events')
        .where('date', isEqualTo: today)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Event.fromFirestore(doc.data(), doc.id))
          .where((event) {
        final startTime = _parseTime(event.startTime, event.date);
        final endTime = _parseTime(event.endTime, event.date);
        if (startTime == null || endTime == null) return false;
        return now.isAfter(startTime) && now.isBefore(endTime);
      }).toList();
    });
  }

  /// Fetches events the current user has attended.
  Stream<List<Event>> getAttendedEvents() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _db
        .collection('events')
        .where('attendees', arrayContains: user.uid)
        .snapshots()
        .map((snapshot) {
      final events = snapshot.docs.map((doc) => Event.fromFirestore(doc.data(), doc.id)).toList();
      events.sort((a, b) {
        final aTime = _parseTime(a.startTime, a.date) ?? a.date;
        final bTime = _parseTime(b.startTime, b.date) ?? b.date;
        return bTime.compareTo(aTime);
      });
      return events;
    });
  }

  // --- Attendance Methods ---

  Future<String> markAttendance(String eventId) async {
    final user = _auth.currentUser;
    if (user == null) return "Error: You must be logged in.";

    final eventRef = _db.collection('events').doc(eventId);
    final eventDoc = await eventRef.get();

    if (!eventDoc.exists) return "Error: Invalid Event ID.";

    final event = Event.fromFirestore(eventDoc.data()!, eventDoc.id);
    if (event.attendees.contains(user.uid)) {
      return "Info: Attendance already marked.";
    }

    try {
      await eventRef.update({
        'attendees': FieldValue.arrayUnion([user.uid])
      });
      return "Success";
    } catch (e) {
      return "Error: Could not mark attendance.";
    }
  }

  Future<bool> hasUserAttended(String eventId) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final doc = await _db.collection('events').doc(eventId).get();
    if (!doc.exists) return false;

    final List<dynamic> attendees = doc.data()?['attendees'] ?? [];
    return attendees.contains(user.uid);
  }
}

