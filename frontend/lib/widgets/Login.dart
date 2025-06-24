import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme/app_colors.dart';
import '../main.dart';
import '/core/config/api_config.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isLoginMode = true; // true = login, false = signup
  
  // Signup additional controllers
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
    
    // Start animations
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    emailController.dispose();
    passwordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final url = Uri.parse(ApiConfig.authBaseUrl + '/login');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': emailController.text.trim(),
          'password': passwordController.text,
        }),
      );

      if (response.statusCode == 200) {
        final token = jsonDecode(response.body)['token'];
        
        // Save token for refresh persistence
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        
        // Update app state
        final appState = MyApp.of(context);
        await appState?.updateToken(token);

        if (mounted) {
          _showSuccessMessage('Welcome back!');
          context.go('/dashboard');
        }
      } else {
        final responseBody = response.body;
        String errorMessage = 'Login failed. ';
        
        // Provide industry-standard error messages based on status code
        if (response.statusCode == 401) {
          errorMessage = 'Invalid email or password. Please check your credentials and try again.';
        } else if (response.statusCode == 404) {
          errorMessage = 'No account found with this email address. Please sign up first or check your email.';
        } else {
          // Try to parse error message from response
          try {
            final errorData = jsonDecode(responseBody);
            if (errorData['message'] != null) {
              errorMessage += errorData['message'];
            } else {
              errorMessage += 'Please check your credentials and try again.';
            }
          } catch (e) {
            errorMessage += 'Please check your credentials and try again.';
          }
        }
        
        if (mounted) {
          _showErrorMessage(errorMessage);
        }
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Unable to connect to server. ';
        
        // Provide specific error messages based on error type
        if (e.toString().contains('SocketException') || e.toString().contains('Connection refused')) {
          errorMessage += 'Please make sure the backend server is running on localhost:8080.';
        } else if (e.toString().contains('TimeoutException')) {
          errorMessage += 'Server is taking too long to respond. Please try again.';
        } else if (e.toString().contains('FormatException')) {
          errorMessage += 'Server returned invalid data. Please contact support.';
        } else {
          errorMessage += 'Please check your connection and try again.';
        }
        
        _showErrorMessage(errorMessage);
      }
    }
    
    setState(() => _isLoading = false);
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final url = Uri.parse(ApiConfig.authBaseUrl + '/register');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'firstName': firstNameController.text.trim(),
          'lastName': lastNameController.text.trim(),
          'email': emailController.text.trim(),
          'password': passwordController.text,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (mounted) {
          _showSuccessMessage('Account created successfully! Please login.');
          _toggleMode();
        }
      } else {
        final responseBody = response.body;
        String errorMessage = 'Registration failed. ';
        
        if (response.statusCode == 409) {
          errorMessage = 'An account with this email already exists. Please login instead.';
        } else {
          // Try to parse error message from response
          try {
            final errorData = jsonDecode(responseBody);
            if (errorData['message'] != null) {
              errorMessage += errorData['message'];
            } else {
              errorMessage += 'Please check your information and try again.';
            }
          } catch (e) {
            errorMessage += 'Please check your information and try again.';
          }
        }
        
        if (mounted) {
          _showErrorMessage(errorMessage);
        }
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Unable to connect to server. ';
        
        // Provide specific error messages based on error type
        if (e.toString().contains('SocketException') || e.toString().contains('Connection refused')) {
          errorMessage += 'Please make sure the backend server is running on localhost:8080.';
        } else if (e.toString().contains('TimeoutException')) {
          errorMessage += 'Server is taking too long to respond. Please try again.';
        } else if (e.toString().contains('FormatException')) {
          errorMessage += 'Server returned invalid data. Please contact support.';
        } else {
          errorMessage += 'Please check your connection and try again.';
        }
        
        _showErrorMessage(errorMessage);
      }
    }
    
    setState(() => _isLoading = false);
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: Colors.green.shade400,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error, color: Colors.white),
            SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade400,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: Duration(seconds: 4),
      ),
    );
  }

  void _toggleMode() {
    setState(() {
      _isLoginMode = !_isLoginMode;
      // Clear form when switching modes
      emailController.clear();
      passwordController.clear();
      firstNameController.clear();
      lastNameController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 400),
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Logo and Title
                            Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.task_alt,
                                size: 48,
                                color: AppColors.primary,
                              ),
                            ),
                            SizedBox(height: 24),
                            Text(
                              _isLoginMode ? 'Welcome Back' : 'Create Account',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 8),
                            Text(
                              _isLoginMode 
                                ? 'Sign in to your account to continue'
                                : 'Join us to start managing your tasks',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 32),
                            
                            // Signup fields
                            if (!_isLoginMode) ...[
                              TextFormField(
                                controller: firstNameController,
                                decoration: InputDecoration(
                                  labelText: 'First Name',
                                  prefixIcon: Icon(Icons.person_outline),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your first name';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 16),
                              TextFormField(
                                controller: lastNameController,
                                decoration: InputDecoration(
                                  labelText: 'Last Name',
                                  prefixIcon: Icon(Icons.person_outline),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your last name';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 16),
                            ],
                            
                            // Email field
                            TextFormField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.email_outlined),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your email';
                                }
                                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                  return 'Please enter a valid email';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 16),
                            
                            // Password field
                            TextFormField(
                              controller: passwordController,
                              obscureText: !_isPasswordVisible,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _isPasswordVisible = !_isPasswordVisible;
                                    });
                                  },
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your password';
                                }
                                if (!_isLoginMode && value.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            SizedBox(height: 24),
                            
                            // Submit button
                            ElevatedButton(
                              onPressed: _isLoading ? null : (_isLoginMode ? _handleLogin : _handleSignup),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: _isLoading
                                ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : Text(
                                    _isLoginMode ? 'Sign In' : 'Create Account',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                            ),
                            SizedBox(height: 16),
                            
                            // Toggle mode button
                            TextButton(
                              onPressed: _toggleMode,
                              child: RichText(
                                text: TextSpan(
                                  style: TextStyle(color: AppColors.textSecondary),
                                  children: [
                                    TextSpan(
                                      text: _isLoginMode 
                                        ? "Don't have an account? "
                                        : "Already have an account? ",
                                    ),
                                    TextSpan(
                                      text: _isLoginMode ? 'Sign Up' : 'Sign In',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Custom painter for background pattern
class PatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    const spacing = 40.0;
    
    // Draw grid pattern
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
