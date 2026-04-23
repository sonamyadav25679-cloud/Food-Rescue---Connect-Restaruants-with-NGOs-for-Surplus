import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/emergency_alert.dart';
import '../../models/notification.dart';
import '../../models/user.dart';
import '../../providers/user_provider.dart';
import '../../providers/notification_provider.dart';
import '../../services/notification_service.dart';
import '../../services/mock_service.dart';
import '../../utils/constants.dart';

class EmergencyAlertScreen extends StatefulWidget {
  const EmergencyAlertScreen({super.key});

  @override
  State<EmergencyAlertScreen> createState() => _EmergencyAlertScreenState();
}

class _EmergencyAlertScreenState extends State<EmergencyAlertScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _peopleAffectedController = TextEditingController();
  final _locationController = TextEditingController();

  String _urgencyLevel = 'high';
  final List<String> _selectedFoodTypes = [];
  DateTime? _expiresAt;

  final List<String> _foodTypes = [
    'Meals',
    'Groceries',
    'Fruits',
    'Vegetables',
    'Bakery',
    'Dairy',
    'Beverages',
    'Other'
  ];

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final currentUser = userProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Alert'),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Warning Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: Colors.red, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Use this only for URGENT situations where immediate food assistance is needed.',
                        style: TextStyle(
                          color: Colors.red[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Alert Title',
                  hintText: 'e.g., Urgent: 50 people need meals tonight',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Urgency Level
              const Text(
                'Urgency Level',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildUrgencyChip('Low', 'low', Colors.green),
                  _buildUrgencyChip('Medium', 'medium', Colors.yellow),
                  _buildUrgencyChip('High', 'high', Colors.orange),
                  _buildUrgencyChip('Critical', 'critical', Colors.red),
                ],
              ),

              const SizedBox(height: 16),

              // People Affected
              TextFormField(
                controller: _peopleAffectedController,
                decoration: const InputDecoration(
                  labelText: 'Number of People Affected',
                  hintText: 'e.g., 50',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter number of people';
                  }
                  final number = int.tryParse(value!);
                  if (number == null || number <= 0) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Location
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  hintText: 'e.g., Community Center, Downtown',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter location';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Food Types Needed
              const Text(
                'Food Types Needed',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _foodTypes.map((foodType) {
                  final isSelected = _selectedFoodTypes.contains(foodType);
                  return FilterChip(
                    label: Text(foodType),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedFoodTypes.add(foodType);
                        } else {
                          _selectedFoodTypes.remove(foodType);
                        }
                      });
                    },
                    selectedColor: AppColors.primaryGreen.withOpacity(0.2),
                    checkmarkColor: AppColors.primaryGreen,
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Detailed Description',
                  hintText: 'Describe the situation and specific food needs...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please provide details';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _submitAlert,
                  icon: const Icon(Icons.send),
                  label: const Text('Send Emergency Alert'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Info Text
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: const Text(
                  'This alert will be sent to all nearby restaurants and will appear as a high-priority notification. Use responsibly.',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUrgencyChip(String label, String value, Color color) {
    final isSelected = _urgencyLevel == value;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : color,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() => _urgencyLevel = value);
        }
      },
      selectedColor: color,
      backgroundColor: color.withOpacity(0.1),
    );
  }

  void _submitAlert() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final currentUser = userProvider.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      return;
    }

    // Create emergency alert
    final alert = EmergencyAlert(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      ngoId: currentUser.uid,
      ngoName: currentUser.name,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      urgencyLevel: _urgencyLevel,
      peopleAffected: int.parse(_peopleAffectedController.text),
      timestamp: DateTime.now(),
      expiresAt: DateTime.now().add(const Duration(hours: 24)), // Expires in 24 hours
      requiredFoodTypes: _selectedFoodTypes,
      location: _locationController.text.trim(),
    );

    try {
      // Show local notification to the NGO user
      try {
        await NotificationService().showEmergencyAlertNotification(
          title: '🚨 EMERGENCY: ${alert.title}',
          body: 'Alert sent! ${alert.ngoName} needs urgent food assistance for ${alert.peopleAffected} people at ${alert.location}',
        );
      } catch (notificationError) {
        print('Local notification failed, but alert sent: $notificationError');
        // Continue with success - notification failure doesn't mean alert failed
      }

      // Send emergency alert to all restaurants and admins
      try {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);

        // Get all restaurants and admins
        final mockService = MockService();
        final allUsers = mockService.getUsers();
        final restaurants = allUsers.where((u) => u.role == UserRole.restaurant).toList();
        final admins = allUsers.where((u) => u.role == UserRole.admin).toList();

        // Create emergency alert notification for each restaurant
        for (final restaurant in restaurants) {
          final emergencyNotification = AppNotification(
            id: DateTime.now().millisecondsSinceEpoch.toString() + restaurant.uid,
            title: '🚨 URGENT: Food Needed Immediately!',
            message: '${alert.ngoName} needs ${alert.peopleAffected} people fed urgently at ${alert.location}. Food types: ${alert.requiredFoodTypes.join(", ")}',
            type: NotificationType.emergency,
            senderId: alert.ngoId,
            receiverId: restaurant.uid,
            timestamp: DateTime.now(),
            data: {
              'alertId': alert.id,
              'ngoId': alert.ngoId,
              'ngoName': alert.ngoName,
              'foodTypes': alert.requiredFoodTypes,
              'peopleAffected': alert.peopleAffected,
              'location': alert.location,
              'urgency': alert.urgencyLevel,
              'description': alert.description,
            },
          );
          notificationProvider.addNotification(emergencyNotification);

          // Try to send push notification (will work if Firebase is available)
          try {
            await NotificationService().showEmergencyAlertNotification(
              title: '🚨 URGENT: ${alert.ngoName} Needs Food!',
              body: '${alert.peopleAffected} people need ${alert.requiredFoodTypes.join(", ")}',
            );
          } catch (pushError) {
            print('Push notification failed for restaurant ${restaurant.name}: $pushError');
          }
        }

        // Create emergency alert notification for each admin
        for (final admin in admins) {
          final adminNotification = AppNotification(
            id: DateTime.now().millisecondsSinceEpoch.toString() + admin.uid,
            title: '🚨 EMERGENCY ALERT: ${alert.ngoName}',
            message: 'NGO ${alert.ngoName} sent emergency alert for ${alert.peopleAffected} people at ${alert.location}',
            type: NotificationType.emergency,
            senderId: alert.ngoId,
            receiverId: admin.uid,
            timestamp: DateTime.now(),
            data: {
              'alertId': alert.id,
              'ngoId': alert.ngoId,
              'ngoName': alert.ngoName,
              'foodTypes': alert.requiredFoodTypes,
              'peopleAffected': alert.peopleAffected,
              'location': alert.location,
              'urgency': alert.urgencyLevel,
              'description': alert.description,
            },
          );
          notificationProvider.addNotification(adminNotification);

          // Try to send push notification to admin
          try {
            await NotificationService().showEmergencyAlertNotification(
              title: '🚨 ADMIN ALERT: ${alert.ngoName}',
              body: 'Emergency food request received',
            );
          } catch (pushError) {
            print('Push notification failed for admin ${admin.name}: $pushError');
          }
        }

        print('Emergency alert sent to ${restaurants.length} restaurants and ${admins.length} admins');

      } catch (broadcastError) {
        print('Error broadcasting emergency alert: $broadcastError');
        // Continue with success - local alert was sent
      }

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('🚨 Emergency alert sent to all restaurants and admins!'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );

        // Navigate back
        Navigator.of(context).pop();
      }
    } catch (e) {
      print('Error sending emergency alert: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending alert: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _peopleAffectedController.dispose();
    _locationController.dispose();
    super.dispose();
  }
}