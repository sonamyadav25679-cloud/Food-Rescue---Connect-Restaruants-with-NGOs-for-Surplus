import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/donation.dart';
import '../models/notification.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/mock_service.dart';
import 'firebase_notification_provider.dart';
import '../services/firebase_donation_service.dart';
import 'notification_provider.dart';
import 'package:overlay_support/overlay_support.dart';
import '../services/email_service.dart';
import '../services/notification_service.dart';

class DonationProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final MockService _mockService = MockService();
  FirebaseDonationService? _firebaseService;

  bool _useFirebase = false;
  List<Donation> _availableDonations = [];
  List<Donation> _myDonations = [];
  List<Donation> _requestedDonations = [];
  List<Donation> _allDonations = [];
  bool _isLoading = false;

  List<Donation> get availableDonations => _availableDonations;
  List<Donation> get myDonations => _myDonations;
  List<Donation> get requestedDonations => _requestedDonations;
  List<Donation> get allDonations => _allDonations;
  bool get isLoading => _isLoading;

  // Set whether to use Firebase or mock data
  void setUseFirebase(bool useFirebase) {
    _useFirebase = useFirebase;
    // Create Firebase service only when Firebase is available
    if (useFirebase && _firebaseService == null) {
      try {
        _firebaseService = FirebaseDonationService();
      } catch (e) {
        print('Failed to create FirebaseDonationService: $e');
        _firebaseService = null;
      }
    }
  }

  Future<void> loadAvailableDonations() async {
    _isLoading = true;
    notifyListeners();

    try {
      _availableDonations = await _apiService.getAvailableDonations();
    } catch (e) {
      // Fallback to mock data
      print('Error loading available donations: $e, using mock data');
      _availableDonations = _mockService.getAvailableDonations();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMyDonations(String donorId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _myDonations = await _apiService.getDonationsByDonor(donorId);
    } catch (e) {
      print('Error loading my donations: $e, using mock data');
      _myDonations = _mockService.getDonationsByDonor(donorId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadRequestedDonations(String ngoId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _requestedDonations = await _apiService.getRequestedDonations(ngoId);
    } catch (e) {
      print('Error loading requested donations: $e, using mock data');
      _requestedDonations = _mockService.getRequestedDonations(ngoId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAllDonations() async {
    _isLoading = true;
    notifyListeners();

    try {
      _allDonations = await _apiService.getDonations();
    } catch (e) {
      print('Error loading all donations: $e, using mock data');
      _allDonations = _mockService.getAllDonations();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addDonation(Donation donation, BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      final addedDonation = await _apiService.addDonation(donation);
      _myDonations.add(addedDonation);
      _availableDonations.add(addedDonation);
      // Notify NGOs about new donation (handled by API service)
    } catch (e) {
      print('Error adding donation: $e, using mock');
      _mockService.addDonation(donation);
      _myDonations.add(donation);
      _availableDonations.add(donation);

      // Notify NGOs and admin about new donation
      try {
        final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
        final ngos = _mockService.getUsers().where((u) => u.role == UserRole.ngo).toList();
        final admins = _mockService.getUsers().where((u) => u.role == UserRole.admin).toList();

        for (final ngo in ngos) {
          final notification = AppNotification(
            id: DateTime.now().millisecondsSinceEpoch.toString() + ngo.uid,
            title: 'New Donation Available!',
            message: '${donation.donorName} added ${donation.title} - ${donation.quantity} ${donation.foodType}',
            type: NotificationType.donationAdded,
            senderId: donation.donorId,
            receiverId: ngo.uid,
            timestamp: DateTime.now(),
            data: {'donationId': donation.id},
          );
          notificationProvider.addNotification(notification);
        }

        for (final admin in admins) {
          final notification = AppNotification(
            id: DateTime.now().millisecondsSinceEpoch.toString() + admin.uid,
            title: 'New Donation Added',
            message: '${donation.donorName} added ${donation.title} - ${donation.quantity} ${donation.foodType}',
            type: NotificationType.donationAdded,
            senderId: donation.donorId,
            receiverId: admin.uid,
            timestamp: DateTime.now(),
            data: {'donationId': donation.id},
          );
          notificationProvider.addNotification(notification);
        }

        // Show in-app notification for the restaurant
        showSimpleNotification(
          const Text('Donation Added', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          subtitle: Text('Your ${donation.title} is now available for NGOs', style: const TextStyle(color: Colors.white)),
          background: Colors.green.shade600,
          duration: const Duration(seconds: 4),
        );
      } catch (e) {
        print('Error creating notifications: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> requestDonation(String donationId, String ngoId, BuildContext context) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.updateDonationStatus(donationId, DonationStatus.pending);

      // Update local lists
      final index = _availableDonations.indexWhere((d) => d.id == donationId);
      if (index != -1) {
        final donation = _availableDonations[index];
        _availableDonations[index] = donation.copyWith(status: DonationStatus.pending);
        _requestedDonations.add(_availableDonations[index]);
        _availableDonations.removeAt(index);

        // Send notification to restaurant and admin
        try {
          final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);

          // Create notification for restaurant
          final restaurantNotification = AppNotification(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: 'New Donation Request',
            message: 'NGO User requested your donation: ${donation.title}',
            type: NotificationType.donationRequested,
            senderId: ngoId,
            receiverId: donation.donorId,
            timestamp: DateTime.now(),
            data: {'donationId': donationId},
          );

          notificationProvider.addNotification(restaurantNotification);

          // Create notification for admin
          final admins = _mockService.getUsers().where((u) => u.role == UserRole.admin).toList();
          for (final admin in admins) {
            final adminNotification = AppNotification(
              id: DateTime.now().millisecondsSinceEpoch.toString() + admin.uid,
              title: 'New Donation Request',
              message: 'NGO User requested ${donation.donorName}\'s donation: ${donation.title}',
              type: NotificationType.donationRequested,
              senderId: ngoId,
              receiverId: admin.uid,
              timestamp: DateTime.now(),
              data: {'donationId': donationId, 'ngoId': ngoId, 'restaurantId': donation.donorId},
            );
            notificationProvider.addNotification(adminNotification);
          }

          // Show in-app notification popup
          showSimpleNotification(
            const Text('Donation Requested', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text('Your ${donation.title} has been requested by an NGO', style: const TextStyle(color: Colors.white)),
            background: Colors.blue.shade600,
            duration: const Duration(seconds: 4),
          );

          // Send push notification
          try {
            await NotificationService().showDonationRequestNotification(
              restaurantName: donation.donorName,
              foodType: donation.foodType,
              quantity: donation.quantity,
            );
          } catch (e) {
            print('Error sending push notification: $e');
          }
        } catch (e) {
          print('Error sending notification: $e');
        }
      }
    } catch (e) {
      print('Error requesting donation: $e, using mock');
      _mockService.requestDonation(donationId, ngoId);
      // Update local lists
      final index = _availableDonations.indexWhere((d) => d.id == donationId);
      if (index != -1) {
        final donation = _availableDonations[index];
        _availableDonations[index] = donation.copyWith(status: DonationStatus.pending);
        _requestedDonations.add(_availableDonations[index]);
        _availableDonations.removeAt(index);

        // Send notification to restaurant (mock)
        try {
          final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);

          // Create notification for restaurant
          final restaurantNotification = AppNotification(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: 'New Donation Request',
            message: 'NGO User requested your donation: ${donation.title}',
            type: NotificationType.donationRequested,
            senderId: ngoId,
            receiverId: donation.donorId,
            timestamp: DateTime.now(),
            data: {'donationId': donationId},
          );

          notificationProvider.addNotification(restaurantNotification);

          // Send email to restaurant
          final emailService = EmailService();
          final ngoUser = _mockService.getUserById(ngoId);
          final restaurantUser = _mockService.getUserById(donation.donorId);
          if (ngoUser != null && restaurantUser != null) {
            emailService.sendDonationRequestEmail(
              restaurant: restaurantUser,
              ngo: ngoUser,
              donation: donation,
            );
          }

          // Show in-app notification popup
          showSimpleNotification(
            const Text('Donation Requested', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text('Your ${donation.title} has been requested by an NGO', style: const TextStyle(color: Colors.white)),
            background: Colors.blue.shade600,
            duration: const Duration(seconds: 4),
          );
        } catch (e) {
          print('Error sending notification: $e');
        }
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateDonationStatus(String donationId, DonationStatus status) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.updateDonationStatus(donationId, status);

      // Update local lists
      _updateDonationInList(_availableDonations, donationId, status);
      _updateDonationInList(_myDonations, donationId, status);
      _updateDonationInList(_requestedDonations, donationId, status);
    } catch (e) {
      print('Error updating donation status: $e, using mock');
      _mockService.updateDonationStatus(donationId, status);
      // Update local lists
      _updateDonationInList(_availableDonations, donationId, status);
      _updateDonationInList(_myDonations, donationId, status);
      _updateDonationInList(_requestedDonations, donationId, status);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _updateDonationInList(List<Donation> list, String donationId, DonationStatus status) {
    final index = list.indexWhere((d) => d.id == donationId);
    if (index != -1) {
      list[index] = list[index].copyWith(status: status);
    }
  }

  Future<void> updateDonation(Donation donation) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.updateDonation(donation);

      // Update local lists
      _updateDonationInList(_myDonations, donation.id, donation.status);
      _updateDonationInList(_availableDonations, donation.id, donation.status);
      _updateDonationInList(_requestedDonations, donation.id, donation.status);
      _updateDonationInList(_allDonations, donation.id, donation.status);

      // Also update the full donation object in my donations
      final myIndex = _myDonations.indexWhere((d) => d.id == donation.id);
      if (myIndex != -1) {
        _myDonations[myIndex] = donation;
      }
    } catch (e) {
      print('Error updating donation: $e, using mock');
      _mockService.updateDonation(donation);
      // Update local lists
      _updateDonationInList(_myDonations, donation.id, donation.status);
      _updateDonationInList(_availableDonations, donation.id, donation.status);
      _updateDonationInList(_requestedDonations, donation.id, donation.status);
      _updateDonationInList(_allDonations, donation.id, donation.status);

      // Also update the full donation object in my donations
      final myIndex = _myDonations.indexWhere((d) => d.id == donation.id);
      if (myIndex != -1) {
        _myDonations[myIndex] = donation;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteDonation(String donationId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.deleteDonation(donationId);

      // Remove from local lists
      _myDonations.removeWhere((d) => d.id == donationId);
      _availableDonations.removeWhere((d) => d.id == donationId);
      _requestedDonations.removeWhere((d) => d.id == donationId);
      _allDonations.removeWhere((d) => d.id == donationId);
    } catch (e) {
      print('Error deleting donation: $e, using mock');
      _mockService.deleteDonation(donationId);
      // Remove from local lists
      _myDonations.removeWhere((d) => d.id == donationId);
      _availableDonations.removeWhere((d) => d.id == donationId);
      _requestedDonations.removeWhere((d) => d.id == donationId);
      _allDonations.removeWhere((d) => d.id == donationId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Donation> searchDonations(String query) {
    if (query.isEmpty) return _availableDonations;
    return _availableDonations.where((donation) =>
      donation.title.toLowerCase().contains(query.toLowerCase()) ||
      donation.description.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }
}
