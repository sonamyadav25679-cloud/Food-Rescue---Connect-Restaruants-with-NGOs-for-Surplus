import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { restaurant, ngo, admin, individual, shop }

class FirebaseUser {
  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final String? phone;
  final String? address;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool verified;
  final String? fcmToken;
  final double? latitude;
  final double? longitude;
  final DateTime? locationUpdatedAt;

  FirebaseUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.address,
    this.profileImageUrl,
    required this.createdAt,
    this.lastLoginAt,
    this.verified = false,
    this.fcmToken,
    this.latitude,
    this.longitude,
    this.locationUpdatedAt,
  });

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role.name,
      'phone': phone,
      'address': address,
      'profileImageUrl': profileImageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': lastLoginAt != null ? Timestamp.fromDate(lastLoginAt!) : null,
      'verified': verified,
      'fcmToken': fcmToken,
      'latitude': latitude,
      'longitude': longitude,
      'currentLocation': latitude != null && longitude != null
          ? GeoPoint(latitude!, longitude!)
          : null,
      'locationUpdatedAt': locationUpdatedAt != null
          ? Timestamp.fromDate(locationUpdatedAt!)
          : null,
    };
  }

  // Create from Firestore document
  factory FirebaseUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return FirebaseUser(
      uid: data['uid'] ?? doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.name == data['role'],
        orElse: () => UserRole.restaurant,
      ),
      phone: data['phone'],
      address: data['address'],
      profileImageUrl: data['profileImageUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate(),
      verified: data['verified'] ?? false,
      fcmToken: data['fcmToken'],
      latitude: data['latitude'],
      longitude: data['longitude'],
      locationUpdatedAt: (data['locationUpdatedAt'] as Timestamp?)?.toDate(),
    );
  }

  // Create from Firebase Auth user (for new registrations)
  factory FirebaseUser.fromAuth({
    required String uid,
    required String name,
    required String email,
    UserRole role = UserRole.restaurant,
  }) {
    return FirebaseUser(
      uid: uid,
      name: name,
      email: email,
      role: role,
      createdAt: DateTime.now(),
      verified: false,
    );
  }

  // Copy with method for updates
  FirebaseUser copyWith({
    String? uid,
    String? name,
    String? email,
    UserRole? role,
    String? phone,
    String? address,
    String? profileImageUrl,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? verified,
    String? fcmToken,
    double? latitude,
    double? longitude,
    DateTime? locationUpdatedAt,
  }) {
    return FirebaseUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      verified: verified ?? this.verified,
      fcmToken: fcmToken ?? this.fcmToken,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationUpdatedAt: locationUpdatedAt ?? this.locationUpdatedAt,
    );
  }

  @override
  String toString() {
    return 'FirebaseUser(uid: $uid, name: $name, email: $email, role: $role)';
  }
}