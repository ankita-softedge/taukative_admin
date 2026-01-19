class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String status;
  final DateTime joinDate;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    required this.joinDate,
  });
}