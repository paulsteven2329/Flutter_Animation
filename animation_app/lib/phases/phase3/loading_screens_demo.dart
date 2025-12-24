import 'package:flutter/material.dart';
import 'loading_animations.dart';

class LoadingScreensDemo extends StatefulWidget {
  const LoadingScreensDemo({super.key});

  @override
  State<LoadingScreensDemo> createState() => _LoadingScreensDemoState();
}

class _LoadingScreensDemoState extends State<LoadingScreensDemo> {
  int _selectedIndex = 0;

  final List<Map<String, dynamic>> _loaders = [
    {
      'title': 'Spinning Loader',
      'description': 'Rotation + Scale animations combined',
      'widget': const SpinningLoader(),
      'concepts': [
        'Transform.rotate for rotation',
        'Transform.scale for size changes',
        'Multiple AnimationControllers',
        'Gradient backgrounds with shadows',
      ],
    },
    {
      'title': 'Wave Loader',
      'description': 'Staggered animations with delay',
      'widget': const WaveLoader(),
      'concepts': [
        'Multiple controllers with timing',
        'Staggered animation sequences',
        'Color interpolation',
        'Dynamic height animations',
      ],
    },
    {
      'title': 'Morphing Loader',
      'description': 'Shape and color morphing',
      'widget': const MorphingLoader(),
      'concepts': [
        'BorderRadius animation',
        'ColorTween for smooth transitions',
        'Shadow animation effects',
        'Curve-based easing',
      ],
    },
    {
      'title': 'Particle Loader',
      'description': 'Complex particle system animation',
      'widget': const ParticleLoader(),
      'concepts': [
        'Trigonometric calculations',
        'Positioned widget animations',
        'Opacity fade effects',
        'Custom particle classes',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phase 3: Loading Screens'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  Theme.of(context).colorScheme.secondary.withOpacity(0.05),
                ],
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'Explicit Animations',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Master AnimationController and create custom loading indicators',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          // Loader Selection Tabs
          Container(
            height: 50,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(25),
            ),
            child: Row(
              children: List.generate(_loaders.length, (index) {
                final isSelected = index == _selectedIndex;
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: isSelected 
                          ? Theme.of(context).colorScheme.primary 
                          : Colors.transparent,
                        borderRadius: BorderRadius.circular(21),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey[600],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          // Main Content
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: _buildLoaderDemo(_selectedIndex),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoaderDemo(int index) {
    final loader = _loaders[index];
    
    return SingleChildScrollView(
      key: ValueKey(index),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Loader Display
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Center(
                child: loader['widget'],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Loader Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loader['title'],
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      loader['description'],
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Key Concepts',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...loader['concepts'].map<Widget>((concept) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 16,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                concept,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Code Hint Card
            Card(
              color: Colors.grey[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.code,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Implementation Tip',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _getImplementationTip(index),
                      style: const TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getImplementationTip(int index) {
    switch (index) {
      case 0:
        return 'Use TickerProviderStateMixin when you have multiple AnimationControllers in the same widget.';
      case 1:
        return 'Staggered animations work best with small delays between each element. Use Future.delayed() for precise timing.';
      case 2:
        return 'BorderRadius can be animated smoothly. Combine with ColorTween for stunning morphing effects.';
      case 3:
        return 'Use trigonometric functions (sin, cos) to create circular motion patterns. Stack with Positioned for complex layouts.';
      default:
        return '';
    }
  }
}