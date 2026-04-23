import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/donation.dart';
import '../models/notification.dart';
import '../models/message.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:5000/api';

  // Get all donations
  Future<List<Donation>> getDonations() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/donations'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Donation.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load donations');
      }
    } catch (e) {
      throw Exception('Error fetching donations: $e');
    }
  }

  // Get available donations
  Future<List<Donation>> getAvailableDonations() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/donations/available'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Donation.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load available donations');
      }
    } catch (e) {
      throw Exception('Error fetching available donations: $e');
    }
  }

  // Add donation
  Future<Donation> addDonation(Donation donation) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/donations'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(donation.toJson()),
      );
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return Donation.fromJson(data);
      } else {
        throw Exception('Failed to add donation');
      }
    } catch (e) {
      throw Exception('Error adding donation: $e');
    }
  }

  // Update donation status
  Future<void> updateDonationStatus(String donationId, DonationStatus status) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/donations/$donationId/status'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': status.name}),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update donation status');
      }
    } catch (e) {
      throw Exception('Error updating donation status: $e');
    }
  }

  // Get donations by donor
  Future<List<Donation>> getDonationsByDonor(String donorId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/donations?donorId=$donorId'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Donation.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load donations by donor');
      }
    } catch (e) {
      throw Exception('Error fetching donations by donor: $e');
    }
  }

  // Get requested donations by NGO
  Future<List<Donation>> getRequestedDonations(String ngoId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/donations/requested?ngoId=$ngoId'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Donation.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load requested donations');
      }
    } catch (e) {
      throw Exception('Error fetching requested donations: $e');
    }
  }

  // Get all users
  Future<List<User>> getUsers() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/users'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load users');
      }
    } catch (e) {
      throw Exception('Error fetching users: $e');
    }
  }

  // Get user by ID
  Future<User?> getUserById(String uid) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/users/$uid'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return User.fromJson(data);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load user');
      }
    } catch (e) {
      throw Exception('Error fetching user: $e');
    }
  }

  // Login
  Future<User?> login(String email, String password, UserRole role) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': email,
          'password': password,
          'role': role.name,
        }),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return User.fromJson(data['user']);
      } else {
        return null;
      }
    } catch (e) {
      throw Exception('Error logging in: $e');
    }
  }

  // Register
  Future<User> register(String name, String email, String password, UserRole role) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
          'role': role.name,
        }),
      );
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return User.fromJson(data['user']);
      } else {
        throw Exception('Failed to register');
      }
    } catch (e) {
      throw Exception('Error registering: $e');
    }
  }

  // Statistics
  Future<Map<String, int>> getStatistics() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/statistics'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'totalRestaurants': data['totalRestaurants'] ?? 0,
          'totalNGOs': data['totalNGOs'] ?? 0,
          'totalDonations': data['totalDonations'] ?? 0,
          'totalRequests': data['totalRequests'] ?? 0,
        };
      } else {
        throw Exception('Failed to load statistics');
      }
    } catch (e) {
      throw Exception('Error fetching statistics: $e');
    }
  }

  // Notifications
  Future<List<AppNotification>> getNotifications(String userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/notifications?userId=$userId'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => AppNotification.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load notifications');
      }
    } catch (e) {
      throw Exception('Error fetching notifications: $e');
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/notifications/$notificationId/read'),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to mark notification as read');
      }
    } catch (e) {
      throw Exception('Error marking notification as read: $e');
    }
  }

  // Messages
  Future<List<Message>> getMessages(String userId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/messages?userId=$userId'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Message.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load messages');
      }
    } catch (e) {
      throw Exception('Error fetching messages: $e');
    }
  }

  Future<Message> sendMessage(Message message) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/messages'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(message.toJson()),
      );
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return Message.fromJson(data);
      } else {
        throw Exception('Failed to send message');
      }
    } catch (e) {
      throw Exception('Error sending message: $e');
    }
  }

  Future<void> updateDonation(Donation donation) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/donations/${donation.id}'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(donation.toJson()),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update donation');
      }
    } catch (e) {
      throw Exception('Error updating donation: $e');
    }
  }

  Future<void> deleteDonation(String donationId) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/donations/$donationId'));
      if (response.statusCode != 200) {
        throw Exception('Failed to delete donation');
      }
    } catch (e) {
      throw Exception('Error deleting donation: $e');
    }
  }

  Future<void> markMessageAsRead(String messageId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/messages/$messageId/read'),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to mark message as read');
      }
    } catch (e) {
      throw Exception('Error marking message as read: $e');
    }
  }

  // NGO-specific API functions

  // Register NGO
  Future<User> registerNgo({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String address,
    String? description,
    String? registrationNumber,
    String? contactPerson,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/ngo/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
          'address': address,
          'description': description ?? '',
          'registrationNumber': registrationNumber ?? '',
          'contactPerson': contactPerson ?? '',
        }),
      );
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return User.fromJson(data['user']);
      } else if (response.statusCode == 400) {
        final data = json.decode(response.body);
        throw Exception(data['error'] ?? 'Email already registered');
      } else {
        throw Exception('Failed to register NGO');
      }
    } catch (e) {
      throw Exception('Error registering NGO: $e');
    }
  }

  // Get NGO profile
  Future<Map<String, dynamic>> getNgoProfile(String ngoId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/ngo/profile/$ngoId'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else if (response.statusCode == 404) {
        throw Exception('NGO not found');
      } else {
        throw Exception('Failed to load NGO profile');
      }
    } catch (e) {
      throw Exception('Error fetching NGO profile: $e');
    }
  }

  // Update NGO profile
  Future<Map<String, dynamic>> updateNgoProfile({
    required String ngoId,
    String? name,
    String? phone,
    String? address,
    String? description,
    String? registrationNumber,
    String? contactPerson,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/ngo/profile/$ngoId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          if (name != null) 'name': name,
          if (phone != null) 'phone': phone,
          if (address != null) 'address': address,
          if (description != null) 'description': description,
          if (registrationNumber != null) 'registrationNumber': registrationNumber,
          if (contactPerson != null) 'contactPerson': contactPerson,
        }),
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else if (response.statusCode == 404) {
        throw Exception('NGO not found');
      } else {
        throw Exception('Failed to update NGO profile');
      }
    } catch (e) {
      throw Exception('Error updating NGO profile: $e');
    }
  }

  // Get NGO donation history
  Future<List<Donation>> getNgoDonationHistory(String ngoId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/ngo/history/$ngoId'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Donation.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load NGO donation history');
      }
    } catch (e) {
      throw Exception('Error fetching NGO donation history: $e');
    }
  }

  // Get NGO statistics
  Future<Map<String, int>> getNgoStatistics(String ngoId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/ngo/statistics/$ngoId'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'totalRequests': data['totalRequests'] ?? 0,
          'pendingRequests': data['pendingRequests'] ?? 0,
          'collectedDonations': data['collectedDonations'] ?? 0,
          'completedDonations': data['completedDonations'] ?? 0,
          'totalItemsReceived': data['totalItemsReceived'] ?? 0,
        };
      } else {
        throw Exception('Failed to load NGO statistics');
      }
    } catch (e) {
      throw Exception('Error fetching NGO statistics: $e');
    }
  }

  // Get all NGOs (for admin)
  Future<List<Map<String, dynamic>>> getAllNgos() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/ngos'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Map<String, dynamic>.from(json)).toList();
      } else {
        throw Exception('Failed to load NGOs');
      }
    } catch (e) {
      throw Exception('Error fetching NGOs: $e');
    }
  }

  // Verify NGO (admin only)
  Future<void> verifyNgo(String ngoId, bool verified) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/ngo/verify/$ngoId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'verified': verified}),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to verify NGO');
      }
    } catch (e) {
      throw Exception('Error verifying NGO: $e');
    }
  }
}
