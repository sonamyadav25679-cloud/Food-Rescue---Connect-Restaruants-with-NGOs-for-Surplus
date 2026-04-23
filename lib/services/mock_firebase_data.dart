import '../models/firebase_user.dart';
import '../models/firebase_donation.dart';
import '../models/firebase_request.dart';
import '../models/firebase_notification.dart';

class MockFirebaseData {
  // Mock Users
  static final List<FirebaseUser> mockUsers = [
    FirebaseUser(
      uid: 'rest001',
      name: 'Green Spoon Restaurant',
      email: 'green@spoon.com',
      role: UserRole.restaurant,
      phone: '+91 9876543210',
      address: 'Connaught Place, New Delhi',
      profileImageUrl: 'https://i.imgur.com/9Yz5W0T.png',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      verified: true,
      latitude: 28.6324,
      longitude: 77.2194,
    ),
    FirebaseUser(
      uid: 'rest002',
      name: 'Spicy Bites',
      email: 'info@spicybites.com',
      role: UserRole.restaurant,
      phone: '+91 9876543211',
      address: 'Rajouri Garden, New Delhi',
      profileImageUrl: 'https://i.imgur.com/8Yz5W0T.png',
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
      verified: true,
      latitude: 28.6495,
      longitude: 77.1235,
    ),
    FirebaseUser(
      uid: 'ngo001',
      name: 'Helping Hands NGO',
      email: 'contact@helpinghands.org',
      role: UserRole.ngo,
      phone: '+91 9876543212',
      address: 'Karol Bagh, New Delhi',
      profileImageUrl: 'https://i.imgur.com/7Yz5W0T.png',
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
      verified: true,
      latitude: 28.6517,
      longitude: 77.1892,
    ),
    FirebaseUser(
      uid: 'ngo002',
      name: 'Food for All Foundation',
      email: 'info@foodforall.org',
      role: UserRole.ngo,
      phone: '+91 9876543213',
      address: 'Lajpat Nagar, New Delhi',
      profileImageUrl: 'https://i.imgur.com/6Yz5W0T.png',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      verified: true,
      latitude: 28.5789,
      longitude: 77.2074,
    ),
    FirebaseUser(
      uid: 'admin001',
      name: 'Admin User',
      email: 'admin@foodrescue.com',
      role: UserRole.admin,
      phone: '+91 9876543214',
      address: 'Delhi, India',
      profileImageUrl: 'https://i.imgur.com/5Yz5W0T.png',
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
      verified: true,
    ),
  ];

