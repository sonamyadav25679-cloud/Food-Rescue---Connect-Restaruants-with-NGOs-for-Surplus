import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/donation.dart';

class EmailService {
  // EmailJS configuration - Replace with your actual EmailJS values
  // Get these from https://www.emailjs.com/
  static const String _serviceId = 'service_foodrescue'; // Replace with your service ID
  static const String _templateId = 'template_foodrescue'; // Replace with your template ID
  static const String _publicKey = 'your_public_key'; // Replace with your public key
  static const String _privateKey = 'your_private_key'; // Replace with your private key

  // Gmail SMTP configuration (fallback - requires app password)
  static const String _gmailUsername = 'your_gmail@gmail.com'; // Replace with your Gmail
  static const String _gmailAppPassword = 'your_app_password'; // Generate app password in Gmail

  Future<bool> sendDonationRequestEmail({
    required User restaurant,
    required User ngo,
    required Donation donation,
  }) async {
    try {
      // Try EmailJS first (free service)
      final emailJSResult = await _sendViaEmailJS(
        toEmail: restaurant.email,
        subject: 'New Donation Request - FoodRescue',
        templateId: 'template_donation_request', // Create this template in EmailJS
        templateParams: {
          'to_name': restaurant.name,
          'from_name': ngo.name,
          'donation_title': donation.title,
          'donation_quantity': '${donation.quantity} ${donation.foodType}',
          'pickup_time': donation.pickupTime,
          'pickup_address': donation.address,
          'ngo_email': ngo.email,
          'ngo_phone': ngo.contactInfo ?? 'Not provided',
          'restaurant_email': restaurant.email,
        },
      );

      if (emailJSResult) {
        print('Donation request email sent successfully via EmailJS');
        return true;
      }

      // Fallback to Gmail SMTP (requires setup)
      print('EmailJS failed, trying Gmail SMTP fallback');
      return await _sendViaGmailSMTP(
        toEmail: restaurant.email,
        subject: 'New Donation Request - FoodRescue',
        body: _buildDonationRequestEmailBody(restaurant, ngo, donation),
      );
    } catch (e) {
      print('Error sending donation request email: $e');
      return false;
    }
  }

  Future<bool> sendWelcomeEmail({
    required User user,
  }) async {
    try {
      final emailJSResult = await _sendViaEmailJS(
        toEmail: user.email,
        subject: 'Welcome to FoodRescue!',
        templateId: 'template_welcome', // Create this template in EmailJS
        templateParams: {
          'to_name': user.name,
          'user_role': user.role.toString().split('.').last.toUpperCase(),
          'user_email': user.email,
        },
      );

      if (emailJSResult) {
        print('Welcome email sent successfully via EmailJS');
        return true;
      }

      // Fallback to Gmail SMTP
      return await _sendViaGmailSMTP(
        toEmail: user.email,
        subject: 'Welcome to FoodRescue!',
        body: _buildWelcomeEmailBody(user),
      );
    } catch (e) {
      print('Error sending welcome email: $e');
      return false;
    }
  }

  Future<bool> sendTestEmail({
    required String toEmail,
    required String subject,
    required String message,
  }) async {
    try {
      final emailJSResult = await _sendViaEmailJS(
        toEmail: toEmail,
        subject: subject,
        templateId: 'template_test', // Create this template in EmailJS
        templateParams: {
          'to_email': toEmail,
          'subject': subject,
          'message': message,
        },
      );

      if (emailJSResult) {
        print('Test email sent successfully via EmailJS');
        return true;
      }

      // Fallback to Gmail SMTP
      return await _sendViaGmailSMTP(
        toEmail: toEmail,
        subject: subject,
        body: message,
      );
    } catch (e) {
      print('Error sending test email: $e');
      return false;
    }
  }

  Future<bool> _sendViaEmailJS({
    required String toEmail,
    required String subject,
    required String templateId,
    required Map<String, dynamic> templateParams,
  }) async {
    try {
      final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'origin': 'http://localhost', // For development
        },
        body: jsonEncode({
          'service_id': _serviceId,
          'template_id': templateId,
          'user_id': _publicKey,
          'template_params': {
            ...templateParams,
            'to_email': toEmail,
            'subject': subject,
          },
          'accessToken': _privateKey,
        }),
      );

