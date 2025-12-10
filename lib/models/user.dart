class User {
  final int id;
  final String name;
  final String username;
  final String email;
  final String? bio;
  final String? fotoProfil;
  final String? apiToken;

  User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    this.bio,
    this.fotoProfil,
    this.apiToken,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['id'] is int) ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      bio: json['bio'],
      fotoProfil: json['foto_profil'],
      apiToken: json['api_token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'bio': bio,
      'foto_profil': fotoProfil,
      'api_token': apiToken,
    };
  }
}
