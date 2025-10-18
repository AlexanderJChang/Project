import 'package:flutter/material.dart';
import 'dart:math' as math;

class StreakFire extends StatefulWidget {
  final int streak;
  final double size;

  const StreakFire({
    super.key,
    required this.streak,
    this.size = 40.0,
  });

  @override
  State<StreakFire> createState() => _StreakFireState();
}

class _StreakFireState extends State<StreakFire> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = TweenSequence<double>(
      [
        TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.1), weight: 1),
        TweenSequenceItem(tween: Tween<double>(begin: 1.1, end: 1.0), weight: 1),
      ],
    ).animate(_controller);

    _opacityAnimation = TweenSequence<double>(
      [
        TweenSequenceItem(tween: Tween<double>(begin: 0.8, end: 1.0), weight: 1),
        TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 0.8), weight: 1),
      ],
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getFireColor() {
    final days = widget.streak;
    if (days >= 30) return Colors.blue; // Blue flame for 30+ days
    if (days >= 20) return Colors.white; // White flame for 20-29 days
    if (days >= 10) return Colors.purple; // Purple flame for 10-19 days
    return Colors.orange; // Orange flame for 1-9 days
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.rotate(
          angle: math.sin(_controller.value * math.pi * 2) * 0.05,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _FirePainter(
                  color: _getFireColor(),
                  intensity: 0.5 + (widget.streak % 10) / 20,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FirePainter extends CustomPainter {
  final Color color;
  final double intensity;

  _FirePainter({required this.color, required this.intensity});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withOpacity(0.9),
          color.withOpacity(0.7),
          Colors.yellow.withOpacity(0.5),
          Colors.transparent,
        ],
        stops: const [0.0, 0.3, 0.7, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;

    // Draw flame shape
    final path = Path();
    path.moveTo(center.dx, center.dy - radius);
    path.quadraticBezierTo(
      center.dx + radius * 0.8,
      center.dy - radius * 0.2,
      center.dx + radius * 0.4,
      center.dy + radius * 0.8,
    );
    path.quadraticBezierTo(
      center.dx,
      center.dy + radius * 0.6,
      center.dx - radius * 0.4,
      center.dy + radius * 0.8,
    );
    path.quadraticBezierTo(
      center.dx - radius * 0.8,
      center.dy - radius * 0.2,
      center.dx,
      center.dy - radius,
    );
    path.close();

    canvas.drawPath(path, paint);

    // Draw inner flame
    final innerPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.yellow.withOpacity(0.9),
          Colors.yellow.withOpacity(0.5),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 0.6))
      ..style = PaintingStyle.fill;

    final innerPath = Path();
    innerPath.moveTo(center.dx, center.dy - radius * 0.7);
    innerPath.quadraticBezierTo(
      center.dx + radius * 0.5,
      center.dy - radius * 0.1,
      center.dx + radius * 0.2,
      center.dy + radius * 0.5,
    );
    innerPath.quadraticBezierTo(
      center.dx,
      center.dy + radius * 0.4,
      center.dx - radius * 0.2,
      center.dy + radius * 0.5,
    );
    innerPath.quadraticBezierTo(
      center.dx - radius * 0.5,
      center.dy - radius * 0.1,
      center.dx,
      center.dy - radius * 0.7,
    );
    innerPath.close();

    canvas.drawPath(innerPath, innerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}