import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Create or update a user document in the 'users' collection
  Future<void> addUser(AppUser user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  // Fetch a user document from Firestore using their UID
  Future<AppUser?> getUser(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return AppUser.fromMap(doc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      print("Error fetching user: $e");
    }
    return null;
  }

  // ** NEW METHOD **
  // Update the user's name in their Firestore document
  Future<void> updateUserName(String uid, String newName) async {
    try {
      await _db.collection('users').doc(uid).update({'fullName': newName});
    } catch (e) {
      print("Error updating user name: $e");
    }
  }
}

