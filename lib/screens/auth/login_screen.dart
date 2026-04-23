import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../providers/auth_provider.dart' as app_auth;
import '../../providers/user_provider.dart';
import '../../widgets/social_button.dart';
import '../../utils/auth_exceptions.dart';
import '../../models/user.dart';

class LoginScreen extends StatefulWidget {
  final bool firebaseAvailable;

  const LoginScreen({super.key, this.firebaseAvailable = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  StreamSubscription<firebase_auth.User?>? _authStateSubscription;

  @override
  void initState() {
    super.initState();
    // Only listen to auth state changes if Firebase is available
    if (widget.firebaseAvailable) {
      _authStateSubscription = firebase_auth.FirebaseAuth.instance.authStateChanges().listen((firebase_auth.User? user) {
        if (user != null && mounted) {
          // User is signed in, navigate to home
          _navigateToHome();
        }
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _authStateSubscription?.cancel();
    super.dispose();
  }

  void _navigateToHome() {
    // Get the selected role from arguments
    final UserRole? selectedRole = ModalRoute.of(context)!.settings.arguments as UserRole?;

    // Navigate to appropriate dashboard based on role
    String routeName;
    switch (selectedRole) {
      case UserRole.restaurant:
      case UserRole.individual:
        routeName = '/auth_success';
        break;
      case UserRole.ngo:
        routeName = '/auth_success';
        break;
      case UserRole.admin:
        routeName = '/auth_success';
        break;
      default:
        routeName = '/home'; // fallback
    }
    Navigator.of(context).pushReplacementNamed(routeName, arguments: {'role': selectedRole});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // App Logo/Icon
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.restaurant,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Welcome Text
                  const Text(
                    'Welcome to ResQNet',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Sign in to continue',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 32),

                  // Email Field
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(
                        color: Color(0xFF2D3748),
                        fontSize: 16,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                        labelStyle: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                        prefixIcon: Icon(
                          Icons.email_outlined,
                          color: Color(0xFF667EEA),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Please enter your email';
                        }
                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Password Field
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: const TextStyle(
                        color: Color(0xFF2D3748),
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        labelStyle: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: Color(0xFF667EEA),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            color: Colors.grey,
                          ),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Login Button
                  Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF667EEA).withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Sign In',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Divider
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: Colors.white.withOpacity(0.3),
                          thickness: 1,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'or continue with',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: Colors.white.withOpacity(0.3),
                          thickness: 1,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Google Sign-In Button
                  SocialButton(
                    label: 'Continue with Google',
                    icon: Image.asset(
                      'assets/images/google_logo.png',
                      height: 24,
                      width: 24,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.g_mobiledata,
                        color: Colors.red,
                        size: 24,
                      ),
                    ),
                    onPressed: _signInWithGoogle,
                    isLoading: _isLoading,
                    backgroundColor: Colors.white,
                    textColor: const Color(0xFF4285F4),
                  ),

                  const SizedBox(height: 16),

                  // Facebook Sign-In Button
                  SocialButton(
                    label: 'Continue with Facebook',
                    icon: const Icon(
                      Icons.facebook,
                      color: Colors.white,
                      size: 24,
                    ),
                    onPressed: _signInWithFacebook,
                    isLoading: _isLoading,
                    backgroundColor: const Color(0xFF1877F2),
                    textColor: Colors.white,
                  ),

                  const SizedBox(height: 24),

                  // Divider
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: Colors.white.withOpacity(0.3),
                          thickness: 1,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'or',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: Colors.white.withOpacity(0.3),
                          thickness: 1,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Register Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have an account?",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      TextButton(
                        onPressed: _goToRegister,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        child: const Text(
                          'Register',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Guest Mode Button
                  Container(
                    width: double.infinity,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: TextButton.icon(
                      onPressed: _continueAsGuest,
                      icon: const Icon(
                        Icons.person_outline,
                        color: Colors.white,
                        size: 24,
                      ),
                      label: const Text(
                        'Continue as Guest',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<app_auth.AuthProvider>(context, listen: false);
      final success = await authProvider.signInWithEmail(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (success && mounted) {
        // Get the selected role from arguments
        final UserRole? selectedRole = ModalRoute.of(context)!.settings.arguments as UserRole?;

        // Set up UserProvider with mock user data
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        final mockLoginSuccess = await userProvider.login(
          _emailController.text.trim(),
          _passwordController.text,
          selectedRole ?? UserRole.restaurant,
        );

        if (mockLoginSuccess) {
          // For mock authentication, navigate directly since no auth state listener
          if (!widget.firebaseAvailable) {
            _navigateToHome();
          }
          final user = userProvider.currentUser;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Welcome back ${user?.name ?? 'User'}!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to set up user profile'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else if (mounted && authProvider.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.error!),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AuthExceptions.getErrorMessage(e)),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _signInWithGoogle() async {
    // Show email selection dialog
    final selectedEmail = await _showEmailSelectionDialog('Google');
    if (selectedEmail == null || !mounted) return;

    setState(() => _isLoading = true);

    try {
      // Get the selected role from arguments
      final UserRole? selectedRole = ModalRoute.of(context)!.settings.arguments as UserRole?;

      // Set up UserProvider with mock user data using selected email
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final mockLoginSuccess = await userProvider.login(
        selectedEmail,
        'password',
        selectedRole ?? UserRole.restaurant,
      );

      if (mockLoginSuccess) {
        // Navigate to appropriate dashboard
        _navigateToHome();
        final user = userProvider.currentUser;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Welcome ${user?.name ?? 'User'}! Signed in with Google (${selectedEmail})'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to set up user profile'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AuthExceptions.getErrorMessage(e)),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _signInWithFacebook() async {
    // Show email selection dialog
    final selectedEmail = await _showEmailSelectionDialog('Facebook');
    if (selectedEmail == null || !mounted) return;

    setState(() => _isLoading = true);

    try {
      // Get the selected role from arguments
      final UserRole? selectedRole = ModalRoute.of(context)!.settings.arguments as UserRole?;

      // Set up UserProvider with mock user data using selected email
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final mockLoginSuccess = await userProvider.login(
        selectedEmail,
        'password',
        selectedRole ?? UserRole.restaurant,
      );

      if (mockLoginSuccess) {
        // Navigate to appropriate dashboard
        _navigateToHome();
        final user = userProvider.currentUser;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Welcome ${user?.name ?? 'User'}! Signed in with Facebook (${selectedEmail})'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to set up user profile'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AuthExceptions.getErrorMessage(e)),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<String?> _showEmailSelectionDialog(String provider) async {
    final List<String> sampleEmails = [
      'john.doe@gmail.com',
      'sarah.smith@gmail.com',
      'mike.johnson@gmail.com',
      'emma.wilson@gmail.com',
      'alex.brown@gmail.com',
      'lisa.davis@gmail.com',
      'david.miller@gmail.com',
      'anna.garcia@gmail.com',
    ];

    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                provider == 'Google' ? Icons.g_mobiledata : Icons.facebook,
                color: provider == 'Google' ? Colors.blue : Colors.blue[800],
                size: 24,
              ),
              const SizedBox(width: 8),
              Text('Choose $provider Account'),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: sampleEmails.length,
              itemBuilder: (context, index) {
                final email = sampleEmails[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: provider == 'Google' ? Colors.red : Colors.blue,
                    child: Text(
                      email[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  title: Text(email),
                  subtitle: Text('Sample $provider account'),
                  onTap: () {
                    Navigator.of(context).pop(email);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  void _continueAsGuest() async {
    setState(() => _isLoading = true);

    try {
      // Get the selected role from arguments, default to NGO for guest users
      final UserRole? selectedRole = ModalRoute.of(context)!.settings.arguments as UserRole?;
      final UserRole guestRole = selectedRole ?? UserRole.ngo; // Default to NGO for guests

      // Navigate to appropriate dashboard based on role
      String routeName;
      switch (guestRole) {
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
        default:
          routeName = '/home'; // fallback
      }

      // Set up UserProvider with demo user data for the selected role
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.login('demo@user.com', 'password', guestRole);

      if (mounted) {
        // For guest login, navigate directly since it doesn't use Firebase auth
        Navigator.of(context).pushReplacementNamed(routeName);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Continuing as guest')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Guest mode failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _goToRegister() {
    // Pass the selected role to register screen
    final UserRole? selectedRole = ModalRoute.of(context)!.settings.arguments as UserRole?;
    Navigator.of(context).pushNamed('/register', arguments: selectedRole);
  }
}
