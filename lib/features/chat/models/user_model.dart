class UserModel {
  final String uid;
  final String name;
  final String? avatarUrl;
  final String email;
  final bool isOnline;

  UserModel({
    required this.uid,
    required this.name,
    this.avatarUrl,
    required this.email,
    this.isOnline = true,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: (map['uid'] ?? '') as String,
      name: (map['name'] ?? 'Nom inconnu') as String,
      avatarUrl: map['avatarUrl'] as String?,
      email: (map['email'] ?? '') as String,
      isOnline: (map['isOnline'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'avatarUrl': avatarUrl,
      'email': email,
      'isOnline': isOnline,
    };
  }
}
