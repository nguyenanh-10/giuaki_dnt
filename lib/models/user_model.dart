
class AppUser {
  final String id;
  final String username;
  final String email;
  final String password;
  final String? imageBase64;

  AppUser({
    required this.id,
    required this.username,
    required this.email,
    required this.password,
    this.imageBase64,
  });

  Map<String, dynamic> toMap() => {
    'username': username,
    'email': email,
    'password': password,
    'imageBase64': imageBase64,
  };

  factory AppUser.fromMap(String id, Map<String, dynamic> map) => AppUser(
    id: id,
    username: map['username'] ?? '',
    email: map['email'] ?? '',
    password: map['password'] ?? '',
    imageBase64: map['imageBase64'],
  );
}