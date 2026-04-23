import 'package:flutter/material.dart';

class EmergencyAlert {
  final String id;
  final String ngoId;
  final String ngoName;
  final String title;
  final String description;
  final String urgencyLevel; // 'low', 'medium', 'high', 'critical'
  final int peopleAffected;
  final DateTime timestamp;
  final DateTime? expiresAt;
  final bool isActive;
  final List<String> requiredFoodTypes;
  final String? location;
  final double? latitude;
  final double? longitude;

  EmergencyAlert({
    required this.id,
    required this.ngoId,
    required this.ngoName,
    required this.title,
    required this.description,
    required this.urgencyLevel,
    required this.peopleAffected,
    required this.timestamp,
    this.expiresAt,
    this.isActive = true,
    this.requiredFoodTypes = const [],
    this.location,
    this.latitude,
    this.longitude,
  });

  factory EmergencyAlert.fromJson(Map<String, dynamic> json) {
    return EmergencyAlert(
      id: json['id'],
      ngoId: json['ngoId'],
      ngoName: json['ngoName'],
      title: json['title'],
      description: json['description'],
      urgencyLevel: json['urgencyLevel'],
      peopleAffected: json['peopleAffected'],
      timestamp: DateTime.parse(json['timestamp']),
      expiresAt: json['expiresAt'] != null ? DateTime.parse(json['expiresAt']) : null,
      isActive: json['isActive'] ?? true,
      requiredFoodTypes: List<String>.from(json['requiredFoodTypes'] ?? []),
      location: json['location'],
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ngoId': ngoId,
      'ngoName': ngoName,
      'title': title,
      'description': description,
      'urgencyLevel': urgencyLevel,
      'peopleAffected': peopleAffected,
      'timestamp': timestamp.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'isActive': isActive,
      'requiredFoodTypes': requiredFoodTypes,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  Color getUrgencyColor() {
    switch (urgencyLevel) {
      case 'critical':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'medium':
        return Colors.yellow;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData getUrgencyIcon() {
    switch (urgencyLevel) {
      case 'critical':
        return Icons.warning;
      case 'high':
        return Icons.error;
      case 'medium':
        return Icons.warning_amber;
      case 'low':
        return Icons.info;
      default:
        return Icons.help;
    }
  }

  String getUrgencyText() {
    switch (urgencyLevel) {
      case 'critical':
        return 'CRITICAL - Immediate action required';
      case 'high':
        return 'HIGH - Urgent assistance needed';
      case 'medium':
        return 'MEDIUM - Assistance requested';
      case 'low':
        return 'LOW - General support needed';
      default:
        return 'UNKNOWN';
    }
  }

  bool get isExpired {
    return expiresAt != null && DateTime.now().isAfter(expiresAt!);
  }

  EmergencyAlert copyWith({
    String? id,
    String? ngoId,
    String? ngoName,
    String? title,
    String? description,
    String? urgencyLevel,
    int? peopleAffected,
    DateTime? timestamp,
    DateTime? expiresAt,
    bool? isActive,
    List<String>? requiredFoodTypes,
    String? location,
    double? latitude,
    double? longitude,
  }) {
    return EmergencyAlert(
      id: id ?? this.id,
      ngoId: ngoId ?? this.ngoId,
      ngoName: ngoName ?? this.ngoName,
      title: title ?? this.title,
      description: description ?? this.description,
      urgencyLevel: urgencyLevel ?? this.urgencyLevel,
      peopleAffected: peopleAffected ?? this.peopleAffected,
      timestamp: timestamp ?? this.timestamp,
      expiresAt: expiresAt ?? this.expiresAt,
      isActive: isActive ?? this.isActive,
      requiredFoodTypes: requiredFoodTypes ?? this.requiredFoodTypes,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}