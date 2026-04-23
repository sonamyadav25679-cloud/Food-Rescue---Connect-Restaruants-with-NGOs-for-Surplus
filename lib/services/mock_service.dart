import '../models/user.dart';
import '../models/donation.dart';
import '../models/notification.dart';
import '../models/message.dart';
import '../utils/constants.dart';

class MockService {
  static final MockService _instance = MockService._internal();
  factory MockService() => _instance;
  MockService._internal();

  final List<User> _users = [
    User(
      uid: 'rest001',
      name: 'Green Spoon Restaurant',
      email: 'green@spoon.com',
      role: UserRole.restaurant,
      address: 'Connaught Place, New Delhi',
      contactInfo: '+91 9876543210',
      profileImageUrl: 'assets/images/restaurant_profile.svg',
      latitude: 28.6327,
      longitude: 77.2195,
    ),
    User(
      uid: 'ngo001',
      name: 'Helping Hands NGO',
      email: 'contact@helpinghands.org',
      role: UserRole.ngo,
      address: 'Karol Bagh, New Delhi',
      contactInfo: '+91 9876543211',
      profileImageUrl: 'assets/images/ngo_profile.svg',
      latitude: 28.6517,
      longitude: 77.1921,
    ),
    User(
      uid: 'rest002',
      name: 'Spicy Bites',
      email: 'info@spicybites.com',
      role: UserRole.restaurant,
      address: 'Rajouri Garden, New Delhi',
      contactInfo: '+91 9876543213',
      profileImageUrl: 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=150&h=150&fit=crop&crop=center',
      latitude: 28.6476,
      longitude: 77.1235,
    ),
    User(
      uid: 'rest003',
      name: 'Fresh Foods',
      email: 'contact@freshfoods.in',
      role: UserRole.restaurant,
      address: 'Lajpat Nagar, New Delhi',
      contactInfo: '+91 9876543214',
      profileImageUrl: 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=150&h=150&fit=crop&crop=center',
      latitude: 28.5700,
      longitude: 77.2432,
    ),
    User(
      uid: 'rest004',
      name: 'Pizza Palace',
      email: 'orders@pizzapalace.in',
      role: UserRole.restaurant,
      address: 'Karol Bagh, New Delhi',
      contactInfo: '+91 9876543215',
      profileImageUrl: 'https://images.unsplash.com/photo-1571997478779-2adcbbe9ab2f?w=150&h=150&fit=crop&crop=center',
      latitude: 28.6538,
      longitude: 77.1887,
    ),
    User(
      uid: 'rest005',
      name: 'Healthy Bites',
      email: 'hello@healthybites.com',
      role: UserRole.restaurant,
      address: 'South Extension, New Delhi',
      contactInfo: '+91 9876543216',
      profileImageUrl: 'https://images.unsplash.com/photo-1551782450-17144efb5723?w=150&h=150&fit=crop&crop=center',
      latitude: 28.5686,
      longitude: 77.2197,
    ),
    User(
      uid: 'ngo002',
      name: 'Food for All',
      email: 'support@foodforall.org',
      role: UserRole.ngo,
      address: 'Rohini, New Delhi',
      contactInfo: '+91 9876543217',
      profileImageUrl: 'https://images.unsplash.com/photo-1488521787991-ed7bbaae773c?w=150&h=150&fit=crop&crop=center',
      latitude: 28.7325,
      longitude: 77.1198,
    ),
    User(
      uid: 'ngo003',
      name: 'Community Kitchen',
      email: 'info@communitykitchen.in',
      role: UserRole.ngo,
      address: 'Dwarka, New Delhi',
      contactInfo: '+91 9876543218',
      profileImageUrl: 'https://images.unsplash.com/photo-1593113598332-cd288d649433?w=150&h=150&fit=crop&crop=center',
      latitude: 28.5823,
      longitude: 77.0500,
    ),
    User(
      uid: 'admin001',
      name: 'Admin User',
      email: 'admin@foodrescue.com',
      role: UserRole.admin,
      address: 'Delhi, India',
      contactInfo: '+91 9876543212',
      profileImageUrl: 'assets/images/admin_profile.svg',
      latitude: 28.6139,
      longitude: 77.2090,
    ),
    // RescueNet - Individual users
    User(
      uid: 'ind001',
      name: 'John Individual',
      email: 'john@example.com',
      role: UserRole.individual,
      address: 'Saket, New Delhi',
      contactInfo: '+91 9876543220',
      profileImageUrl: '',
      latitude: 28.5200,
      longitude: 77.2100,
    ),
  ];

  final List<AppNotification> _notifications = [];
  final List<Message> _messages = [];

