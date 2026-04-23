import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  request,
  donationUpdate,
  system,
  messageReceived,
  donationExpired,
  requestAccepted,
  requestRejected,
  donationCollected
}

class FirebaseNotification {
  final String id;
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;
  final Map<String, dynamic>? data;

  FirebaseNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.isRead = false,
    required this.createdAt,
    this.data,
  });

  // Convert to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
      'type': type.name,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
      'data': data,
    };
  }

  // Create from Firestore document
  factory FirebaseNotification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return FirebaseNotification(
      id: data['id'] ?? doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      type: NotificationType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => NotificationType.system,
      ),
      isRead: data['isRead'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      data: data['data'] as Map<String, dynamic>?,
    );
  }

  // Copy with method for updates
  FirebaseNotification copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    NotificationType? type,
    bool? isRead,
    DateTime? createdAt,
    Map<String, dynamic>? data,
  }) {
    return FirebaseNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      data: data ?? this.data,
    );
  }

  // Create notification for new donation request
  factory FirebaseNotification.request({
    required String id,
    required String restaurantId,
    required String ngoName,
    required String donationTitle,
  }) {
    return FirebaseNotification(
      id: id,
      userId: restaurantId,
      title: 'New Donation Request',
      body: '$ngoName requested your donation: $donationTitle',
      type: NotificationType.request,
      createdAt: DateTime.now(),
      data: {
        'ngoName': ngoName,
        'donationTitle': donationTitle,
      },
    );
  }

  // Create notification for donation status update
  factory FirebaseNotification.donationUpdate({
    required String id,
    required String userId,
    required String donationTitle,
    required String status,
  }) {
    return FirebaseNotification(
      id: id,
      userId: userId,
      title: 'Donation Status Updated',
      body: 'Your donation "$donationTitle" status changed to: $status',
      type: NotificationType.donationUpdate,
      createdAt: DateTime.now(),
      data: {
        'donationTitle': donationTitle,
        'status': status,
      },
    );
  }

  // Create notification for request status update
  factory FirebaseNotification.requestUpdate({
    required String id,
    required String userId,
    required String donationTitle,
    required String status,
  }) {
    String title;
    String body;

    switch (status.toLowerCase()) {
      case 'accepted':
        title = 'Request Accepted';
        body = 'Your request for "$donationTitle" has been accepted!';
        break;
      case 'rejected':
        title = 'Request Rejected';
        body = 'Your request for "$donationTitle" has been rejected.';
        break;
      case 'collected':
        title = 'Donation Collected';
        body = 'Donation "$donationTitle" has been collected successfully!';
        break;
      default:
        title = 'Request Update';
        body = 'Your request for "$donationTitle" status: $status';
    }

    return FirebaseNotification(
      id: id,
      userId: userId,
      title: title,
      body: body,
      type: NotificationType.donationUpdate,
      createdAt: DateTime.now(),
      data: {
        'donationTitle': donationTitle,
        'status': status,
      },
    );
  }

  // Create system notification
  factory FirebaseNotification.system({
    required String id,
    required String userId,
    required String title,
    required String body,
  }) {
    return FirebaseNotification(
      id: id,
      userId: userId,
      title: title,
      body: body,
      type: NotificationType.system,
      createdAt: DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'FirebaseNotification(id: $id, title: $title, type: $type, isRead: $isRead)';
  }
}