import 'package:flutter/material.dart';
import 'dart:math' as math;

class NeuralNetworkVisual extends StatefulWidget {
  final int streak;
  final int neuralConnections;
  final double size;
  final bool isAnimating;

  const NeuralNetworkVisual({
    super.key,
    required this.streak,
    required this.neuralConnections,
    this.size = 120.0,
    this.isAnimating = true,
  });

  @override
  State<NeuralNetworkVisual> createState() => _NeuralNetworkVisualState();
}

class _NeuralNetworkVisualState extends State<NeuralNetworkVisual>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _pulseAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.1), weight: 1),
      TweenSequenceItem(tween: Tween<double>(begin: 1.1, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _glowAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.3, end: 0.8), weight: 1),
      TweenSequenceItem(tween: Tween<double>(begin: 0.8, end: 0.3), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    if (widget.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(NeuralNetworkVisual oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAnimating && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.isAnimating && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getCoreColor() {
    final streak = widget.streak;
    if (streak >= 30) return Colors.cyan; // Quantum core
    if (streak >= 20) return Colors.purple; // Advanced core
    if (streak >= 10) return Colors.blue; // Intermediate core
    if (streak >= 5) return Colors.green; // Growing core
    return Colors.orange; // Beginner core
  }

  Color _getConnectionColor() {
    final streak = widget.streak;
    if (streak >= 30) return Colors.cyanAccent;
    if (streak >= 20) return Colors.purpleAccent;
    if (streak >= 10) return Colors.blueAccent;
    if (streak >= 5) return Colors.greenAccent;
    return Colors.orangeAccent;
  }

  int _getNodeCount() {
    final baseNodes = 3;
    final additionalNodes = (widget.streak / 7).floor();
    return math.min(baseNodes + additionalNodes, 8); // Max 8 nodes
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _NeuralNetworkPainter(
            streak: widget.streak,
            neuralConnections: widget.neuralConnections,
            coreColor: _getCoreColor(),
            connectionColor: _getConnectionColor(),
            nodeCount: _getNodeCount(),
            pulseValue: _pulseAnimation.value,
            glowValue: _glowAnimation.value,
            isAnimating: widget.isAnimating,
          ),
        );
      },
    );
  }
}

class _NeuralNetworkPainter extends CustomPainter {
  final int streak;
  final int neuralConnections;
  final Color coreColor;
  final Color connectionColor;
  final int nodeCount;
  final double pulseValue;
  final double glowValue;
  final bool isAnimating;

  _NeuralNetworkPainter({
    required this.streak,
    required this.neuralConnections,
    required this.coreColor,
    required this.connectionColor,
    required this.nodeCount,
    required this.pulseValue,
    required this.glowValue,
    required this.isAnimating,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final coreRadius = size.width * 0.15 * pulseValue;

    // Draw neural connections
    _drawConnections(canvas, size, center);

    // Draw peripheral nodes
    _drawNodes(canvas, size, center);

    // Draw core
    _drawCore(canvas, center, coreRadius);
  }

  void _drawConnections(Canvas canvas, Size size, Offset center) {
    final connectionPaint = Paint()
      ..color = connectionColor.withOpacity(0.6 * glowValue)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < nodeCount; i++) {
      final angle = 2 * math.pi * i / nodeCount;
      final nodeDistance = size.width * 0.35;
      final nodePos = Offset(
        center.dx + nodeDistance * math.cos(angle),
        center.dy + nodeDistance * math.sin(angle),
      );

      // Draw connection line
      canvas.drawLine(center, nodePos, connectionPaint);

      // Draw pulsing dots along the connection
      if (isAnimating) {
        final dotPaint = Paint()
          ..color = connectionColor.withOpacity(0.8)
          ..style = PaintingStyle.fill;

        final progress = (DateTime.now().millisecondsSinceEpoch / 1000) % 1;
        final dotPos = Offset.lerp(center, nodePos, progress)!;

        canvas.drawCircle(dotPos, 2, dotPaint);
      }
    }
  }

  void _drawNodes(Canvas canvas, Size size, Offset center) {
    final nodePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          connectionColor.withOpacity(0.9),
          connectionColor.withOpacity(0.3),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.4))
      ..style = PaintingStyle.fill;

    for (int i = 0; i < nodeCount; i++) {
      final angle = 2 * math.pi * i / nodeCount;
      final nodeDistance = size.width * 0.35;
      final nodePos = Offset(
        center.dx + nodeDistance * math.cos(angle),
        center.dy + nodeDistance * math.sin(angle),
      );

      final nodeRadius = size.width * 0.06 * (1 + 0.2 * math.sin(angle + glowValue));
      canvas.drawCircle(nodePos, nodeRadius, nodePaint);
    }
  }

  void _drawCore(Canvas canvas, Offset center, double radius) {
    // Core glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          coreColor.withOpacity(0.8 * glowValue),
          coreColor.withOpacity(0.3 * glowValue),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 2))
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius * 2, glowPaint);

    // Main core
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          coreColor,
          coreColor.withOpacity(0.7),
          coreColor.withOpacity(0.3),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, corePaint);

    // Inner core pulse
    final innerPaint = Paint()
      ..color = Colors.white.withOpacity(0.8 * glowValue)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius * 0.4, innerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}