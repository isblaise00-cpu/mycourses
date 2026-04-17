import 'dart:convert';

class Shop {
  final String id;
  final String storeName;
  final String ownerName;
  final String email;
  final String phone;
  final String address;
  final double latitude;
  final double longitude;
  final String password;
  final String? logoPath;
  final String? documentPath;
  final String? token;
  final bool isVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Shop({
    required this.id,
    required this.storeName,
    required this.ownerName,
    required this.email,
    required this.phone,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.password,
    this.logoPath,
    this.documentPath,
    this.token,
    this.isVerified = false,
    this.createdAt,
    this.updatedAt,
  });

  // Méthode pour créer un Shop à partir d'une Map (réponse API)
  factory Shop.fromMap(Map<String, dynamic> map) {
    return Shop(
      id: map['_id'] ?? map['id'] ?? '',
      storeName: map['storeName'] ?? map['store_name'] ?? '',
      ownerName: map['ownerName'] ?? map['owner_name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      latitude: (map['latitude'] ?? map['lat'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? map['long'] ?? 0.0).toDouble(),
      password: map['password'] ?? '',
      logoPath: map['logoPath'] ?? map['logo_path'],
      documentPath: map['documentPath'] ?? map['document_path'],
      token: map['token'],
      isVerified: map['isVerified'] ?? map['is_verified'] ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : null,
    );
  }

  // Méthode pour convertir un Shop en Map (pour l'envoi API)
  Map<String, dynamic> toMap() {
    return {
      'storeName': storeName,
      'ownerName': ownerName,
      'email': email,
      'phone': phone,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'password': password,
      if (logoPath != null) 'logoPath': logoPath,
      if (documentPath != null) 'documentPath': documentPath,
      if (token != null) 'token': token,
      'isVerified': isVerified,
    };
  }

  // Méthode pour créer un Shop à partir d'un JSON
  factory Shop.fromJson(String source) => Shop.fromMap(json.decode(source));

  // Méthode pour convertir un Shop en JSON
  String toJson() => json.encode(toMap());

  // Méthode pour créer une copie du Shop avec des modifications
  Shop copyWith({
    String? id,
    String? storeName,
    String? ownerName,
    String? email,
    String? phone,
    String? address,
    double? latitude,
    double? longitude,
    String? password,
    String? logoPath,
    String? documentPath,
    String? token,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Shop(
      id: id ?? this.id,
      storeName: storeName ?? this.storeName,
      ownerName: ownerName ?? this.ownerName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      password: password ?? this.password,
      logoPath: logoPath ?? this.logoPath,
      documentPath: documentPath ?? this.documentPath,
      token: token ?? this.token,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Méthode pour vérifier si le shop est valide
  bool get isValid {
    return storeName.isNotEmpty &&
        ownerName.isNotEmpty &&
        email.isNotEmpty &&
        phone.isNotEmpty &&
        address.isNotEmpty &&
        password.isNotEmpty;
  }

  // Méthode pour vérifier si le shop est vérifié
  bool get isShopVerified => isVerified;

  // Méthode pour obtenir les coordonnées sous forme de Map
  Map<String, double> get coordinates => {
    'latitude': latitude,
    'longitude': longitude,
  };

  @override
  String toString() {
    return 'Shop(id: $id, storeName: $storeName, ownerName: $ownerName, email: $email, phone: $phone, address: $address, latitude: $latitude, longitude: $longitude, isVerified: $isVerified)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Shop &&
        other.id == id &&
        other.storeName == storeName &&
        other.ownerName == ownerName &&
        other.email == email &&
        other.phone == phone &&
        other.address == address &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.password == password &&
        other.logoPath == logoPath &&
        other.documentPath == documentPath &&
        other.token == token &&
        other.isVerified == isVerified;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        storeName.hashCode ^
        ownerName.hashCode ^
        email.hashCode ^
        phone.hashCode ^
        address.hashCode ^
        latitude.hashCode ^
        longitude.hashCode ^
        password.hashCode ^
        logoPath.hashCode ^
        documentPath.hashCode ^
        token.hashCode ^
        isVerified.hashCode;
  }
}
