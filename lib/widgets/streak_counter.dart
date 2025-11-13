import 'package:flutter/material.dart';

/// Reusable widget for displaying streak counter with animation
class StreakCounter extends StatefulWidget {
  final int streak;
  final String label;
  final Color? color;
  final double size;

  const StreakCounter({
    super.key,
    required this.streak,
    required this.label,
    this.color,
    this.size = 80,
  });

  @override
  State<StreakCounter> createState() => _StreakCounterState();
}

class _StreakCounterState extends State<StreakCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(StreakCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.streak != widget.streak) {
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayColor = widget.color ?? Theme.of(context).primaryColor;
    final baseSize = widget.size;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        width: baseSize,
        height: baseSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              displayColor,
              displayColor.withOpacity(0.7),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: displayColor.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '🔥',
              style: TextStyle(
                fontSize: baseSize * 0.25,
                height: 1.0,
              ),
            ),
            Text(
              widget.streak.toString(),
              style: TextStyle(
                fontSize: baseSize * 0.3,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.0,
              ),
            ),
            Text(
              widget.label,
              style: TextStyle(
                fontSize: baseSize * 0.12,
                fontWeight: FontWeight.w600,
                color: Colors.white.withOpacity(0.9),
                height: 1.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}