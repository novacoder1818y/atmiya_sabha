class AppUser {
  final String uid;
  final String fullName;
  final String email;

  AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
  });

  // Factory constructor to create a User from a Firestore document (a Map)
  factory AppUser.fromMap(Map<String, dynamic> data) {
    return AppUser(
      uid: data['uid'] ?? '',
      fullName: data['fullName'] ?? '',
      email: data['email'] ?? '',
    );
  }

  // Method to convert the AppUser object to a Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
    };
  }
}
