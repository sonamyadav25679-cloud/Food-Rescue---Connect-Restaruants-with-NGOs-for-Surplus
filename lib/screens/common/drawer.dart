import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user.dart';
import '../../providers/user_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../admin/view_all_donations.dart';
import '../individual/individual_home.dart';
import '../restaurant/restaurant_home.dart';

class AppDrawer extends StatelessWidget {
  final UserRole userRole;

  const AppDrawer({super.key, required this.userRole});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.currentUser;

    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryGreen, AppColors.primaryOrange],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primaryGreen.withOpacity(0.1),
                    backgroundImage: user?.profileImageUrl != null
                        ? (user!.profileImageUrl!.startsWith('assets/')
                            ? AssetImage(user.profileImageUrl!)
                            : NetworkImage(user.profileImageUrl!))
                        : null,
                    child: user?.profileImageUrl == null
                        ? Icon(
                            Icons.restaurant,
                            size: 40,
                            color: AppColors.primaryGreen,
                          )
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    user?.name ?? 'User',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    user?.email ?? '',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.onSurface.withOpacity(0.7),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      userRole.name.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Menu Items
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: ListView(
                  children: _buildMenuItems(context),
                ),
              ),
            ),

            // Logout Button
            Container(
              padding: const EdgeInsets.all(20),
              child: CustomButton(
                text: 'Logout',
                onPressed: () => _logout(context),
                isOutlined: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildMenuItems(BuildContext context) {
    final items = <Widget>[];

    // Common items
    items.addAll([
      _buildMenuItem(
        context,
        icon: Icons.home,
        title: 'Home',
        onTap: () => _navigateToHome(context),
      ),
      _buildMenuItem(
        context,
        icon: Icons.person,
        title: 'Profile',
        onTap: () => _navigateToProfile(context),
      ),
      _buildMenuItem(
        context,
        icon: Icons.settings,
        title: 'Settings',
        onTap: () => _navigateToSettings(context),
      ),
      _buildMenuItem(
        context,
        icon: Icons.message,
        title: 'Messages',
        onTap: () => _navigateToMessages(context),
      ),
      _buildMenuItem(
        context,
        icon: Icons.notifications,
        title: 'Notifications',
        onTap: () => _navigateToNotifications(context),
      ),
      _buildMenuItem(
        context,
        icon: Icons.analytics,
        title: 'Impact Dashboard',
        onTap: () => _navigateToImpactDashboard(context),
      ),
      _buildMenuItem(
        context,
        icon: Icons.info,
        title: 'About',
        onTap: () => _navigateToAbout(context),
      ),
    ]);

    // Role-specific items
    switch (userRole) {
      case UserRole.restaurant:
      case UserRole.individual:
        items.addAll([
          const Divider(color: Colors.white30),
          _buildMenuItem(
            context,
            icon: Icons.add_circle,
            title: 'Add Donation',
            onTap: () => _navigateToAddDonation(context),
          ),
          _buildMenuItem(
            context,
            icon: Icons.list,
            title: 'My Donations',
            onTap: () => _navigateToMyDonations(context),
          ),
        ]);
        break;
      case UserRole.ngo:
        items.addAll([
          const Divider(color: Colors.white30),
          _buildMenuItem(
            context,
            icon: Icons.dashboard,
            title: 'NGO Dashboard',
            onTap: () => _navigateToNgoDashboard(context),
          ),
          _buildMenuItem(
            context,
            icon: Icons.person,
            title: 'My Profile',
            onTap: () => _navigateToNgoProfile(context),
          ),
          _buildMenuItem(
            context,
            icon: Icons.search,
            title: 'Browse Donations',
            onTap: () => _navigateToBrowseDonations(context),
          ),
          _buildMenuItem(
            context,
            icon: Icons.store,
            title: 'Restaurant Donations',
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const RestaurantHomeScreen()),
              );
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.admin_panel_settings,
            title: 'Admin Panel',
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const ViewAllDonationsScreen()),
              );
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.people,
            title: 'Individual Users',
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const IndividualHomeScreen()),
              );
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.map,
            title: 'View on Map',
            onTap: () => _navigateToMap(context),
          ),
          _buildMenuItem(
            context,
            icon: Icons.request_page,
            title: 'My Requests',
            onTap: () => _navigateToMyRequests(context),
          ),
        ]);
        break;
      case UserRole.admin:
        items.addAll([
          const Divider(color: Colors.white30),
          _buildMenuItem(
            context,
            icon: Icons.dashboard,
            title: 'Dashboard',
            onTap: () => _navigateToAdminDashboard(context),
          ),
        ]);
        break;
    }

    return items;
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
    );
  }

  void _navigateToHome(BuildContext context) {
    Navigator.of(context).pop(); // Close drawer
    // Navigation will be handled by the current screen
  }

  void _navigateToProfile(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/profile');
  }

  void _navigateToSettings(BuildContext context) {
    Navigator.of(context).pop();
    switch (userRole) {
      case UserRole.restaurant:
      case UserRole.individual:
        Navigator.of(context).pushNamed('/restaurant_settings');
        break;
      case UserRole.ngo:
        Navigator.of(context).pushNamed('/ngo_settings');
        break;
      case UserRole.admin:
        Navigator.of(context).pushNamed('/admin_settings');
        break;
    }
  }

  void _navigateToAbout(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/about');
  }

  void _navigateToAddDonation(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/add-donation');
  }

  void _navigateToMyDonations(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/my-donations');
  }

  void _navigateToBrowseDonations(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/browse-donations');
  }

  void _navigateToMap(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/live-map');
  }

  void _navigateToMyRequests(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/my-requests');
  }

  void _navigateToNgoProfile(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/ngo_profile');
  }

  void _navigateToNgoDashboard(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/ngo_dashboard');
  }

  void _navigateToAdminDashboard(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/admin_dashboard');
  }

  void _navigateToMessages(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/messages');
  }

  void _navigateToNotifications(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/notifications');
  }

  void _navigateToImpactDashboard(BuildContext context) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed('/impact-dashboard');
  }

  void _logout(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    userProvider.logout();
    Navigator.of(context).pushNamedAndRemoveUntil('/role_selection', (route) => false);
  }
}