  final List<Donation> _donations = [
    Donation(
      id: 'don001',
      title: '10 Veg Meals',
      description: 'Fresh leftover meals packed and ready for pickup.',
      quantity: 10,
      foodType: 'Veg',
      status: DonationStatus.available,
      imageUrl: 'assets/images/veg_meals.svg',
      pickupTime: '7:00 PM - 9:00 PM',
      address: 'Connaught Place, New Delhi',
      donorId: 'rest001',
      donorName: 'Green Spoon Restaurant',
    ),
    Donation(
      id: 'don002',
      title: '15 Bread Packets',
      description: 'Sealed bread packets leftover from the day.',
      quantity: 15,
      foodType: 'Veg',
      status: DonationStatus.pending,
      imageUrl: 'assets/images/bread.svg',
      pickupTime: '6:00 PM - 8:00 PM',
      address: 'Connaught Place, New Delhi',
      donorId: 'rest001',
      donorName: 'Green Spoon Restaurant',
    ),
    Donation(
      id: 'don003',
      title: '20 Chicken Meals',
      description: 'Non-veg meals prepared fresh today.',
      quantity: 20,
      foodType: 'Non-Veg',
      status: DonationStatus.available,
      imageUrl: 'assets/images/chicken_meals.svg',
      pickupTime: '8:00 PM - 10:00 PM',
      address: 'Rajouri Garden, New Delhi',
      donorId: 'rest002',
      donorName: 'Spicy Bites',
    ),
    Donation(
      id: 'don004',
      title: '5 Fruit Baskets',
      description: 'Assorted fresh fruits for distribution.',
      quantity: 5,
      foodType: 'Veg',
      status: DonationStatus.collected,
      imageUrl: 'assets/images/fruits.svg',
      pickupTime: '5:00 PM - 7:00 PM',
      address: 'Lajpat Nagar, New Delhi',
      donorId: 'rest003',
      donorName: 'Fresh Foods',
    ),
    Donation(
      id: 'don005',
      title: '25 Pizza Slices',
      description: 'Leftover pizza slices from dinner rush.',
      quantity: 25,
      foodType: 'Veg',
      status: DonationStatus.available,
      imageUrl: 'assets/images/pizza.svg',
      pickupTime: '9:00 PM - 11:00 PM',
      address: 'Karol Bagh, New Delhi',
      donorId: 'rest004',
      donorName: 'Pizza Palace',
    ),
    Donation(
      id: 'don006',
      title: '12 Salad Bowls',
      description: 'Fresh garden salads ready to serve.',
      quantity: 12,
      foodType: 'Veg',
      status: DonationStatus.available,
      imageUrl: 'assets/images/veg_meals.svg',
      pickupTime: '6:00 PM - 8:00 PM',
      address: 'South Extension, New Delhi',
      donorId: 'rest005',
      donorName: 'Healthy Bites',
    ),
    // RescueNet - New donation categories
    Donation(
      id: 'don007',
      title: 'Winter Jackets',
      description: 'New winter jackets for donation. Various sizes available.',
      quantity: 15,
      foodType: 'Clothes',
      status: DonationStatus.available,
      imageUrl: '',
      pickupTime: '10:00 AM - 6:00 PM',
      address: 'Saket, New Delhi',
      donorId: 'ind001',
      donorName: 'John Individual',
      category: DonationCategory.clothes,
      condition: 'New',
    ),
  ];

  List<User> getUsers() => _users;

  List<Donation> getDonations() => _donations;

  List<Donation> getAvailableDonations() =>
      _donations.where((d) => d.status == DonationStatus.available).toList();

  List<Donation> getDonationsByDonor(String donorId) =>
      _donations.where((d) => d.donorId == donorId).toList();

  List<Donation> getRequestedDonations(String ngoId) =>
      _donations.where((d) => d.status == DonationStatus.pending).toList();

  List<Donation> getAllDonations() => _donations;

  User? getUserById(String uid) {
    try {
      return _users.firstWhere((u) => u.uid == uid);
    } catch (e) {
      return null;
    }
  }

  User? getUserByEmail(String email) {
    try {
      return _users.firstWhere((u) => u.email == email);
    } catch (e) {
      return null;
    }
  }

  void addDonation(Donation donation) {
    _donations.add(donation);
    // Notify all NGOs about new donation
    final ngos = _users.where((u) => u.role == UserRole.ngo).toList();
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
      _notifications.add(notification);
    }

