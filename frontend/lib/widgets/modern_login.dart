import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '/core/config/api_config.dart';

class ModernLoginScreen extends StatefulWidget {
  const ModernLoginScreen({super.key});

  @override
  State<ModernLoginScreen> createState() => _ModernLoginScreenState();
}

class _ModernLoginScreenState extends State<ModernLoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  
  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoginMode = true;
  
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late AnimationController _transitionController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _transitionAnimation;

  @override
  void initState() {
    super.initState();
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _transitionController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    
    _transitionAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _transitionController,
      curve: Curves.easeInOutQuart,
    ));
    
    // Start animations
    _fadeController.forward();
    _slideController.forward();
    _transitionController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    _transitionController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final url = Uri.parse('${ApiConfig.authBaseUrl}/login');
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
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        
        final appState = MyApp.of(context);
        await appState?.updateToken(token);

        if (mounted) {
          _showSuccessMessage('Welcome back!');
          context.go('/dashboard');
        }
      } else {
        if (mounted) {
          String errorMessage = 'Login failed. ';
          if (response.statusCode == 401) {
            errorMessage = 'Invalid email or password. Please check your credentials.';
          } else if (response.statusCode == 404) {
            errorMessage = 'No account found with this email. Would you like to sign up?';
            _showSignUpSuggestion();
            return;
          }
          _showErrorMessage(errorMessage);
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorMessage('Unable to connect to server. Please check your connection.');
      }
    }
    
    setState(() => _isLoading = false);
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Check password confirmation
    if (passwordController.text != confirmPasswordController.text) {
      _showErrorMessage('Passwords do not match. Please check your password confirmation.');
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      final url = Uri.parse('${ApiConfig.authBaseUrl}/register');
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
          // Auto-switch back to login mode with preserved credentials
          await _toggleToLogin();
        }
      } else {
        if (mounted) {
          String errorMessage = 'Registration failed. ';
          if (response.statusCode == 409) {
            errorMessage = 'An account with this email already exists. Please login instead.';
            _toggleToLogin();
          } else {
            errorMessage += 'Please check your information and try again.';
          }
          _showErrorMessage(errorMessage);
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorMessage('Unable to connect to server. Please check your connection.');
      }
    }
    
    setState(() => _isLoading = false);
  }

  void _showSignUpSuggestion() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Account Not Found'),
        content: Text('No account found with this email. Would you like to create one?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _toggleToSignup();
            },
            child: Text('Sign Up'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleToLogin() async {
    await _transitionController.reverse();
    setState(() {
      _isLoginMode = true;
      // Keep email and password, only clear name fields and confirm password
      firstNameController.clear();
      lastNameController.clear();
      confirmPasswordController.clear();
    });
    await _transitionController.forward();
  }

  Future<void> _toggleToSignup() async {
    await _transitionController.reverse();
    setState(() {
      _isLoginMode = false;
      // Keep email and password filled
    });
    await _transitionController.forward();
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Row(
          children: [
            // Left Side - Purple Gradient with Branding
            Expanded(
              flex: 5,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.deepPurple.shade600,
                      Colors.purple.shade500,
                      Colors.indigo.shade600,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Background Pattern
                    Positioned.fill(
                      child: CustomPaint(
                        painter: GeometricPatternPainter(),
                      ),
                    ),
                    // Content
                    Center(
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: ScaleTransition(
                          scale: _scaleAnimation,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Logo
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.2),
                                      blurRadius: 20,
                                      spreadRadius: 5,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.task_alt_rounded,
                                  size: 60,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 40),
                              
                              // Title
                              Text(
                                'Welcome to',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 24,
                                  fontWeight: FontWeight.w300,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Tasky',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 56,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 3,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black.withOpacity(0.3),
                                      offset: Offset(0, 2),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 24),
                              
                              // Subtitle
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  'Project & Task Management Made Simple',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 0.5,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              
                              SizedBox(height: 40),
                              
                              // Features
                              Column(
                                children: [
                                  _buildFeatureItem(Icons.dashboard, 'Beautiful Dashboard'),
                                  _buildFeatureItem(Icons.group_work, 'Team Collaboration'),
                                  _buildFeatureItem(Icons.analytics, 'Progress Tracking'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Right Side - White Form Area
            Expanded(
              flex: 4,
              child: Container(
                color: Colors.white,
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(48),
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 400),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header with smooth transition
                                FadeTransition(
                                  opacity: _transitionAnimation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: Offset(0, -0.1),
                                      end: Offset.zero,
                                    ).animate(_transitionController),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _isLoginMode ? 'Welcome Back' : 'Create Account',
                                          style: TextStyle(
                                            fontSize: 32,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.grey.shade800,
                                          ),
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          _isLoginMode 
                                            ? 'Sign in to continue to your dashboard'
                                            : 'Join us and start managing your projects',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.grey.shade600,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                
                                SizedBox(height: 40),
                                
                                // Form Fields with Smooth Transitions
                                FadeTransition(
                                  opacity: _transitionAnimation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: Offset(0, 0.1),
                                      end: Offset.zero,
                                    ).animate(_transitionController),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Name fields for signup (with smooth animation)
                                        AnimatedContainer(
                                          duration: Duration(milliseconds: 500),
                                          curve: Curves.easeInOutQuart,
                                          height: !_isLoginMode ? null : 0,
                                          child: !_isLoginMode ? Column(
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: _buildTextField(
                                                      controller: firstNameController,
                                                      label: 'First Name',
                                                      placeholder: 'Enter your first name',
                                                      icon: Icons.person_outline,
                                                      validator: (value) {
                                                        if (!_isLoginMode && (value == null || value.trim().isEmpty)) {
                                                          return 'First name is required';
                                                        }
                                                        return null;
                                                      },
                                                    ),
                                                  ),
                                                  SizedBox(width: 16),
                                                  Expanded(
                                                    child: _buildTextField(
                                                      controller: lastNameController,
                                                      label: 'Last Name',
                                                      placeholder: 'Enter your last name',
                                                      icon: Icons.person_outline,
                                                      validator: (value) {
                                                        if (!_isLoginMode && (value == null || value.trim().isEmpty)) {
                                                          return 'Last name is required';
                                                        }
                                                        return null;
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 20),
                                            ],
                                          ) : SizedBox.shrink(),
                                        ),
                                        
                                        // Email
                                        _buildTextField(
                                          controller: emailController,
                                          label: 'Email Address',
                                          placeholder: 'Enter your email address',
                                          icon: Icons.email_outlined,
                                          keyboardType: TextInputType.emailAddress,
                                          validator: (value) {
                                            if (value == null || value.trim().isEmpty) {
                                              return 'Email is required';
                                            }
                                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                              return 'Please enter a valid email';
                                            }
                                            return null;
                                          },
                                        ),
                                        
                                        SizedBox(height: 20),
                                        
                                        // Password
                                        _buildTextField(
                                          controller: passwordController,
                                          label: 'Password',
                                          placeholder: _isLoginMode ? 'Enter your password' : 'Create a strong password',
                                          icon: Icons.lock_outline,
                                          obscureText: !_isPasswordVisible,
                                          suffixIcon: IconButton(
                                            icon: Icon(
                                              _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                                              color: Colors.grey.shade600,
                                            ),
                                            onPressed: () {
                                              setState(() {
                                                _isPasswordVisible = !_isPasswordVisible;
                                              });
                                            },
                                          ),
                                          validator: (value) {
                                            if (value == null || value.isEmpty) {
                                              return 'Password is required';
                                            }
                                            if (!_isLoginMode && value.length < 6) {
                                              return 'Password must be at least 6 characters';
                                            }
                                            return null;
                                          },
                                        ),
                                        
                                        // Confirm Password field for signup
                                        AnimatedContainer(
                                          duration: Duration(milliseconds: 500),
                                          curve: Curves.easeInOutQuart,
                                          height: !_isLoginMode ? null : 0,
                                          child: !_isLoginMode ? Column(
                                            children: [
                                              SizedBox(height: 20),
                                              _buildTextField(
                                                controller: confirmPasswordController,
                                                label: 'Confirm Password',
                                                placeholder: 'Confirm your password',
                                                icon: Icons.lock_outline,
                                                obscureText: !_isConfirmPasswordVisible,
                                                suffixIcon: IconButton(
                                                  icon: Icon(
                                                    _isConfirmPasswordVisible ? Icons.visibility_off : Icons.visibility,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                  onPressed: () {
                                                    setState(() {
                                                      _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                                                    });
                                                  },
                                                ),
                                                validator: (value) {
                                                  if (!_isLoginMode) {
                                                    if (value == null || value.isEmpty) {
                                                      return 'Please confirm your password';
                                                    }
                                                    if (value != passwordController.text) {
                                                      return 'Passwords do not match';
                                                    }
                                                  }
                                                  return null;
                                                },
                                              ),
                                            ],
                                          ) : SizedBox.shrink(),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                
                                SizedBox(height: 32),
                                
                                // Submit Button
                                Container(
                                  width: double.infinity,
                                  height: 56,
                                  child: ElevatedButton(
                                    onPressed: _isLoading ? null : (_isLoginMode ? _handleLogin : _handleSignup),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.deepPurple.shade600,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: _isLoading
                                      ? SizedBox(
                                          height: 24,
                                          width: 24,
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
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                  ),
                                ),
                                
                                SizedBox(height: 24),
                                
                                // Toggle Mode Button
                                Center(
                                  child: TextButton(
                                    onPressed: _isLoginMode ? _toggleToSignup : _toggleToLogin,
                                    child: RichText(
                                      text: TextSpan(
                                        style: TextStyle(fontSize: 14),
                                        children: [
                                          TextSpan(
                                            text: _isLoginMode 
                                              ? "Don't have an account? "
                                              : "Already have an account? ",
                                            style: TextStyle(color: Colors.grey.shade600),
                                          ),
                                          TextSpan(
                                            text: _isLoginMode ? 'Sign Up' : 'Sign In',
                                            style: TextStyle(
                                              color: Colors.deepPurple.shade600,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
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
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.8), size: 20),
          SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String placeholder,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 14,
              fontWeight: FontWeight.normal,
            ),
            prefixIcon: Icon(icon, color: Colors.grey.shade600),
            suffixIcon: suffixIcon,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.deepPurple.shade600, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade400),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ],
    );
  }
}

class GeometricPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Draw geometric pattern
    for (double x = 0; x < size.width; x += 60) {
      for (double y = 0; y < size.height; y += 60) {
        canvas.drawCircle(Offset(x, y), 20, paint);
        canvas.drawLine(
          Offset(x - 10, y - 10),
          Offset(x + 10, y + 10),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
} 