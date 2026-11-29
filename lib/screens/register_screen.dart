
import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../models/user_model.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final AuthController _authController = AuthController();

  bool _isLoading = false;
  bool _showPassword = false;

  String _message = '';

  static const Color blue = Color(0xFF2862E9);
  static const Color background = Color(0xFFF7F8FC);
  static const Color dark = Color(0xFF172033);
  static const Color grey = Color(0xFF718096);
  static const Color border = Color(0xFFE2E6ED);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // FULL NAME VALIDATION
  // --------------------------------------------------

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }

    if (value.trim().length < 2) {
      return 'Name must contain at least 2 characters';
    }

    return null;
  }

  // --------------------------------------------------
  // UNIVERSITY EMAIL VALIDATION
  // --------------------------------------------------

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your university email';
    }

    if (!RegExp(r'^[^@\s]+@students\.riphah\.edu\.pk$')
        .hasMatch(value.trim().toLowerCase())) {
      return 'Use your @students.riphah.edu.pk email';
    }

    return null;
  }

  // --------------------------------------------------
  // PASSWORD VALIDATION
  // --------------------------------------------------

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }

    if (value.length < 6) {
      return 'Password must contain at least 6 characters';
    }

    return null;
  }

  // --------------------------------------------------
  // REGISTER - MYSQL DATABASE
  // --------------------------------------------------

  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      final UserModel? created = await _authController.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim().toLowerCase(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (created == null) {
        setState(() {
          _message =
          'Account could not be created. This email may already exist.';
        });

        return;
      }

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(
            successMessage:
            'Account created successfully. You can log in now.',
          ),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _message =
        'Registration failed. Please check your database connection.';
      });

      debugPrint('Registration Error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // BACK TO LOGIN
  // --------------------------------------------------

  void _backToLogin() {
    if (_isLoading) return;

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    }
  }

  // --------------------------------------------------
  // TEXT FIELD DECORATION
  // --------------------------------------------------

  InputDecoration _decoration(
      String hint, {
        IconData? icon,
        Widget? suffixIcon,
      }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 12,
        color: grey,
      ),

      prefixIcon: icon == null
          ? null
          : Icon(
        icon,
        color: grey,
        size: 19,
      ),

      suffixIcon: suffixIcon,

      filled: true,
      fillColor: Colors.white,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 13,
      ),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: border),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: border),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(
          color: blue,
          width: 1.3,
        ),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Colors.red),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.3,
        ),
      ),

      errorStyle: const TextStyle(fontSize: 10),
    );
  }

  // --------------------------------------------------
  // FIELD LABELS
  // --------------------------------------------------

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: dark,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // FINDIT LOGO
  // --------------------------------------------------

  Widget _buildLogo() {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: blue,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.search_rounded,
            color: Colors.white,
            size: 29,
          ),
        ),

        const SizedBox(width: 10),

        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FindIt',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
            Text(
              'CAMPUS LOST & FOUND',
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w600,
                color: grey,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // --------------------------------------------------
  // BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 17,
            vertical: 20,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                IconButton(
                  onPressed: _backToLogin,
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: dark,
                    size: 23,
                  ),
                  tooltip: 'Back to Login',
                ),

                const SizedBox(height: 12),

                // FindIt Logo
                _buildLogo(),

                const SizedBox(height: 30),

                const Text(
                  'University community',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: dark,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Sign-up state',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: dark,
                  ),
                ),

                const SizedBox(height: 12),

                // Full Name
                _label('Full name'),

                TextFormField(
                  controller: _nameController,
                  validator: _validateName,
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration(
                    'Your full name',
                    icon: Icons.person_outline,
                  ),
                ),

                const SizedBox(height: 13),

                // University Email
                _label('University email'),

                TextFormField(
                  controller: _emailController,
                  validator: _validateEmail,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  decoration: _decoration(
                    'name@students.riphah.edu.pk',
                    icon: Icons.email_outlined,
                  ),
                ),

                const SizedBox(height: 13),

                // Password
                _label('Password / Confirm'),

                TextFormField(
                  controller: _passwordController,
                  validator: _validatePassword,
                  obscureText: !_showPassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _register(),
                  decoration: _decoration(
                    'Enter and confirm password',
                    icon: Icons.lock_outline,
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _showPassword = !_showPassword;
                        });
                      },
                      icon: Icon(
                        _showPassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: grey,
                        size: 19,
                      ),
                    ),
                  ),
                ),

                // Error message
                if (_message.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    _message,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.red,
                    ),
                  ),
                ],

                const SizedBox(height: 17),

                // Create Account Button
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: blue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.only(left: 2),
                        child: Text(
                          'Create account',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
