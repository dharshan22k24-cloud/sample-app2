/// Represents an authenticated Grocery Genie (GG-001) user session.
class AuthUser {
  const AuthUser({
    required this.name,
    required this.email,
  });

  final String name;
  final String email;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      name: json['name'] as String? ?? 'User',
      email: json['email'] as String? ?? '',
    );
  }
}
