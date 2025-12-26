import 'package:flutter/material.dart';

class BreathingButton extends StatefulWidget {
  const BreathingButton({super.key});

  @override
  State<BreathingButton> createState() => _BreathingButtonState();
}

class _BreathingButtonState extends State<BreathingButton>
    with TickerProviderStateMixin {
  late AnimationController _breathingController;
  late AnimationController _tapController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _tapAnimation;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();

    // Breathing animation controller
    _breathingController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    // Tap feedback controller
    _tapController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    // Scale animation for breathing effect
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );

    // Tap feedback animation
    _tapAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _tapController, curve: Curves.easeInOut));

    // Color animation for breathing effect
    _colorAnimation =
        ColorTween(
          begin: const Color(0xFF6C5CE7),
          end: const Color(0xFF00B894),
        ).animate(
          CurvedAnimation(
            parent: _breathingController,
            curve: Curves.easeInOut,
          ),
        );

    // Start the breathing animation
    _breathingController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _breathingController.dispose();
    _tapController.dispose();
    super.dispose();
  }

  void _onTap() {
    _tapController.forward().then((_) {
      _tapController.reverse();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_breathingController, _tapController]),
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value * _tapAnimation.value,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: _colorAnimation.value,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  // ignore: deprecated_member_use
                  color:
                      // ignore: deprecated_member_use
                      _colorAnimation.value?.withOpacity(0.3) ??
                      Colors.transparent,
                  blurRadius: 20 * _scaleAnimation.value,
                  spreadRadius: 5 * _scaleAnimation.value,
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(60),
                onTap: _onTap,
                child: const Center(
                  child: Icon(Icons.favorite, color: Colors.white, size: 40),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
