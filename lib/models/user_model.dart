class AppUser {
  final String uid;
  final String email;
  final String? displayName;
  final String role; // 'Owner' or 'Renter'

  AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    required this.role,
  });

  // Create from Firestore document
  factory AppUser.fromFirestore(Map<String, dynamic> data, String uid) {
    return AppUser(
      uid: uid,
      email: data['email'] ?? '',
      displayName: data['displayName'],
      role: data['role'] ?? 'Renter',
    );
  }

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'role': role,
    };
  }
}

