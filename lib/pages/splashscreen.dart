import 'dart:math';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:simpleprojectone/pages/login.dart';
import 'package:simpleprojectone/utilities/services/navigation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Color?> _colorAnimation;
  int _currentDot = 0;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    _colorAnimation = ColorTween(
      begin: Colors.blueAccent.withOpacity(0.5),
      end: Colors.purpleAccent.withOpacity(0.8),
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _controller.forward();

    // Animate dots
    _animateDots();

    // Check auth status
    _checkAuthStatus();
  }

  void _animateDots() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _currentDot = (_currentDot + 1) % 4;
        });
        _animateDots();
      }
    });
  }

  Future<void> _checkAuthStatus() async {
    await Future.delayed(const Duration(seconds: 2));

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;
      NavigationService.navigateTo(context, const LoginPage());
      return;
    }

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!mounted) return;

    if (doc.exists && doc.data()?['onboarded'] == true) {
      NavigationService.navigateToRoute(context, '/home');
    } else {
      // Pass the user's email to OnboardingPage
      NavigationService.navigateToRoute(
        context,
        '/verification',
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: Stack(
        children: [
          // Background elements - similar to loading screen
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
          // Additional floating elements
          Positioned(
            top: 100,
            left: 50,
            child: Transform.rotate(
              angle: -0.5,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.deepPurple.withOpacity(0.2),
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            right: 50,
            child: Transform.rotate(
              angle: 0.5,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blueAccent.withOpacity(0.2),
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
          Center(
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: FadeTransition(
                opacity: _opacityAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildAnimatedAIStar(),
                    const SizedBox(height: 30),
                    Text(
                      'AI Learning Hub',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildLoadingDots(),
                    const SizedBox(height: 20),
                    Text(
                      'Loading Intelligence${'.' * _currentDot}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedAIStar() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                _colorAnimation.value!,
                Colors.purpleAccent.withOpacity(0.6),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: _colorAnimation.value!.withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Pulsing circles
              _buildPulsingCircle(0.0, 80.0),
              _buildPulsingCircle(0.3, 60.0),
              _buildPulsingCircle(0.6, 40.0),

              // Enhanced AI star icon with gradient and glow
              ShaderMask(
                shaderCallback: (bounds) => RadialGradient(
                  center: Alignment.center,
                  colors: [
                    Colors.white,
                    Colors.blueAccent,
                    Colors.purpleAccent,
                  ],
                  stops: [0.0, 0.5, 1.0],
                ).createShader(bounds),
                child: Icon(
                  Icons.auto_awesome,
                  size: 60,
                  color: Colors.white,
                ),
              ),

              // Rotating particles around the star
              ..._buildOrbitingParticles(),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildOrbitingParticles() {
    return List.generate(4, (index) {
      return Positioned(
        left: 75 + 40 * cos(_controller.value * 3.14 * 2 + index * 1.57),
        top: 75 + 40 * sin(_controller.value * 3.14 * 2 + index * 1.57),
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: [Colors.blueAccent, Colors.purpleAccent, Colors.white, Colors.cyan][index],
            boxShadow: [
              BoxShadow(
                color: [Colors.blueAccent, Colors.purpleAccent, Colors.white, Colors.cyan][index].withOpacity(0.8),
                blurRadius: 6,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildPulsingCircle(double delay, double size) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 2000),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        final scale = 1.0 + 0.2 * sin((value + delay) * 3.14 * 2);
        return Transform.scale(
          scale: scale,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.1 * (1 - value)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 12,
          height: 12,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: _currentDot == index
                ? LinearGradient(
              colors: [Colors.blueAccent, Colors.purpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
                : null,
            color: _currentDot == index
                ? null
                : Colors.white.withOpacity(0.3),
            boxShadow: _currentDot == index
                ? [
              BoxShadow(
                color: Colors.blueAccent.withOpacity(0.6),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ]
                : null,
          ),
        );
      }),
    );
  }
}