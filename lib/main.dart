import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:overlay_support/overlay_support.dart';
import 'firebase_config.dart';
import 'providers/auth_provider.dart';
import 'providers/donation_provider.dart';
import 'providers/user_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/firebase_user_provider.dart';
import 'providers/firebase_donation_provider.dart';
import 'providers/firebase_notification_provider.dart';
import 'providers/firebase_message_provider.dart';
import 'providers/location_provider.dart';
import 'models/donation.dart';
import 'models/user.dart';
import 'screens/splash/splash_screen.dart';
import 'screens/auth/role_selection.dart';
import 'screens/auth/auth_success_dashboard.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/restaurant/restaurant_home.dart';
import 'screens/ngo/ngo_home.dart';
import 'screens/individual/individual_home.dart';
import 'screens/admin/admin_dashboard.dart';
import 'screens/admin/view_all_donations.dart';
import 'screens/admin/manage_users.dart';
import 'screens/admin/reports_screen.dart';
import 'screens/admin/admin_settings_screen.dart';
import 'screens/common/profile_screen.dart';
import 'screens/common/settings_screen.dart';
import 'screens/common/about_screen.dart';
import 'screens/common/notifications_screen.dart';
import 'screens/common/messages_screen.dart';
import 'screens/common/live_map_screen.dart';
import 'screens/common/info_screen.dart';
import 'screens/common/impact_dashboard.dart';
import 'screens/ngo/browse_donations.dart';
import 'screens/ngo/emergency_alert_screen.dart';
import 'services/notification_service.dart';
import 'screens/ngo/my_requests.dart';
import 'screens/ngo/ngo_settings_screen.dart';
import 'screens/ngo/ngo_profile.dart';
import 'screens/ngo/ngo_dashboard.dart';
import 'screens/restaurant/edit_donation_screen.dart';
import 'screens/restaurant/restaurant_settings_screen.dart';
import 'screens/donor/add_donation.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

// Global navigator key for notification navigation
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase (with error handling)
  bool firebaseAvailable = false;
  try {
    firebaseAvailable = await FirebaseConfig.initialize();
    if (firebaseAvailable) {
      print('Firebase initialized successfully');
    } else {
      print('Firebase not available, running with mock data only');
    }
  } catch (e) {
    print('Firebase initialization failed: $e');
    print('Running with mock data only');
  }

  // Initialize notifications
  try {
    await NotificationService().initialize();
    print('Notification service initialized successfully');
  } catch (e) {
    print('Notification service initialization failed: $e');
  }

  runApp(MyApp(firebaseAvailable: firebaseAvailable));
}

class MyApp extends StatelessWidget {
  final bool firebaseAvailable;

  const MyApp({super.key, this.firebaseAvailable = false});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Legacy providers (for backward compatibility)
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (context) {
          final userProvider = UserProvider();
          userProvider.setUseFirebase(firebaseAvailable);
          return userProvider;
        }),
        ChangeNotifierProvider(create: (context) {
          final donationProvider = DonationProvider();
          donationProvider.setUseFirebase(firebaseAvailable);
          return donationProvider;
        }),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),

        // Firebase providers (only if Firebase is available)
        if (firebaseAvailable) ...[
          ChangeNotifierProvider(create: (_) => FirebaseUserProvider()),
          ChangeNotifierProvider(create: (_) => FirebaseDonationProvider()),
          ChangeNotifierProvider(create: (_) => FirebaseNotificationProvider()),
          ChangeNotifierProvider(create: (_) => FirebaseMessageProvider()),
        ],
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => FirebaseMessageProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return OverlaySupport(
            child: MaterialApp(
title: 'Food Rescue - Connect Restaruants with NGOs for Surplus',
            navigatorKey: navigatorKey,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            initialRoute: '/',
            routes: {
          '/': (context) => const SplashScreen(),
          '/role_selection': (context) => const RoleSelectionScreen(),
          '/auth_success': (context) {
            final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
            return AuthSuccessDashboard(userRole: args['role'] as UserRole);
          },
          '/login': (context) => LoginScreen(firebaseAvailable: firebaseAvailable),
          '/register': (context) => const RegisterScreen(),
          '/home': (context) => const HomeScreen(),
          '/restaurant_home': (context) => const RestaurantHomeScreen(),
          '/add-donation': (context) => const AddDonationScreen(),
          '/edit-donation': (context) => EditDonationScreen(donation: ModalRoute.of(context)!.settings.arguments as Donation),
          '/my-donations': (context) => const RestaurantHomeScreen(), // Assuming restaurant_home shows my donations
          '/ngo_home': (context) => const NgoHomeScreen(),
          '/individual_home': (context) => const IndividualHomeScreen(),
          '/browse-donations': (context) => const BrowseDonationsScreen(),
          '/my-requests': (context) => const MyRequestsScreen(),
          '/emergency-alert': (context) => const EmergencyAlertScreen(),
          '/impact-dashboard': (context) => const ImpactDashboard(),
          '/live-map': (context) => const LiveMapScreen(),
          '/admin_dashboard': (context) => const AdminDashboardScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/settings': (context) => const SettingsScreen(),
          '/restaurant_settings': (context) => const RestaurantSettingsScreen(),
'/ngo_settings': (context) => const NgoSettingsScreen(),
'/ngo_profile': (context) => const NgoProfileScreen(),
          '/ngo_dashboard': (context) => const NgoDashboardScreen(),
          '/admin_settings': (context) => const AdminSettingsScreen(),
          '/about': (context) => const AboutScreen(),
          '/notifications': (context) => const NotificationsScreen(),
          '/messages': (context) => const MessagesScreen(),
          '/view_all_donations': (context) => const ViewAllDonationsScreen(),
          '/manage_users': (context) => const ManageUsersScreen(),
          '/reports': (context) => const ReportsScreen(),
          '/info': (context) {
            final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
            return InfoScreen(
              title: args['title'],
              description: args['description'],
              icon: args['icon'],
              iconColor: args['iconColor'],
              features: List<String>.from(args['features']),
              additionalInfo: args['additionalInfo'],
            );
          },
        },
        debugShowCheckedModeBanner: false,
            ),
          );
        },
      ),
    );
  }
}
