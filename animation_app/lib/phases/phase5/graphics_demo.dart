import 'package:flutter/material.dart';
import 'dart:math' as math;

class GraphicsDemo extends StatelessWidget {
  const GraphicsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Phase 5: Animated Graphics'),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Path Drawing'),
              Tab(text: 'Particles'),
              Tab(text: 'Charts'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            PathAnimationDemo(),
            ParticleSystemDemo(),
            AnimatedChartsDemo(),
          ],
        ),
      ),
    );
  }
}

class PathAnimationDemo extends StatefulWidget {
  const PathAnimationDemo({super.key});

  @override
  State<PathAnimationDemo> createState() => _PathAnimationDemoState();
}

class _PathAnimationDemoState extends State<PathAnimationDemo>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Animated Path Drawing',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: PathAnimationPainter(_animation.value),
                );
              },
            ),
          ),
          ElevatedButton(
            onPressed: () {
              _controller.reset();
              _controller.forward();
            },
            child: const Text('Restart Animation'),
          ),
        ],
      ),
    );
  }
}

class PathAnimationPainter extends CustomPainter {
  final double animationValue;

  PathAnimationPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6C5CE7)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Create a heart shape path
    final path = Path();
    final center = Offset(size.width / 2, size.height / 2);
    final scale = math.min(size.width, size.height) / 4;

    path.moveTo(center.dx, center.dy + scale * 0.3);

    for (int i = 0; i <= 100; i++) {
      final t = i / 100.0;
      final x = 16 * math.pow(math.sin(t * 2 * math.pi), 3);
      final y =
          -(13 * math.cos(t * 2 * math.pi) -
              5 * math.cos(2 * t * 2 * math.pi) -
              2 * math.cos(3 * t * 2 * math.pi) -
              math.cos(4 * t * 2 * math.pi));

      path.lineTo(center.dx + x * scale / 16, center.dy + y * scale / 16);
    }

    // Draw the animated path
    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      final extractedPath = metric.extractPath(
        0,
        metric.length * animationValue,
      );
      canvas.drawPath(extractedPath, paint);
    }

    // Draw particles along the path
    if (animationValue > 0) {
      final position = pathMetrics.first.getTangentForOffset(
        pathMetrics.first.length * animationValue,
      );
      if (position != null) {
        final particlePaint = Paint()
          ..color = const Color(0xFFE17055)
          ..style = PaintingStyle.fill;

        canvas.drawCircle(position.position, 6, particlePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class ParticleSystemDemo extends StatefulWidget {
  const ParticleSystemDemo({super.key});

  @override
  State<ParticleSystemDemo> createState() => _ParticleSystemDemoState();
}

class _ParticleSystemDemoState extends State<ParticleSystemDemo>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  final List<Particle> _particles = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    );

    _generateParticles();
    _controller.repeat();
  }

  void _generateParticles() {
    _particles.clear();
    final random = math.Random();
    for (int i = 0; i < 50; i++) {
      _particles.add(
        Particle(
          x: random.nextDouble() * 400,
          y: random.nextDouble() * 400,
          velocityX: (random.nextDouble() - 0.5) * 100,
          velocityY: (random.nextDouble() - 0.5) * 100,
          color: Color.fromRGBO(
            random.nextInt(255),
            random.nextInt(255),
            random.nextInt(255),
            1,
          ),
          size: random.nextDouble() * 8 + 2,
        ),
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
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Particle System Animation',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: ParticleSystemPainter(_particles, _controller.value),
                );
              },
            ),
          ),
          ElevatedButton(
            onPressed: () {
              _generateParticles();
              _controller.reset();
              _controller.forward();
            },
            child: const Text('Generate New Particles'),
          ),
        ],
      ),
    );
  }
}

class Particle {
  double x, y;
  final double velocityX, velocityY;
  final Color color;
  final double size;

  Particle({
    required this.x,
    required this.y,
    required this.velocityX,
    required this.velocityY,
    required this.color,
    required this.size,
  });
}

class ParticleSystemPainter extends CustomPainter {
  final List<Particle> particles;
  final double animationValue;

  ParticleSystemPainter(this.particles, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final paint = Paint()
        // ignore: deprecated_member_use
        ..color = particle.color.withOpacity(1 - animationValue)
        ..style = PaintingStyle.fill;

      final currentX = particle.x + particle.velocityX * animationValue;
      final currentY = particle.y + particle.velocityY * animationValue;

      canvas.drawCircle(
        Offset(currentX, currentY),
        particle.size * (1 - animationValue),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class AnimatedChartsDemo extends StatefulWidget {
  const AnimatedChartsDemo({super.key});

  @override
  State<AnimatedChartsDemo> createState() => _AnimatedChartsDemoState();
}

class _AnimatedChartsDemoState extends State<AnimatedChartsDemo>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  final List<double> _data = [65, 45, 80, 30, 95, 40, 75];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            'Animated Bar Chart',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: BarChartPainter(_data, _controller.value),
                );
              },
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final random = math.Random();
              setState(() {
                for (int i = 0; i < _data.length; i++) {
                  _data[i] = random.nextDouble() * 100;
                }
              });
              _controller.reset();
              _controller.forward();
            },
            child: const Text('Randomize Data'),
          ),
        ],
      ),
    );
  }
}

class BarChartPainter extends CustomPainter {
  final List<double> data;
  final double animationValue;

  BarChartPainter(this.data, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    final barWidth = size.width / (data.length * 2);
    final maxValue = data.reduce(math.max);

    for (int i = 0; i < data.length; i++) {
      final barHeight =
          (data[i] / maxValue) * size.height * 0.8 * animationValue;
      final x = i * barWidth * 2 + barWidth * 0.5;
      final y = size.height - barHeight - 40;

      paint.color = Color.lerp(
        const Color(0xFF6C5CE7),
        const Color(0xFFE17055),
        i / data.length,
      )!;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth, barHeight),
          const Radius.circular(8),
        ),
        paint,
      );

      // Draw value text
      final textPainter = TextPainter(
        text: TextSpan(
          text: data[i].toInt().toString(),
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x + barWidth / 2 - textPainter.width / 2, y - 20),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
