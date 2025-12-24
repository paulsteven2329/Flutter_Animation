import 'package:flutter/material.dart';
import 'dart:math';

class SpinningLoader extends StatefulWidget {
  const SpinningLoader({super.key});

  @override
  State<SpinningLoader> createState() => _SpinningLoaderState();
}

class _SpinningLoaderState extends State<SpinningLoader>
    with TickerProviderStateMixin {
  late AnimationController _spinController;
  late AnimationController _scaleController;
  late Animation<double> _spinAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    _spinController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _spinAnimation = Tween<double>(
      begin: 0,
      end: 2 * pi,
    ).animate(CurvedAnimation(
      parent: _spinController,
      curve: Curves.linear,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));

    _spinController.repeat();
    _scaleController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _spinController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_spinController, _scaleController]),
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: _spinAnimation.value,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF6C5CE7),
                    Color(0xFF00B894),
                    Color(0xFFE17055),
                  ],
                ),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C5CE7).withOpacity(0.3),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.refresh,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class WaveLoader extends StatefulWidget {
  const WaveLoader({super.key});

  @override
  State<WaveLoader> createState() => _WaveLoaderState();
}

class _WaveLoaderState extends State<WaveLoader>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    
    _controllers = List.generate(5, (index) {
      return AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      );
    });

    _animations = _controllers.map((controller) {
      return Tween<double>(
        begin: 0.5,
        end: 1.5,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeInOut,
      ));
    }).toList();

    _startWaveAnimation();
  }

  void _startWaveAnimation() async {
    while (mounted) {
      for (int i = 0; i < _controllers.length; i++) {
        _controllers[i].forward().then((_) {
          _controllers[i].reverse();
        });
        await Future.delayed(const Duration(milliseconds: 100));
      }
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return AnimatedBuilder(
          animation: _animations[index],
          builder: (context, child) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 8,
              height: 30 * _animations[index].value,
              decoration: BoxDecoration(
                color: Color.lerp(
                  const Color(0xFF6C5CE7),
                  const Color(0xFF00B894),
                  index / 4,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          },
        );
      }),
    );
  }
}

class MorphingLoader extends StatefulWidget {
  const MorphingLoader({super.key});

  @override
  State<MorphingLoader> createState() => _MorphingLoaderState();
}

class _MorphingLoaderState extends State<MorphingLoader>
    with TickerProviderStateMixin {
  late AnimationController _morphController;
  late Animation<double> _morphAnimation;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    
    _morphController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _morphAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _morphController,
      curve: Curves.easeInOut,
    ));

    _colorAnimation = ColorTween(
      begin: const Color(0xFF6C5CE7),
      end: const Color(0xFFE17055),
    ).animate(_morphController);

    _morphController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _morphController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _morphController,
      builder: (context, child) {
        return Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: _colorAnimation.value,
            borderRadius: BorderRadius.circular(
              30 - (20 * _morphAnimation.value),
            ),
            boxShadow: [
              BoxShadow(
                color: _colorAnimation.value?.withOpacity(0.3) ?? Colors.transparent,
                blurRadius: 10 + (10 * _morphAnimation.value),
                spreadRadius: 2 + (3 * _morphAnimation.value),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ParticleLoader extends StatefulWidget {
  const ParticleLoader({super.key});

  @override
  State<ParticleLoader> createState() => _ParticleLoaderState();
}

class _ParticleLoaderState extends State<ParticleLoader>
    with TickerProviderStateMixin {
  late AnimationController _particleController;
  late List<Particle> _particles;

  @override
  void initState() {
    super.initState();
    
    _particleController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _particles = List.generate(12, (index) {
      return Particle(
        angle: (index * 30) * (pi / 180),
        color: Color.lerp(
          const Color(0xFF6C5CE7),
          const Color(0xFF00B894),
          index / 11,
        )!,
      );
    });

    _particleController.repeat();
  }

  @override
  void dispose() {
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return SizedBox(
          width: 100,
          height: 100,
          child: Stack(
            children: _particles.map((particle) {
              final progress = _particleController.value;
              final radius = 35 * sin(progress * pi);
              final x = 50 + radius * cos(particle.angle);
              final y = 50 + radius * sin(particle.angle);
              final opacity = sin(progress * pi);

              return Positioned(
                left: x - 3,
                top: y - 3,
                child: Opacity(
                  opacity: opacity,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: particle.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

class Particle {
  final double angle;
  final Color color;

  Particle({
    required this.angle,
    required this.color,
  });
}