    // Notify admin about new donation
    final admins = _users.where((u) => u.role == UserRole.admin).toList();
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
      _notifications.add(notification);
    }
  }

  void updateDonationStatus(String donationId, DonationStatus status) {
    final index = _donations.indexWhere((d) => d.id == donationId);
    if (index != -1) {
      _donations[index] = _donations[index].copyWith(status: status);
    }
  }

  void requestDonation(String donationId, String ngoId) {
    updateDonationStatus(donationId, DonationStatus.pending);

    // Find the donation and create notification for restaurant
    final donation = _donations.firstWhere((d) => d.id == donationId);
    final ngo = _users.firstWhere((u) => u.uid == ngoId);

    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'New Donation Request!',
      message: '${ngo.name} requested your donation: ${donation.title}',
      type: NotificationType.donationRequested,
      senderId: ngoId,
      receiverId: donation.donorId,
      timestamp: DateTime.now(),
      data: {'donationId': donationId, 'ngoId': ngoId},
    );
    _notifications.add(notification);

    // Notify admin about the request
    final admins = _users.where((u) => u.role == UserRole.admin).toList();
    for (final admin in admins) {
      final adminNotification = AppNotification(
        id: DateTime.now().millisecondsSinceEpoch.toString() + admin.uid,
        title: 'New Donation Request',
        message: '${ngo.name} requested ${donation.donorName}\'s donation: ${donation.title}',
        type: NotificationType.donationRequested,
        senderId: ngoId,
        receiverId: admin.uid,
        timestamp: DateTime.now(),
        data: {'donationId': donationId, 'ngoId': ngoId, 'restaurantId': donation.donorId},
      );
      _notifications.add(adminNotification);
    }

    // Create initial message
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: ngoId,
      receiverId: donation.donorId,
      content: 'Hi! I\'m interested in your ${donation.title} donation. Can we coordinate pickup?',
      timestamp: DateTime.now(),
      donationId: donationId,
    );
    _messages.add(message);
  }

  // Mock login - accepts any credentials for demo
  User? login(String email, String password, UserRole role) {
    // For demo purposes, accept any email/password combination
    try {
      // Return the first user of the selected role
      return _users.firstWhere((u) => u.role == role);
    } catch (e) {
      // If no user exists for this role, create a demo user
      return _createDemoUser(role);
    }
  }

  // Create a demo user for a given role
  User _createDemoUser(UserRole role) {
    String name;
    String email;
    String uid;
    
    switch (role) {
      case UserRole.restaurant:
        name = 'Demo Restaurant';
        email = 'demo@restaurant.com';
        uid = 'demo_restaurant';
        break;
      case UserRole.ngo:
        name = 'Demo NGO';
        email = 'demo@ngo.com';
        uid = 'demo_ngo';
        break;
      case UserRole.individual:
        name = 'Demo Individual';
        email = 'demo@individual.com';
        uid = 'demo_individual';
        break;
      case UserRole.admin:
        name = 'Demo Admin';
        email = 'demo@admin.com';
        uid = 'demo_admin';
        break;
    }
    
    final newUser = User(
      uid: uid,
      name: name,
      email: email,
      role: role,
      address: 'Delhi, India',
      contactInfo: '+91 9876543000',
      profileImageUrl: '',
      latitude: 28.6139,
      longitude: 77.2090,
    );
    _users.add(newUser);
    return newUser;
  }

  // Mock register - checks for existing users
  User? register(String name, String email, String password, UserRole role) {
    // Check if user with this email already exists
    final existingUser = _users.firstWhere(
      (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
      orElse: () => User(uid: '', name: '', email: '', role: UserRole.ngo, address: '', contactInfo: '', profileImageUrl: ''),
    );

    if (existingUser.uid.isNotEmpty) {
      // User already exists
      return null;
    }

    // Create new user with mock location (Delhi area)
    final newUser = User(
      uid: 'user${_users.length + 1}',
      name: name.trim(),
      email: email.trim().toLowerCase(),
      role: role,
      address: 'Delhi, India',
      contactInfo: '',
      profileImageUrl: '',
      latitude: 28.6139 + (_users.length * 0.01), // Slightly different locations
      longitude: 77.2090 + (_users.length * 0.01),
    );
    _users.add(newUser);
    return newUser;
  }

  // Statistics for admin
  int getTotalRestaurants() => _users.where((u) => u.role == UserRole.restaurant).length;
  int getTotalNGOs() => _users.where((u) => u.role == UserRole.ngo).length;
  int getTotalDonations() => _donations.length;
  int getTotalRequests() => _donations.where((d) => d.status != DonationStatus.available).length;

  // Notifications
  List<AppNotification> getNotifications(String userId) =>
      _notifications.where((n) => n.receiverId == userId).toList();

  List<AppNotification> getUnreadNotifications(String userId) =>
      _notifications.where((n) => n.receiverId == userId && !n.isRead).toList();

  void markNotificationAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }

  void createNotification(AppNotification notification) {
    _notifications.add(notification);
  }

  // Messages
  List<Message> getMessages(String userId) =>
      _messages.where((m) => m.senderId == userId || m.receiverId == userId).toList();

  List<Message> getConversation(String userId1, String userId2) =>
      _messages.where((m) =>
          (m.senderId == userId1 && m.receiverId == userId2) ||
          (m.senderId == userId2 && m.receiverId == userId1)).toList();

  void sendMessage(Message message) {
    _messages.add(message);
    // Create notification for receiver
    final sender = _users.firstWhere((u) => u.uid == message.senderId);
    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'New Message',
      message: '${sender.name}: ${message.content}',
      type: NotificationType.messageReceived,
      senderId: message.senderId,
      receiverId: message.receiverId,
      timestamp: DateTime.now(),
      data: {'messageId': message.id},
    );
    _notifications.add(notification);
  }

  void updateDonation(Donation donation) {
    final index = _donations.indexWhere((d) => d.id == donation.id);
    if (index != -1) {
      _donations[index] = donation;
    }
  }

  void deleteDonation(String donationId) {
    _donations.removeWhere((d) => d.id == donationId);
  }

  void markMessageAsRead(String messageId) {
    final index = _messages.indexWhere((m) => m.id == messageId);
    if (index != -1) {
      _messages[index] = _messages[index].copyWith(isRead: true);
    }
  }
}
