class AppUser {
  final String uid;
  final String name;
  final String email;
  final String role; // 'coach' o 'atleta'
  final String? goal;
  final String? photoUrl;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.goal,
    this.photoUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      'goal': goal ?? '',
      'photoUrl': photoUrl ?? '',
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? '',
      goal: map['goal'],
      photoUrl: map['photoUrl'],
    );
  }
}
