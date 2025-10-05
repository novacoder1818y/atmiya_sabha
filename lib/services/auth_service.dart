import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import 'firestore_service.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();

  // Method to handle user sign up
  Future<String?> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      UserCredential userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User user = userCredential.user!;

      // After creating the user, send a verification email
      await user.sendEmailVerification();
      await user.updateDisplayName(fullName);

      // Create an AppUser object and save it to Firestore
      final appUser = AppUser(uid: user.uid, fullName: fullName, email: email);
      await _firestoreService.addUser(appUser);

      return "Success";
    } on FirebaseAuthException catch (e) {
      return e.code;
    } catch (e) {
      return e.toString();
    }
  }

  // Method to handle user login
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (!userCredential.user!.emailVerified) {
        await userCredential.user!.sendEmailVerification();
        return "email-not-verified";
      }

      return "Success";
    } on FirebaseAuthException catch (e) {
      return e.code;
    } catch (e) {
      return e.toString();
    }
  }

  // Method to handle password reset
  Future<String?> sendPasswordResetEmail({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return "Success";
    } on FirebaseAuthException catch (e) {
      return e.code;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> updateDisplayName(String newName) async {
    try {
      await _firebaseAuth.currentUser?.updateDisplayName(newName);
    } catch (e) {
      print("Error updating display name: $e");
    }
  }


  // Method to sign out the current user
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}

