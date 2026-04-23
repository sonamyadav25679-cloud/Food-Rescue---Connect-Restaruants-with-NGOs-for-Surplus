import 'package:cloud_firestore/cloud_firestore.dart';

enum DonationStatus { available, pending, accepted, collected, completed }

class FirebaseDonation {
  final String id;
  final String restaurantId;
  final String title;
  final String description;
  final int quantity;
  final String foodType;
  final DonationStatus status;
  final List<String> imageUrls;
  final DateTime pickupTimeStart;
  final DateTime pickupTimeEnd;
  final String address;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;
  final DateTime? updatedAt;

  FirebaseDonation({
    required this.id,
    required this.restaurantId,
    required this.title,
    required this.description,
    required this.quantity,
    required this.foodType,
    required this.status,
    required this.imageUrls,
    required this.pickupTimeStart,
    required this.pickupTimeEnd,
    required this.address,
    this.latitude,
    this.longitude,
    required this.createdAt,
    this.updatedAt,
  });

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'title': title,
      'description': description,
      'quantity': quantity,
      'foodType': foodType,
      'status': status.name,
      'imageUrls': imageUrls,
      'pickupTimeStart': Timestamp.fromDate(pickupTimeStart),
      'pickupTimeEnd': Timestamp.fromDate(pickupTimeEnd),
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'location': latitude != null && longitude != null
          ? GeoPoint(latitude!, longitude!)
          : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  // Create from Firestore document
  factory FirebaseDonation.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return FirebaseDonation(
      id: data['id'] ?? doc.id,
      restaurantId: data['restaurantId'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      quantity: data['quantity'] ?? 0,
      foodType: data['foodType'] ?? 'Veg',
      status: DonationStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => DonationStatus.available,
      ),
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      pickupTimeStart: (data['pickupTimeStart'] as Timestamp?)?.toDate() ?? DateTime.now(),
      pickupTimeEnd: (data['pickupTimeEnd'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(hours: 2)),
      address: data['address'] ?? '',
      latitude: data['latitude'],
      longitude: data['longitude'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  // Copy with method for updates
  FirebaseDonation copyWith({
    String? id,
    String? restaurantId,
    String? title,
    String? description,
    int? quantity,
    String? foodType,
    DonationStatus? status,
    List<String>? imageUrls,
    DateTime? pickupTimeStart,
    DateTime? pickupTimeEnd,
    String? address,
    double? latitude,
    double? longitude,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FirebaseDonation(
      id: id ?? this.id,
      restaurantId: restaurantId ?? this.restaurantId,
      title: title ?? this.title,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      foodType: foodType ?? this.foodType,
      status: status ?? this.status,
      imageUrls: imageUrls ?? this.imageUrls,
      pickupTimeStart: pickupTimeStart ?? this.pickupTimeStart,
      pickupTimeEnd: pickupTimeEnd ?? this.pickupTimeEnd,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Check if donation is expired
  bool get isExpired => DateTime.now().isAfter(pickupTimeEnd);

  // Check if donation is active (not expired and available)
  bool get isActive => !isExpired && status == DonationStatus.available;

  // Check if donation has location data
  bool get hasLocation => latitude != null && longitude != null;

  // Get latitude (convenience getter)
  double get lat => latitude ?? 0.0;

  // Get longitude (convenience getter)
  double get lng => longitude ?? 0.0;

  @override
  String toString() {
    return 'FirebaseDonation(id: $id, title: $title, status: $status, quantity: $quantity)';
  }
}