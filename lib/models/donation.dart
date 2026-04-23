import '../utils/constants.dart';

enum DonationStatus { available, pending, collected, completed }

// Category-specific details for clothes
class ClothesDetails {
  final String? size; // XS, S, M, L, XL, XXL
  final String? gender; // Male, Female, Unisex
  final String? brand;
  final String? material;
  final String? color;
  final String? ageGroup; // Kids, Adults, All Ages

  ClothesDetails({
    this.size,
    this.gender,
    this.brand,
    this.material,
    this.color,
    this.ageGroup,
  });

  Map<String, dynamic> toJson() => {
    'size': size,
    'gender': gender,
    'brand': brand,
    'material': material,
    'color': color,
    'ageGroup': ageGroup,
  };

  factory ClothesDetails.fromJson(Map<String, dynamic> json) {
    return ClothesDetails(
      size: json['size'],
      gender: json['gender'],
      brand: json['brand'],
      material: json['material'],
      color: json['color'],
      ageGroup: json['ageGroup'],
    );
  }
}

// Category-specific details for other materials
class OtherMaterialDetails {
  final String? materialType;
  final String? dimensions;
  final String? brand;
  final String? color;
  final bool isFunctional;
  final String? additionalInfo;

  OtherMaterialDetails({
    this.materialType,
    this.dimensions,
    this.brand,
    this.color,
    this.isFunctional = true,
    this.additionalInfo,
  });

  Map<String, dynamic> toJson() => {
    'materialType': materialType,
    'dimensions': dimensions,
    'brand': brand,
    'color': color,
    'isFunctional': isFunctional,
    'additionalInfo': additionalInfo,
  };

  factory OtherMaterialDetails.fromJson(Map<String, dynamic> json) {
    return OtherMaterialDetails(
      materialType: json['materialType'],
      dimensions: json['dimensions'],
      brand: json['brand'],
      color: json['color'],
      isFunctional: json['isFunctional'] ?? true,
      additionalInfo: json['additionalInfo'],
    );
  }
}

class Donation {
  final String id;
  final String title;
  final String description;
  final int quantity;
  final String foodType;
  final DonationStatus status;
  final String imageUrl;
  final String pickupTime;
  final String address;
  final String donorId;
  final String donorName;
  final double? latitude;
  final double? longitude;
  // RescueNet Enhancement - New fields
  final DonationCategory category;  // Food, Clothes, Other Materials
  final String? condition;  // For clothes: New/Used
  
  // Category-specific details
  final ClothesDetails? clothesDetails;
  final OtherMaterialDetails? otherMaterialDetails;

  Donation({
    required this.id,
    required this.title,
    required this.description,
    required this.quantity,
    required this.foodType,
    required this.status,
    required this.imageUrl,
    required this.pickupTime,
    required this.address,
    required this.donorId,
    required this.donorName,
    this.latitude,
    this.longitude,
    this.category = DonationCategory.food,  // Default to food for backward compatibility
    this.condition,
    this.clothesDetails,
    this.otherMaterialDetails,
  });

  factory Donation.fromJson(Map<String, dynamic> json) {
    // Parse category-specific details
    ClothesDetails? clothesDetails;
    OtherMaterialDetails? otherMaterialDetails;
    
    if (json['clothesDetails'] != null) {
      clothesDetails = ClothesDetails.fromJson(Map<String, dynamic>.from(json['clothesDetails']));
    }
    if (json['otherMaterialDetails'] != null) {
      otherMaterialDetails = OtherMaterialDetails.fromJson(Map<String, dynamic>.from(json['otherMaterialDetails']));
    }
    
    return Donation(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      quantity: json['quantity'] ?? 0,
      foodType: json['foodType'] ?? 'Veg',
      status: DonationStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => DonationStatus.available,
      ),
      imageUrl: json['imageUrl'] ?? '',
      pickupTime: json['pickupTime'] ?? '',
      address: json['address'] ?? '',
      donorId: json['donorId'] ?? '',
      donorName: json['donorName'] ?? '',
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      // RescueNet Enhancement - New fields
      category: DonationCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => DonationCategory.food,
      ),
      condition: json['condition'],
      clothesDetails: clothesDetails,
      otherMaterialDetails: otherMaterialDetails,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'quantity': quantity,
      'foodType': foodType,
      'status': status.name,
      'imageUrl': imageUrl,
      'pickupTime': pickupTime,
      'address': address,
      'donorId': donorId,
      'donorName': donorName,
      'latitude': latitude,
      'longitude': longitude,
      // RescueNet Enhancement - New fields
      'category': category.name,
      'condition': condition,
      'clothesDetails': clothesDetails?.toJson(),
      'otherMaterialDetails': otherMaterialDetails?.toJson(),
    };
  }

  Donation copyWith({
    String? id,
    String? title,
    String? description,
    int? quantity,
    String? foodType,
    DonationStatus? status,
    String? imageUrl,
    String? pickupTime,
    String? address,
    String? donorId,
    String? donorName,
    double? latitude,
    double? longitude,
    DonationCategory? category,
    String? condition,
    ClothesDetails? clothesDetails,
    OtherMaterialDetails? otherMaterialDetails,
  }) {
    return Donation(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      foodType: foodType ?? this.foodType,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      pickupTime: pickupTime ?? this.pickupTime,
      address: address ?? this.address,
      donorId: donorId ?? this.donorId,
      donorName: donorName ?? this.donorName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      clothesDetails: clothesDetails ?? this.clothesDetails,
      otherMaterialDetails: otherMaterialDetails ?? this.otherMaterialDetails,
    );
  }

  // Helper method to check if donation is valid for pickup
  bool get isValidForPickup {
    return status == DonationStatus.available;
  }
}
