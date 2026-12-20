// Modèle utilisateur. Champs du contrat : id, name, email, role, is_verified.
class User {
  final int id;
  final String name;
  final String email;
  final String role;
  final bool isVerified;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isVerified,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'participant',
      isVerified: json['is_verified'] == true,
    );
  }
}
