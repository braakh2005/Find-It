
import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'reset_password_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  static const Color blue = Color(0xFF2862E9);
  static const Color background = Color(0xFFF7F8FC);
  static const Color dark = Color(0xFF172033);
  static const Color grey = Color(0xFF718096);
  static const Color border = Color(0xFFE2E6ED);

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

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

  Future<void> _sendResetLink() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final email = _emailController.text.trim().toLowerCase();

      final response = await ApiService.post(
        '/auth/forgot-password',
        {
          'email': email,
        },
      );

      if (!mounted) return;

      if (response['success'] == true) {
        final demoCode = response['demoCode']?.toString();

        if (demoCode == null || demoCode.isEmpty) {
          _showMessage(
            'Verification code was not received.',
            isError: true,
          );
          return;
        }

        _showMessage(
          'Verification code generated successfully.',
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResetPasswordScreen(
              email: email,
              demoCode: demoCode,
            ),
          ),
        );
      } else {
        _showMessage(
          response['message']?.toString() ??
              'Could not generate verification code.',
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Connection error. Please check your internet connection.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  void _backToLogin() {
    Navigator.of(context).pop();
  }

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

  InputDecoration _emailDecoration() {
    return InputDecoration(
      hintText: 'name@students.riphah.edu.pk',
      hintStyle: const TextStyle(fontSize: 12, color: grey),
      prefixIcon: const Icon(
        Icons.email_outlined,
        color: grey,
        size: 19,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 15,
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
        borderSide: const BorderSide(color: blue, width: 1.3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(11),
        borderSide: const BorderSide(color: Colors.red, width: 1.3),
      ),
      errorStyle: const TextStyle(fontSize: 10),
    );
  }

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

                // FindIt logo
                _buildLogo(),

                const SizedBox(height: 35),

                // Page icon
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8EEFF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.lock_reset_rounded,
                    color: blue,
                    size: 32,
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Forgot Password?',
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    color: dark,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'No worries! Enter your university email address '
                      'and we will help you reset your password.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.6,
                    color: grey,
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  'University email',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: dark,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _emailController,
                  validator: _validateEmail,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autocorrect: false,
                  onFieldSubmitted: (_) => _sendResetLink(),
                  decoration: _emailDecoration(),
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 47,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _sendResetLink,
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
                        : const Text(
                      'Send Reset Code',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Center(
                  child: TextButton.icon(
                    onPressed: _backToLogin,
                    icon: const Icon(Icons.arrow_back, size: 16),
                    label: const Text(
                      'Back to Login',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: blue,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Center(
                  child: Text(
                    'Find your lost items. Help others find theirs.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: grey.withValues(alpha: 0.85),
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