import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/firebase_donation.dart';
import '../models/firebase_user.dart';
import '../services/firebase_donation_service.dart';

class FirebaseDonationProvider with ChangeNotifier {
  final FirebaseDonationService _donationService = FirebaseDonationService();

  List<FirebaseDonation> _availableDonations = [];
  List<FirebaseDonation> _myDonations = [];
  List<FirebaseDonation> _allDonations = [];
  bool _isLoading = false;

  List<FirebaseDonation> get availableDonations => _availableDonations;
  List<FirebaseDonation> get myDonations => _myDonations;
  List<FirebaseDonation> get allDonations => _allDonations;
  bool get isLoading => _isLoading;

  // Load available donations
  Future<void> loadAvailableDonations() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Get first snapshot from stream
      final donations = await _donationService.getAvailableDonations().first;
      _availableDonations = donations;
    } catch (e) {
      print('Error loading available donations: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load donations by restaurant
  Future<void> loadMyDonations(String restaurantId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Get first snapshot from stream
      final donations = await _donationService.getDonationsByRestaurant(restaurantId).first;
      _myDonations = donations;
    } catch (e) {
      print('Error loading my donations: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load all donations (admin)
  Future<void> loadAllDonations() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Get first snapshot from stream
      final donations = await _donationService.getAllDonations().first;
      _allDonations = donations;
    } catch (e) {
      print('Error loading all donations: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add new donation
  Future<bool> addDonation({
    required String restaurantId,
    required String title,
    required String description,
    required int quantity,
    required String foodType,
    required DateTime pickupTimeStart,
    required DateTime pickupTimeEnd,
    required String address,
    double? latitude,
    double? longitude,
    List<XFile>? images,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final donation = await _donationService.addDonation(
        restaurantId: restaurantId,
        title: title,
        description: description,
        quantity: quantity,
        foodType: foodType,
        pickupTimeStart: pickupTimeStart,
        pickupTimeEnd: pickupTimeEnd,
        address: address,
        latitude: latitude,
        longitude: longitude,
        images: images,
      );

      if (donation != null) {
        // Add to local lists
        _myDonations.insert(0, donation);
        if (donation.status == DonationStatus.available) {
          _availableDonations.insert(0, donation);
        }
        _allDonations.insert(0, donation);

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Error adding donation: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update donation
  Future<bool> updateDonation({
    required String donationId,
    String? title,
    String? description,
    int? quantity,
    String? foodType,
    DateTime? pickupTimeStart,
    DateTime? pickupTimeEnd,
    String? address,
    double? latitude,
    double? longitude,
    List<XFile>? newImages,
  }) async {
    try {
      await _donationService.updateDonation(
        donationId: donationId,
        title: title,
        description: description,
        quantity: quantity,
        foodType: foodType,
        pickupTimeStart: pickupTimeStart,
        pickupTimeEnd: pickupTimeEnd,
        address: address,
        latitude: latitude,
        longitude: longitude,
        newImages: newImages,
      );

      // Update local lists
      _updateDonationInList(_myDonations, donationId, title: title, description: description, quantity: quantity, foodType: foodType, pickupTimeStart: pickupTimeStart, pickupTimeEnd: pickupTimeEnd, address: address, latitude: latitude, longitude: longitude);
      _updateDonationInList(_availableDonations, donationId, title: title, description: description, quantity: quantity, foodType: foodType, pickupTimeStart: pickupTimeStart, pickupTimeEnd: pickupTimeEnd, address: address, latitude: latitude, longitude: longitude);
      _updateDonationInList(_allDonations, donationId, title: title, description: description, quantity: quantity, foodType: foodType, pickupTimeStart: pickupTimeStart, pickupTimeEnd: pickupTimeEnd, address: address, latitude: latitude, longitude: longitude);

      notifyListeners();
      return true;
    } catch (e) {
      print('Error updating donation: $e');
      return false;
    }
  }

  // Update donation status
  Future<bool> updateDonationStatus(String donationId, DonationStatus status) async {
    try {
      await _donationService.updateDonationStatus(
        donationId: donationId,
        status: status,
      );

      // Update local lists
      _updateDonationInList(_myDonations, donationId, status: status);
      _updateDonationInList(_availableDonations, donationId, status: status);
      _updateDonationInList(_allDonations, donationId, status: status);

      // Remove from available if no longer available
      if (status != DonationStatus.available) {
        _availableDonations.removeWhere((d) => d.id == donationId);
      }

      notifyListeners();
      return true;
    } catch (e) {
      print('Error updating donation status: $e');
      return false;
    }
  }

  // Update donation location
  Future<bool> updateDonationLocation(String donationId, double latitude, double longitude) async {
    try {
      await _donationService.updateDonationLocation(
        donationId: donationId,
        latitude: latitude,
        longitude: longitude,
      );

      // Update local lists
      _updateDonationInList(_myDonations, donationId, latitude: latitude, longitude: longitude);
      _updateDonationInList(_availableDonations, donationId, latitude: latitude, longitude: longitude);
      _updateDonationInList(_allDonations, donationId, latitude: latitude, longitude: longitude);

      notifyListeners();
      return true;
    } catch (e) {
      print('Error updating donation location: $e');
      return false;
    }
  }

  // Delete donation
  Future<bool> deleteDonation(String donationId) async {
    try {
      await _donationService.deleteDonation(donationId);

      // Remove from local lists
      _myDonations.removeWhere((d) => d.id == donationId);
      _availableDonations.removeWhere((d) => d.id == donationId);
      _allDonations.removeWhere((d) => d.id == donationId);

      notifyListeners();
      return true;
    } catch (e) {
      print('Error deleting donation: $e');
      return false;
    }
  }

  // Get donation by ID
  Future<FirebaseDonation?> getDonationById(String donationId) async {
    return await _donationService.getDonationById(donationId);
  }

  // Search donations
  Future<void> searchDonations({
    String? query,
    String? foodType,
    DonationStatus? status,
    double? maxDistance,
    double? userLat,
    double? userLng,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Get search results
      final donations = await _donationService.searchDonations(
        query: query,
        foodType: foodType,
        maxDistance: maxDistance,
        userLat: userLat,
        userLng: userLng,
      );
      _availableDonations = donations;
    } catch (e) {
      print('Error searching donations: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get nearby donations
  Future<void> loadNearbyDonations({
    required double userLat,
    required double userLng,
    double radiusKm = 10.0,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Get nearby donations
      final donations = await _donationService.getNearbyDonations(
        latitude: userLat,
        longitude: userLng,
        radiusKm: radiusKm,
      );
      _availableDonations = donations;
    } catch (e) {
      print('Error loading nearby donations: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get donation statistics
  Future<Map<String, dynamic>> getDonationStatistics() async {
    return await _donationService.getDonationStatistics();
  }

  // Listen to donation changes
  Stream<FirebaseDonation?> getDonationStream(String donationId) {
    return _donationService.getDonationStream(donationId);
  }

  // Helper method to update donation in list
  void _updateDonationInList(
    List<FirebaseDonation> list,
    String donationId, {
    String? title,
    String? description,
    int? quantity,
    String? foodType,
    DonationStatus? status,
    DateTime? pickupTimeStart,
    DateTime? pickupTimeEnd,
    String? address,
    double? latitude,
    double? longitude,
  }) {
    final index = list.indexWhere((d) => d.id == donationId);
    if (index != -1) {
      list[index] = list[index].copyWith(
        title: title,
        description: description,
        quantity: quantity,
        foodType: foodType,
        status: status,
        pickupTimeStart: pickupTimeStart,
        pickupTimeEnd: pickupTimeEnd,
        address: address,
        latitude: latitude,
        longitude: longitude,
      );
    }
  }

  // Clear search/filter
  void clearSearch() {
    loadAvailableDonations();
  }
}