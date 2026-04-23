enum UserRole { 
  restaurant,
  ngo,
  admin,
  individual,
}

class User {
  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String? address;
  final String? contactInfo;
  final String? profileImageUrl;
  final double? latitude;
  final double? longitude;

  User({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.address,
    this.contactInfo,
    this.profileImageUrl,
    this.latitude,
    this.longitude,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      uid: json['id'] ?? json['uid'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => UserRole.restaurant,
      ),
      address: json['address'],
      contactInfo: json['phone'] ?? json['contactInfo'],
      profileImageUrl: json['profileImageUrl'],
      latitude: json['latitude'] is num ? (json['latitude'] as num).toDouble() : null,
      longitude: json['longitude'] is num ? (json['longitude'] as num).toDouble() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role.name,
      'address': address,
      'contactInfo': contactInfo,
      'profileImageUrl': profileImageUrl,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  User copyWith({
    String? uid,
    String? name,
    String? email,
    UserRole? role,
    String? address,
    String? contactInfo,
    String? profileImageUrl,
    double? latitude,
    double? longitude,
  }) {
    return User(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      address: address ?? this.address,
      contactInfo: contactInfo ?? this.contactInfo,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
