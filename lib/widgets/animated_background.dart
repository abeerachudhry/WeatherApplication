
import 'package:flutter/material.dart';
import 'dart:math';

class AnimatedWeatherBackground extends StatefulWidget {
  final String condition;

  const AnimatedWeatherBackground({super.key, required this.condition});

  @override
  State<AnimatedWeatherBackground> createState() => _AnimatedWeatherBackgroundState();
}

class _AnimatedWeatherBackgroundState extends State<AnimatedWeatherBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;


  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 10))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildRain() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return CustomPaint(
          size: Size.infinite,
          painter: RainPainter(_controller.value),
        );
      },
    );
  }

  Widget _buildSnow() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return CustomPaint(
          size: Size.infinite,
          painter: SnowPainter(_controller.value),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cond = widget.condition.toLowerCase();
    final size = MediaQuery.of(context).size;

    return Stack(
      children: [
        // Base gradient
        Container(
          decoration: BoxDecoration(
            gradient: cond.contains("rain")
                ? const LinearGradient(colors: [Colors.blueGrey, Colors.black87])
                : cond.contains("cloud")
                ? const LinearGradient(colors: [Colors.grey, Colors.blueGrey])
                : cond.contains("snow")
                ? const LinearGradient(colors: [Colors.white, Colors.blueGrey])
                : cond.contains("smoke") || cond.contains("haze") || cond.contains("mist")
                ? const LinearGradient(colors: [Colors.grey, Colors.black54])
                : const LinearGradient(colors: [Color(0xFFFFC371), Color(0xFF2196F3)]),
          ),
        ),

        // Weather effects
        if (cond.contains("rain")) _buildRain(),
        if (cond.contains("snow")) _buildSnow(),

        // Floating aesthetic bubbles
        AnimatedBuilder(
          animation: _controller,
          builder: (_, __) {
            // generate bubble positions deterministically but varied
            return Stack(
              children: List.generate(10, (i) {
                final progress = (_controller.value + i * 0.07) % 1.0;
                // horizontal oscillation
                final left = (size.width * (i / 10.0) + 80 * sin(progress * 2 * pi * (1 + i / 10))).clamp(0.0, size.width - 40.0);
                // vertical movement from bottom to top
                final top = (size.height + 100) - (progress * (size.height + 200));
                final bubbleSize = 24.0 + (i % 4) * 8.0;

                return Positioned(
                  left: left,
                  top: top,
                  child: Container(
                    width: bubbleSize,
                    height: bubbleSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color.fromRGBO(255, 255, 255, 0.06),
                      // soft glow using boxShadow (replaces invalid blurRadius)
                      boxShadow: [
                        BoxShadow(
                          color: Color.fromRGBO(255, 255, 255, 0.08),
                          blurRadius: 20.0,
                          spreadRadius: 1.0,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ],
    );
  }
}

// ---- RAIN EFFECT ----
class RainPainter extends CustomPainter {
  final double animation;

  RainPainter(this.animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white54
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final count = 200;
    for (int i = 0; i < count; i++) {
      final x = (i * 37.0) % size.width;
      final y = ((i * 47.0) + animation * 1200) % (size.height + 200) - 100;
      canvas.drawLine(Offset(x, y), Offset(x + 6, y + 18), paint);
    }
  }

  @override
  bool shouldRepaint(covariant RainPainter oldDelegate) => oldDelegate.animation != animation;
}

// ---- SNOW EFFECT ----
class SnowPainter extends CustomPainter {
  final double animation;

  SnowPainter(this.animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.85);

    final count = 120;
    for (int i = 0; i < count; i++) {
      final dx = (i * 31.0 + sin(animation * (i + 1)) * 30) % size.width;
      final dy = ((i * 45.0) + animation * 800) % (size.height + 200) - 100;
      canvas.drawCircle(Offset(dx, dy), 3.0, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SnowPainter oldDelegate) => oldDelegate.animation != animation;
}
