import 'package:flutter/material.dart';
import '../../models/user.dart';

class AuthSuccessDashboard extends StatefulWidget {
  final UserRole userRole;
  
  const AuthSuccessDashboard({super.key, required this.userRole});

  @override
  State<AuthSuccessDashboard> createState() => _AuthSuccessDashboardState();
}

class _AuthSuccessDashboardState extends State<AuthSuccessDashboard> {
  @override
  void initState() {
    super.initState();
    // Auto-navigate to dashboard after successful login
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigateToDashboard();
    });
  }

  void _navigateToDashboard() {
    String routeName;
    switch (widget.userRole) {
      case UserRole.restaurant:
        routeName = '/restaurant_home';
        break;
      case UserRole.ngo:
        routeName = '/ngo_home';
        break;
      case UserRole.admin:
        routeName = '/admin_dashboard';
        break;
      case UserRole.individual:
        routeName = '/individual_home';
        break;
    }
    Navigator.of(context).pushReplacementNamed(routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            Text(
              'Redirecting to ${widget.userRole.name.toUpperCase()} Dashboard...',
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
