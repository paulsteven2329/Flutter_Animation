import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;

class GameSection extends StatefulWidget {
  const GameSection({super.key});

  @override
  State<GameSection> createState() => _GameSectionState();
}

class _GameSectionState extends State<GameSection> {
  int _selectedGameIndex = 0;

  final List<GameData> _games = [
    GameData(
      title: 'Animation Puzzle',
      description: 'Solve puzzles with smooth animations',
      icon: Icons.extension,
      color: Colors.blue,
    ),
    GameData(
      title: 'Particle Burst',
      description: 'Create explosive particle effects',
      icon: Icons.burst_mode,
      color: Colors.orange,
    ),
    GameData(
      title: 'Path Tracer',
      description: 'Draw animated paths and shapes',
      icon: Icons.timeline,
      color: Colors.green,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Interactive Games',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Apply your animation skills in these mini-games',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),

          // Game selector
          Container(
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: List.generate(_games.length, (index) {
                final isSelected = index == _selectedGameIndex;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      setState(() {
                        _selectedGameIndex = index;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? _games[index].color
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Center(
                        child: Text(
                          _games[index].title.split(' ')[0],
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[600],
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 24),

          // Game content
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: _buildGameContent(_selectedGameIndex),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameContent(int index) {
    switch (index) {
      case 0:
        return const AnimationPuzzleGame(key: ValueKey(0));
      case 1:
        return const ParticleBurstGame(key: ValueKey(1));
      case 2:
        return const PathTracerGame(key: ValueKey(2));
      default:
        return const SizedBox();
    }
  }
}

class GameData {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  GameData({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}

// Animation Puzzle Game
class AnimationPuzzleGame extends StatefulWidget {
  const AnimationPuzzleGame({super.key});

  @override
  State<AnimationPuzzleGame> createState() => _AnimationPuzzleGameState();
}

class _AnimationPuzzleGameState extends State<AnimationPuzzleGame>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  final List<int> _pieces = [
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    0,
  ]; // 0 represents empty space
  final List<int> _solution = [1, 2, 3, 4, 5, 6, 7, 8, 0];
  int _moves = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _shufflePuzzle();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _shufflePuzzle() {
    setState(() {
      _pieces.shuffle();
      _moves = 0;
    });
  }

  void _movePiece(int index) {
    final emptyIndex = _pieces.indexOf(0);
    final row = index ~/ 3;
    final col = index % 3;
    final emptyRow = emptyIndex ~/ 3;
    final emptyCol = emptyIndex % 3;

    // Check if the piece can move (adjacent to empty space)
    if ((row == emptyRow && (col - emptyCol).abs() == 1) ||
        (col == emptyCol && (row - emptyRow).abs() == 1)) {
      setState(() {
        _pieces[emptyIndex] = _pieces[index];
        _pieces[index] = 0;
        _moves++;
      });

      _controller.forward().then((_) {
        _controller.reverse();
      });

      HapticFeedback.lightImpact();

      // Check if won
      if (_pieces.toString() == _solution.toString()) {
        setState(() {});
        _showWinDialog();
      }
    }
  }

  void _showWinDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Congratulations!'),
        content: Text('You solved the puzzle in $_moves moves!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _shufflePuzzle();
            },
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Moves: $_moves',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton(
                  onPressed: _shufflePuzzle,
                  child: const Text('Shuffle'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1.0,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 4,
                    mainAxisSpacing: 4,
                  ),
                  itemCount: 9,
                  itemBuilder: (context, index) {
                    final piece = _pieces[index];
                    if (piece == 0) {
                      return Container(); // Empty space
                    }

                    return AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: 1.0 - (_controller.value * 0.1),
                          child: GestureDetector(
                            onTap: () => _movePiece(index),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.blue.withValues(alpha: 0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  '$piece',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Particle Burst Game
class ParticleBurstGame extends StatefulWidget {
  const ParticleBurstGame({super.key});

  @override
  State<ParticleBurstGame> createState() => _ParticleBurstGameState();
}

class _ParticleBurstGameState extends State<ParticleBurstGame>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  final List<Particle> _particles = [];
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _createBurst(Offset position) {
    setState(() {
      _particles.clear();
      final random = math.Random();

      for (int i = 0; i < 20; i++) {
        _particles.add(
          Particle(
            x: position.dx,
            y: position.dy,
            velocityX: (random.nextDouble() - 0.5) * 200,
            velocityY: (random.nextDouble() - 0.5) * 200,
            color: Color.fromRGBO(
              random.nextInt(255),
              random.nextInt(255),
              random.nextInt(255),
              1,
            ),
            size: random.nextDouble() * 8 + 4,
          ),
        );
      }
      _score += 10;
    });

    _controller.reset();
    _controller.forward();
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Score: $_score',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _score = 0;
                      _particles.clear();
                    });
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: GestureDetector(
            onTapDown: (details) {
              final RenderBox renderBox =
                  context.findRenderObject() as RenderBox;
              final localPosition = renderBox.globalToLocal(
                details.globalPosition,
              );
              _createBurst(localPosition);
            },
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Text(
                      'Tap anywhere to create particle bursts!',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return CustomPaint(
                        size: Size.infinite,
                        painter: ParticleBurstPainter(
                          _particles,
                          _controller.value,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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

class ParticleBurstPainter extends CustomPainter {
  final List<Particle> particles;
  final double animationValue;

  ParticleBurstPainter(this.particles, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final paint = Paint()
        ..color = particle.color.withValues(alpha: 1 - animationValue)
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

// Path Tracer Game
class PathTracerGame extends StatefulWidget {
  const PathTracerGame({super.key});

  @override
  State<PathTracerGame> createState() => _PathTracerGameState();
}

class _PathTracerGameState extends State<PathTracerGame>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  List<Offset> _points = [];
  bool _isDrawing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startDrawing(Offset point) {
    setState(() {
      _points = [point];
      _isDrawing = true;
    });
  }

  void _addPoint(Offset point) {
    if (_isDrawing) {
      setState(() {
        _points.add(point);
      });
    }
  }

  void _finishDrawing() {
    setState(() {
      _isDrawing = false;
    });
    if (_points.isNotEmpty) {
      _controller.reset();
      _controller.forward();
    }
  }

  void _clearPath() {
    setState(() {
      _points.clear();
    });
    _controller.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Points: ${_points.length}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton(
                  onPressed: _clearPath,
                  child: const Text('Clear'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: GestureDetector(
            onPanStart: (details) {
              final RenderBox renderBox =
                  context.findRenderObject() as RenderBox;
              final localPosition = renderBox.globalToLocal(
                details.globalPosition,
              );
              _startDrawing(localPosition);
            },
            onPanUpdate: (details) {
              final RenderBox renderBox =
                  context.findRenderObject() as RenderBox;
              final localPosition = renderBox.globalToLocal(
                details.globalPosition,
              );
              _addPoint(localPosition);
            },
            onPanEnd: (details) {
              _finishDrawing();
            },
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Text(
                      'Draw paths with your finger!',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return CustomPaint(
                        size: Size.infinite,
                        painter: PathTracerPainter(_points, _controller.value),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class PathTracerPainter extends CustomPainter {
  final List<Offset> points;
  final double animationValue;

  PathTracerPainter(this.points, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final paint = Paint()
      ..color = Colors.green
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    // Animate the path drawing
    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      final extractedPath = metric.extractPath(
        0,
        metric.length * animationValue,
      );
      canvas.drawPath(extractedPath, paint);
    }

    // Draw points
    final pointPaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.fill;

    final visiblePointCount = (points.length * animationValue).round();
    for (int i = 0; i < visiblePointCount && i < points.length; i++) {
      canvas.drawCircle(points[i], 3, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
