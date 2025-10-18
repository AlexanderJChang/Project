import 'package:flutter/material.dart';

class StreakCounter extends StatefulWidget {
  final int from;
  final int to;
  final Duration duration;
  final TextStyle style;

  const StreakCounter({
    super.key,
    required this.from,
    required this.to,
    this.duration = const Duration(milliseconds: 1000),
    this.style = const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
  });

  @override
  State<StreakCounter> createState() => _StreakCounterState();
}

class _StreakCounterState extends State<StreakCounter> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<int> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _animation = IntTween(begin: widget.from, end: widget.to).animate(_controller)
      ..addListener(() {
        setState(() {});
      });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _animation.value.toString(),
      style: widget.style,
    );
  }
}