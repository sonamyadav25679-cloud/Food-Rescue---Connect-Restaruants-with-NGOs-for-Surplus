import 'package:cloud_firestore/cloud_firestore.dart';

enum RequestStatus { pending, accepted, rejected, collected, completed }

class FirebaseRequest {
  final String id;
  final String donationId;
  final String ngoId;
  final String restaurantId;
  final RequestStatus status;
  final String? message;
  final DateTime requestedAt;
  final DateTime? updatedAt;
  final String? ngoName;
  final String? restaurantName;
  final String? donationTitle;

  FirebaseRequest({
    required this.id,
    required this.donationId,
    required this.ngoId,
    required this.restaurantId,
    required this.status,
    this.message,
    required this.requestedAt,
    this.updatedAt,
    this.ngoName,
    this.restaurantName,
    this.donationTitle,
  });

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'donationId': donationId,
      'ngoId': ngoId,
      'restaurantId': restaurantId,
      'status': status.name,
      'message': message,
      'requestedAt': Timestamp.fromDate(requestedAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'ngoName': ngoName,
      'restaurantName': restaurantName,
      'donationTitle': donationTitle,
    };
  }

  // Create from Firestore document
  factory FirebaseRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return FirebaseRequest(
      id: data['id'] ?? doc.id,
      donationId: data['donationId'] ?? '',
      ngoId: data['ngoId'] ?? '',
      restaurantId: data['restaurantId'] ?? '',
      status: RequestStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => RequestStatus.pending,
      ),
      message: data['message'],
      requestedAt: (data['requestedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      ngoName: data['ngoName'],
      restaurantName: data['restaurantName'],
      donationTitle: data['donationTitle'],
    );
  }

  // Copy with method for updates
  FirebaseRequest copyWith({
    String? id,
    String? donationId,
    String? ngoId,
    String? restaurantId,
    RequestStatus? status,
    String? message,
    DateTime? requestedAt,
    DateTime? updatedAt,
    String? ngoName,
    String? restaurantName,
    String? donationTitle,
  }) {
    return FirebaseRequest(
      id: id ?? this.id,
      donationId: donationId ?? this.donationId,
      ngoId: ngoId ?? this.ngoId,
      restaurantId: restaurantId ?? this.restaurantId,
      status: status ?? this.status,
      message: message ?? this.message,
      requestedAt: requestedAt ?? this.requestedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      ngoName: ngoName ?? this.ngoName,
      restaurantName: restaurantName ?? this.restaurantName,
      donationTitle: donationTitle ?? this.donationTitle,
    );
  }

  // Check if request is active
  bool get isActive => status == RequestStatus.pending || status == RequestStatus.accepted;

  // Check if request is completed
  bool get isCompleted => status == RequestStatus.collected || status == RequestStatus.completed;

  @override
  String toString() {
    return 'FirebaseRequest(id: $id, donationId: $donationId, ngoId: $ngoId, status: $status)';
  }
}