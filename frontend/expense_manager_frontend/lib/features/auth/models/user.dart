class User {
  final int id;
  final String email;
  final String name;

  User({required this.id, required this.email, required this.name});

  factory User.fromJson(Map<String, dynamic> j) => User(
    id: (j["id"] as num).toInt(),
    email: (j["email"] ?? "").toString(),
    name: (j["name"] ?? "").toString(),
  );
}