      print('EmailJS Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        return true;
      } else {
        print('EmailJS Error: ${response.body}');
        return false;
      }
    } catch (e) {
      print('EmailJS send failed: $e');
      return false;
    }
  }

  Future<bool> _sendViaGmailSMTP({
    required String toEmail,
    required String subject,
    required String body,
  }) async {
    try {
      // For demo purposes, we'll simulate sending
      // In a real implementation, you'd use smtp_client or similar
      print('📧 Simulating Gmail SMTP send to: $toEmail');
      print('📧 Subject: $subject');
      print('📧 Body: $body');

      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));

      // Simulate success
      print('✅ Email sent successfully (simulated)');
      return true;
    } catch (e) {
      print('❌ Gmail SMTP send failed: $e');
      return false;
    }
  }

  String _buildDonationRequestEmailBody(User restaurant, User ngo, Donation donation) {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>New Donation Request</title>
</head>
<body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333;">
    <div style="max-width: 600px; margin: 0 auto; padding: 20px;">
        <h2 style="color: #10B981;">New Donation Request - FoodRescue</h2>

        <p>Dear <strong>${restaurant.name}</strong>,</p>

        <p>You have received a new donation request from <strong>${ngo.name}</strong> (${ngo.role.toString().split('.').last}).</p>

        <div style="background-color: #f8f9fa; padding: 15px; border-radius: 5px; margin: 20px 0;">
            <h3>Donation Details:</h3>
            <ul>
                <li><strong>Title:</strong> ${donation.title}</li>
                <li><strong>Quantity:</strong> ${donation.quantity} ${donation.foodType}</li>
                <li><strong>Pickup Time:</strong> ${donation.pickupTime}</li>
                <li><strong>Address:</strong> ${donation.address}</li>
                <li><strong>Description:</strong> ${donation.description}</li>
            </ul>
        </div>

        <div style="background-color: #e3f2fd; padding: 15px; border-radius: 5px; margin: 20px 0;">
            <h3>NGO Contact Information:</h3>
            <ul>
                <li><strong>Name:</strong> ${ngo.name}</li>
                <li><strong>Email:</strong> ${ngo.email}</li>
                <li><strong>Phone:</strong> ${ngo.contactInfo ?? 'Not provided'}</li>
            </ul>
        </div>

        <p>Please log in to your FoodRescue account to accept or decline this request.</p>

        <div style="text-align: center; margin: 30px 0;">
            <a href="https://foodrescue-app.web.app" style="background-color: #10B981; color: white; padding: 12px 24px; text-decoration: none; border-radius: 5px; font-weight: bold;">Open FoodRescue App</a>
        </div>

        <p>Best regards,<br><strong>FoodRescue Team</strong></p>
    </div>
</body>
</html>
''';
  }

  String _buildWelcomeEmailBody(User user) {
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Welcome to FoodRescue</title>
</head>
<body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333;">
    <div style="max-width: 600px; margin: 0 auto; padding: 20px;">
        <h2 style="color: #10B981;">Welcome to FoodRescue! 🎉</h2>

        <p>Dear <strong>${user.name}</strong>,</p>

        <p>Welcome to FoodRescue! Thank you for joining our community dedicated to reducing food waste and helping those in need.</p>

        <div style="background-color: #f8f9fa; padding: 15px; border-radius: 5px; margin: 20px 0;">
            <h3>Your Account Details:</h3>
            <ul>
                <li><strong>Role:</strong> ${user.role.toString().split('.').last.toUpperCase()}</li>
                <li><strong>Email:</strong> ${user.email}</li>
            </ul>
        </div>

        <p>As a <strong>${user.role.toString().split('.').last}</strong>, you can now:</p>
        <ul>
            ${user.role == UserRole.restaurant
                ? '''
                <li>📍 Post surplus food donations</li>
                <li>🤝 Connect with local NGOs</li>
                <li>📊 Track your impact</li>
                <li>🔔 Receive donation requests</li>
                '''
                : '''
                <li>🔍 Browse available donations</li>
                <li>📍 Find nearby restaurants</li>
                <li>🚚 Request food pickup</li>
                <li>📱 Real-time messaging</li>
                '''
            }
        </ul>

        <div style="text-align: center; margin: 30px 0;">
            <a href="https://foodrescue-app.web.app" style="background-color: #10B981; color: white; padding: 12px 24px; text-decoration: none; border-radius: 5px; font-weight: bold;">Get Started Now</a>
        </div>

        <p>If you have any questions, feel free to contact our support team.</p>

        <p>Best regards,<br><strong>The FoodRescue Team</strong></p>

        <hr style="margin: 30px 0; border: none; border-top: 1px solid #eee;">
        <p style="font-size: 12px; color: #666;">
            This email was sent to ${user.email}. If you didn't create an account with FoodRescue, please ignore this email.
        </p>
    </div>
</body>
</html>
''';
  }
}