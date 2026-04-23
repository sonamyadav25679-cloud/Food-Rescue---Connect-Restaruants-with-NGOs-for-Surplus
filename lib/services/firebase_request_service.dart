import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/firebase_request.dart';
import '../models/firebase_notification.dart';
import 'firebase_notification_service.dart';

class FirebaseRequestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseNotificationService _notificationService = FirebaseNotificationService();

  // Create a new request
  Future<FirebaseRequest> createRequest({
    required String donationId,
    required String ngoId,
    required String restaurantId,
    String? message,
  }) async {
    try {
      // Check if request already exists
      final existingRequest = await _getExistingRequest(donationId, ngoId);
      if (existingRequest != null) {
        return existingRequest;
      }

      final requestId = _firestore.collection('requests').doc().id;

      final request = FirebaseRequest(
        id: requestId,
        donationId: donationId,
        ngoId: ngoId,
        restaurantId: restaurantId,
        status: RequestStatus.pending,
        message: message,
        requestedAt: DateTime.now(),
      );

      await _firestore.collection('requests').doc(requestId).set(request.toFirestore());

      // Notify restaurant about new request
      await _notifyRestaurantOfRequest(request);

      return request;
    } catch (e) {
      print('Error creating request: $e');
      rethrow;
    }
  }

  // Update request status
  Future<void> updateRequestStatus({
    required String requestId,
    required RequestStatus status,
  }) async {
    try {
      await _firestore.collection('requests').doc(requestId).update({
        'status': status.name,
        'updatedAt': Timestamp.now(),
      });

      // Get request details for notifications
      final request = await getRequestById(requestId);
      if (request != null) {
        await _notifyRequestStatusUpdate(request, status);
      }
    } catch (e) {
      print('Error updating request status: $e');
      rethrow;
    }
  }

  // Get request by ID
  Future<FirebaseRequest?> getRequestById(String requestId) async {
    try {
      final doc = await _firestore.collection('requests').doc(requestId).get();
      if (doc.exists) {
        return FirebaseRequest.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting request: $e');
      return null;
    }
  }

  // Get requests by NGO
  Stream<List<FirebaseRequest>> getRequestsByNgo(String ngoId) {
    return _firestore
        .collection('requests')
        .where('ngoId', isEqualTo: ngoId)
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => FirebaseRequest.fromFirestore(doc)).toList();
    });
  }

  // Get requests by restaurant
  Stream<List<FirebaseRequest>> getRequestsByRestaurant(String restaurantId) {
    return _firestore
        .collection('requests')
        .where('restaurantId', isEqualTo: restaurantId)
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => FirebaseRequest.fromFirestore(doc)).toList();
    });
  }

  // Get requests by donation
  Stream<List<FirebaseRequest>> getRequestsByDonation(String donationId) {
    return _firestore
        .collection('requests')
        .where('donationId', isEqualTo: donationId)
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => FirebaseRequest.fromFirestore(doc)).toList();
    });
  }

  // Get all requests (admin)
  Stream<List<FirebaseRequest>> getAllRequests() {
    return _firestore
        .collection('requests')
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => FirebaseRequest.fromFirestore(doc)).toList();
    });
  }

  // Delete request
  Future<void> deleteRequest(String requestId) async {
    try {
      await _firestore.collection('requests').doc(requestId).delete();
    } catch (e) {
      print('Error deleting request: $e');
      rethrow;
    }
  }

  // Check if NGO has already requested a donation
  Future<FirebaseRequest?> _getExistingRequest(String donationId, String ngoId) async {
    try {
      final snapshot = await _firestore
          .collection('requests')
          .where('donationId', isEqualTo: donationId)
          .where('ngoId', isEqualTo: ngoId)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return FirebaseRequest.fromFirestore(snapshot.docs.first);
      }
      return null;
    } catch (e) {
      print('Error checking existing request: $e');
      return null;
    }
  }

  // Notify restaurant about new request
  Future<void> _notifyRestaurantOfRequest(FirebaseRequest request) async {
    try {
      // Get NGO and donation details for notification
      final ngoDoc = await _firestore.collection('users').doc(request.ngoId).get();
      final donationDoc = await _firestore.collection('donations').doc(request.donationId).get();

      if (ngoDoc.exists && donationDoc.exists) {
        final ngoData = ngoDoc.data()!;
        final donationData = donationDoc.data()!;

        final notification = FirebaseNotification.request(
          id: _firestore.collection('notifications').doc().id,
          restaurantId: request.restaurantId,
          ngoName: ngoData['name'] ?? 'NGO',
          donationTitle: donationData['title'] ?? 'Donation',
        );

        await _notificationService.createNotification(notification);
      }
    } catch (e) {
      print('Error notifying restaurant: $e');
    }
  }

  // Notify about request status updates
  Future<void> _notifyRequestStatusUpdate(FirebaseRequest request, RequestStatus status) async {
    try {
      // Get donation details
      final donationDoc = await _firestore.collection('donations').doc(request.donationId).get();

      if (donationDoc.exists) {
        final donationData = donationDoc.data()!;
        final donationTitle = donationData['title'] ?? 'Donation';

        // Notify NGO about status change
        final notification = FirebaseNotification.requestUpdate(
          id: _firestore.collection('notifications').doc().id,
          userId: request.ngoId,
          donationTitle: donationTitle,
          status: status.name,
        );

        await _notificationService.createNotification(notification);

        // If request is accepted, also notify restaurant
        if (status == RequestStatus.accepted) {
          final restaurantNotification = FirebaseNotification.system(
            id: _firestore.collection('notifications').doc().id,
            userId: request.restaurantId,
            title: 'Request Accepted',
            body: 'Your donation "$donationTitle" request has been accepted.',
          );

          await _notificationService.createNotification(restaurantNotification);
        }
      }
    } catch (e) {
      print('Error notifying request status update: $e');
    }
  }

  // Get request statistics
  Future<Map<String, dynamic>> getRequestStatistics() async {
    try {
      final snapshot = await _firestore.collection('requests').get();

      int total = snapshot.docs.length;
      int pending = 0;
      int accepted = 0;
      int rejected = 0;
      int collected = 0;
      int completed = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final status = data['status'] as String?;

        switch (status) {
          case 'pending':
            pending++;
            break;
          case 'accepted':
            accepted++;
            break;
          case 'rejected':
            rejected++;
            break;
          case 'collected':
            collected++;
            break;
          case 'completed':
            completed++;
            break;
        }
      }

      return {
        'total': total,
        'pending': pending,
        'accepted': accepted,
        'rejected': rejected,
        'collected': collected,
        'completed': completed,
      };
    } catch (e) {
      print('Error getting request statistics: $e');
      return {
        'total': 0,
        'pending': 0,
        'accepted': 0,
        'rejected': 0,
        'collected': 0,
        'completed': 0,
      };
    }
  }

  // Listen to request changes in real-time
  Stream<FirebaseRequest?> getRequestStream(String requestId) {
    return _firestore.collection('requests').doc(requestId).snapshots().map((doc) {
      if (doc.exists) {
        return FirebaseRequest.fromFirestore(doc);
      }
      return null;
    });
  }
}