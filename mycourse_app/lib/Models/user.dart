import 'dart:convert';

class User {
  final String id;
  final String name;
  final String email;
  final String adresse;
  final String phone;
  final String token;
  final String password;
  User({
    required this.id,
    required this.name,
    required this.email,
    required this.token,
    required this.adresse,
    required this.phone,
    required this.password,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'token': token,
      'password': password,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['_id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      adresse: map['adresse'] ?? '',
      phone: map['phone'] ?? '',
      token: map['token'] ?? '',
      password: map['password'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory User.fromJson(String source) => User.fromMap(json.decode(source));
}