  // Mock Donations
  static final List<FirebaseDonation> mockDonations = [
    FirebaseDonation(
      id: 'don001',
      restaurantId: 'rest001',
      title: '10 Veg Meals',
      description: 'Fresh leftover meals packed and ready for pickup. Includes rice, dal, vegetables, and chapati.',
      quantity: 10,
      foodType: 'Veg',
      status: DonationStatus.available,
      imageUrls: ['https://i.imgur.com/XkP8m7G.jpg'],
      pickupTimeStart: DateTime.now().add(const Duration(hours: 2)),
      pickupTimeEnd: DateTime.now().add(const Duration(hours: 4)),
      address: 'Connaught Place, New Delhi',
      latitude: 28.6324,
      longitude: 77.2194,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    FirebaseDonation(
      id: 'don002',
      restaurantId: 'rest001',
      title: '15 Bread Packets',
      description: 'Sealed bread packets leftover from the day. Fresh and hygienic.',
      quantity: 15,
      foodType: 'Veg',
      status: DonationStatus.pending,
      imageUrls: ['https://i.imgur.com/6n0zKX5.jpg'],
      pickupTimeStart: DateTime.now().add(const Duration(hours: 1)),
      pickupTimeEnd: DateTime.now().add(const Duration(hours: 3)),
      address: 'Connaught Place, New Delhi',
      latitude: 28.6324,
      longitude: 77.2194,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    FirebaseDonation(
      id: 'don003',
      restaurantId: 'rest002',
      title: '20 Chicken Meals',
      description: 'Non-veg meals prepared fresh today. Packed in hygienic containers.',
      quantity: 20,
      foodType: 'Non-Veg',
      status: DonationStatus.available,
      imageUrls: ['https://i.imgur.com/5n0zKX5.jpg'],
      pickupTimeStart: DateTime.now().add(const Duration(hours: 3)),
      pickupTimeEnd: DateTime.now().add(const Duration(hours: 5)),
      address: 'Rajouri Garden, New Delhi',
      latitude: 28.6495,
      longitude: 77.1235,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    FirebaseDonation(
      id: 'don004',
      restaurantId: 'rest002',
      title: '5 Fruit Baskets',
      description: 'Assorted fresh fruits for distribution. Apples, bananas, oranges.',
      quantity: 5,
      foodType: 'Veg',
      status: DonationStatus.collected,
      imageUrls: ['https://i.imgur.com/4n0zKX5.jpg'],
      pickupTimeStart: DateTime.now().subtract(const Duration(hours: 2)),
      pickupTimeEnd: DateTime.now().subtract(const Duration(hours: 1)),
      address: 'Rajouri Garden, New Delhi',
      latitude: 28.6495,
      longitude: 77.1235,
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    ),
    FirebaseDonation(
      id: 'don005',
      restaurantId: 'rest001',
      title: '25 Vegetable Cutlets',
      description: 'Homemade vegetable cutlets. Perfect for distribution.',
      quantity: 25,
      foodType: 'Veg',
      status: DonationStatus.available,
      imageUrls: ['https://i.imgur.com/3n0zKX5.jpg'],
      pickupTimeStart: DateTime.now().add(const Duration(hours: 4)),
      pickupTimeEnd: DateTime.now().add(const Duration(hours: 6)),
      address: 'Connaught Place, New Delhi',
      latitude: 28.6324,
      longitude: 77.2194,
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
    ),
  ];

  // Mock Requests
  static final List<FirebaseRequest> mockRequests = [
    FirebaseRequest(
      id: 'req001',
      donationId: 'don002',
      ngoId: 'ngo001',
      restaurantId: 'rest001',
      status: RequestStatus.pending,
      message: 'We can pick this up within 2 hours.',
      requestedAt: DateTime.now().subtract(const Duration(hours: 1)),
      ngoName: 'Helping Hands NGO',
      restaurantName: 'Green Spoon Restaurant',
      donationTitle: '15 Bread Packets',
    ),
    FirebaseRequest(
      id: 'req002',
      donationId: 'don004',
      ngoId: 'ngo002',
      restaurantId: 'rest002',
      status: RequestStatus.completed,
      message: 'Successfully collected the fruits.',
      requestedAt: DateTime.now().subtract(const Duration(hours: 5)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 3)),
      ngoName: 'Food for All Foundation',
      restaurantName: 'Spicy Bites',
      donationTitle: '5 Fruit Baskets',
    ),
    FirebaseRequest(
      id: 'req003',
      donationId: 'don001',
      ngoId: 'ngo002',
      restaurantId: 'rest001',
      status: RequestStatus.accepted,
      message: 'We need these meals urgently.',
      requestedAt: DateTime.now().subtract(const Duration(minutes: 30)),
      updatedAt: DateTime.now().subtract(const Duration(minutes: 15)),
      ngoName: 'Food for All Foundation',
      restaurantName: 'Green Spoon Restaurant',
      donationTitle: '10 Veg Meals',
    ),
  ];

  // Mock Notifications
  static final List<FirebaseNotification> mockNotifications = [
    FirebaseNotification.request(
      id: 'notif001',
      restaurantId: 'rest001',
      ngoName: 'Helping Hands NGO',
      donationTitle: '15 Bread Packets',
    ),
    FirebaseNotification.donationUpdate(
      id: 'notif002',
      userId: 'ngo002',
      donationTitle: '5 Fruit Baskets',
      status: 'collected',
    ),
    FirebaseNotification.system(
      id: 'notif003',
      userId: 'rest001',
      title: 'Welcome to FoodRescue!',
      body: 'Thank you for joining our mission to reduce food waste.',
    ),
    FirebaseNotification.requestUpdate(
      id: 'notif004',
      userId: 'ngo002',
      donationTitle: '10 Veg Meals',
      status: 'accepted',
    ),
  ];

  // Helper methods
  static FirebaseUser? getUserById(String uid) {
    return mockUsers.firstWhere(
      (user) => user.uid == uid,
      orElse: () => null as FirebaseUser,
    );
  }

  static FirebaseUser? getUserByEmail(String email) {
    return mockUsers.firstWhere(
      (user) => user.email == email,
      orElse: () => null as FirebaseUser,
    );
  }

  static List<FirebaseDonation> getDonationsByRestaurant(String restaurantId) {
    return mockDonations.where((donation) => donation.restaurantId == restaurantId).toList();
  }

  static List<FirebaseDonation> getAvailableDonations() {
    return mockDonations.where((donation) => donation.status == DonationStatus.available).toList();
  }

  static List<FirebaseRequest> getRequestsByNgo(String ngoId) {
    return mockRequests.where((request) => request.ngoId == ngoId).toList();
  }

  static List<FirebaseRequest> getRequestsByRestaurant(String restaurantId) {
    return mockRequests.where((request) => request.restaurantId == restaurantId).toList();
  }

  static List<FirebaseNotification> getNotificationsForUser(String userId) {
    return mockNotifications.where((notification) => notification.userId == userId).toList();
  }

  // Statistics
  static Map<String, dynamic> getUserStatistics() {
    int restaurants = mockUsers.where((u) => u.role == UserRole.restaurant).length;
    int ngos = mockUsers.where((u) => u.role == UserRole.ngo).length;
    int admins = mockUsers.where((u) => u.role == UserRole.admin).length;

    return {
      'totalUsers': mockUsers.length,
      'restaurants': restaurants,
      'ngos': ngos,
      'admins': admins,
    };
  }

  static Map<String, dynamic> getDonationStatistics() {
    int total = mockDonations.length;
    int available = mockDonations.where((d) => d.status == DonationStatus.available).length;
    int pending = mockDonations.where((d) => d.status == DonationStatus.pending).length;
    int collected = mockDonations.where((d) => d.status == DonationStatus.collected).length;
    int completed = mockDonations.where((d) => d.status == DonationStatus.completed).length;

    return {
      'total': total,
      'available': available,
      'pending': pending,
      'collected': collected,
      'completed': completed,
    };
  }

  static Map<String, dynamic> getRequestStatistics() {
    int total = mockRequests.length;
    int pending = mockRequests.where((r) => r.status == RequestStatus.pending).length;
    int accepted = mockRequests.where((r) => r.status == RequestStatus.accepted).length;
    int rejected = mockRequests.where((r) => r.status == RequestStatus.rejected).length;
    int collected = mockRequests.where((r) => r.status == RequestStatus.collected).length;
    int completed = mockRequests.where((r) => r.status == RequestStatus.completed).length;

    return {
      'total': total,
      'pending': pending,
      'accepted': accepted,
      'rejected': rejected,
      'collected': collected,
      'completed': completed,
    };
  }
}