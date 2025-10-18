import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:simpleprojectone/utilities/errors/auth_error.dart';
import 'package:simpleprojectone/utilities/errors/database_error.dart';
import 'package:simpleprojectone/utilities/services/FirestoreService.dart';
import 'package:simpleprojectone/utilities/services/auth.dart';
import 'package:simpleprojectone/utilities/services/navigation.dart';
import 'package:simpleprojectone/pages/signup.dart';
import 'dart:ui';
import 'package:simpleprojectone/utilities/services/resetPassword.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  final bool _imageError = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: Stack(
        children: [
          // Background decorative elements (like profile page)
          Positioned(
            top: -50,
            right: -100,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.purple.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -150,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue.withOpacity(0.1),
              ),
            ),
          ),
          Positioned(
            top: 100,
            left: -50,
            child: Transform.rotate(
              angle: -0.5,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.deepPurple.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              child: Container(
                margin: const EdgeInsets.all(20),
                child: _buildGlassCard(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _buildWelcomeText(),
                const SizedBox(height: 30),
                _buildEmailField(),
                const SizedBox(height: 20),
                _buildPasswordField(),
                const SizedBox(height: 25),
                _buildLoginButton(),
                const SizedBox(height: 20),
                _buildSignupButton(),
                const SizedBox(height: 0),
                _buildResetPasswordButton(),
                const SizedBox(height: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeText() {
    return const Text(
      'Welcome Back',
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.email, color: Colors.white70),
        hintText: "your.email@example.com",
        hintStyle: const TextStyle(color: Colors.white54),
        labelText: "Email",
        labelStyle: const TextStyle(color: Colors.white),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
            vertical: 15, horizontal: 20),
      ),
      validator: (value) {
        if (AuthService.isValidEmailLength(value)) {
          return null;
        } else {
          return "email thing";
        }
      },
      keyboardType: TextInputType.emailAddress,
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      style: const TextStyle(color: Colors.white),
      obscureText: _obscurePassword,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.lock, color: Colors.white70),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility : Icons.visibility_off,
            color: Colors.white70,
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
        hintText: "Enter your password",
        hintStyle: const TextStyle(color: Colors.white54),
        labelText: "Password",
        labelStyle: const TextStyle(color: Colors.white),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
            vertical: 15, horizontal: 20),
      ),
      validator: (value) {
        if (AuthService.isValidPasswordLength(value)) {
          return null;
        } else {
          return "password is too short";
        }
      },
    );
  }

  Widget _buildLoginButton() {
    return _isLoading
        ? const CircularProgressIndicator(
      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
    )
        : SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueAccent.withOpacity(0.8),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: _handleLogin,
        child: const Text(
          "Login",
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }

  Widget _buildSignupButton() {
    return TextButton(
      onPressed: () =>
          NavigationService.navigateTo(context, const SignupPage()),
      child: const Text(
        "Don't have an account? Sign up",
        style: TextStyle(color: Colors.white70),
      ),
    );
  }
  Widget _buildResetPasswordButton() {
    return TextButton(
      onPressed: () =>
          _showChangePasswordDialog(),
      child: Text(
        "Forgot Password?",
        style: TextStyle(color: Colors.redAccent),
      ),
    );
  }
  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final result = await AuthService.loginToUser(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );

        if (!context.mounted) return;
        setState(() => _isLoading = false);

        if (result == AuthErrorCode.SUCCESS) {
          // Get the current user's UID
          final user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            // Initialize user progress in Firestore
            final dbResult = await FirestoreService.initUserProgress(
                user.uid);

            // Optional: Handle Firestore errors (if needed)
            if (dbResult != DatabaseErrorCode.SUCCESS) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Failed to initialize user progress"),
                  backgroundColor: Colors.orange, // Warning color
                ),
              );
            }
          }

          // Navigate to HomePage after successful login & progress init
          NavigationService.navigateToRoute(context, '/home');
        } else {
          // Show login error
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AuthErrorHandler.formatError(result)),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } catch (e) {
        if (!context.mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("An unexpected error occurred: ${e.toString()}"),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _showChangePasswordDialog() {
    final TextEditingController emailController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reset Password'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Enter your email',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                }

                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: const Text('Send Reset Link'),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  resetPassword(emailController.text.trim(), context);
                }
              },
            ),
          ],
        );
      },
    );




    @override
    void dispose() {
      emailController.dispose();
      _passwordController.dispose();
      super.dispose();
    }
  }
}