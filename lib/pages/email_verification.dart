import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:simpleprojectone/utilities/services/auth.dart';


class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  bool _canResendEmail = true;
  Timer? _timer;
  final user = FirebaseAuth.instance.currentUser;
  int _resendCooldown = 0;

  @override
  void initState() {
    super.initState();
    // Start checking for email verification
    _startEmailVerificationCheck();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Periodically check if email has been verified
  void _startEmailVerificationCheck() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      final isVerified = await _authService.checkEmailVerified();
      if (isVerified) {
        timer.cancel();
        if (mounted) {
          // Navigate to home page
          Navigator.pushReplacementNamed(
              context, '/onboarding', arguments: user?.email);
        }
      }
    });
  }

  // Resend verification email
  Future<void> _resendVerificationEmail() async {
    if (!_canResendEmail) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.sendEmailVerification();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Verification email sent!'),
            backgroundColor: Theme
                .of(context)
                .colorScheme
                .primary,
          ),
        );

        // Start cooldown
        _startResendCooldown();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Theme
                .of(context)
                .colorScheme
                .error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Start cooldown timer for resend button
  void _startResendCooldown() {
    setState(() {
      _canResendEmail = false;
      _resendCooldown = 60; // 60 seconds cooldown
    });

    Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCooldown > 0) {
        setState(() {
          _resendCooldown--;
        });
      } else {
        setState(() {
          _canResendEmail = true;
        });
        timer.cancel();
      }
    });
  }

  // Sign out and return to login
  Future<void> _signOut() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = _authService.currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Email'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Email icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme
                    .of(context)
                    .colorScheme
                    .primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.email_outlined,
                size: 64,
                color: Theme
                    .of(context)
                    .colorScheme
                    .onPrimaryContainer,
              ),
            ),

            const SizedBox(height: 32),

            // Title
            Text(
              'Verify Your Email',
              style: Theme
                  .of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            // Instructions
            Text(
              'We\'ve sent a verification link to:',
              style: Theme
                  .of(context)
                  .textTheme
                  .bodyMedium,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            // User email
            Text(
              userEmail,
              style: Theme
                  .of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme
                    .of(context)
                    .colorScheme
                    .primary,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            Text(
              'Please check your email and click the verification link to continue.',
              style: Theme
                  .of(context)
                  .textTheme
                  .bodyMedium,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 32),

            // Resend email button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _canResendEmail && !_isLoading
                    ? _resendVerificationEmail
                    : null,
                child: _isLoading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : Text(
                  _canResendEmail
                      ? 'Resend Verification Email'
                      : 'Resend in ${_resendCooldown}s',
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Back to login button
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: _signOut,
                child: const Text('Back to Login'),
              ),
            ),

            const SizedBox(height: 24),

            // Help text
            Text(
              'Didn\'t receive the email? Check your spam folder or try resending.',
              style: Theme
                  .of(context)
                  .textTheme
                  .bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}