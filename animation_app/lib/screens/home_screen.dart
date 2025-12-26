import 'package:flutter/material.dart';
import '../phases/phase1/breathing_button_demo.dart';
import '../phases/phase2/dashboard_demo.dart';
import '../phases/phase3/loading_screens_demo.dart';
import '../phases/phase4/navigation_demo.dart';
import '../phases/phase5/graphics_demo.dart';
import '../phases/phase6/interactive_demo.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Animation Masterclass'),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              // ignore: deprecated_member_use
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              // ignore: deprecated_member_use
              Theme.of(context).colorScheme.secondary.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const Text(
                  'Welcome to the Flutter Animation Tutorial Series! 🎨',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  'Master Flutter animations through progressive mini-projects',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
                const SizedBox(height: 30),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildPhaseCard(
                        context,
                        'Phase 1',
                        'Foundation',
                        'Breathing Button Animation',
                        Icons.favorite,
                        const BreathingButtonDemo(),
                        Colors.red,
                      ),
                      _buildPhaseCard(
                        context,
                        'Phase 2',
                        'Implicit Animations',
                        'Dynamic Dashboard',
                        Icons.dashboard,
                        const DashboardDemo(),
                        Colors.blue,
                      ),
                      _buildPhaseCard(
                        context,
                        'Phase 3',
                        'Explicit Animations',
                        'Loading Screens',
                        Icons.hourglass_empty,
                        const LoadingScreensDemo(),
                        Colors.orange,
                      ),
                      _buildPhaseCard(
                        context,
                        'Phase 4',
                        'Complex Animations',
                        'Navigation System',
                        Icons.navigation,
                        const NavigationDemo(),
                        Colors.green,
                      ),
                      _buildPhaseCard(
                        context,
                        'Phase 5',
                        'Custom Paint',
                        'Graphics Gallery',
                        Icons.brush,
                        const GraphicsDemo(),
                        Colors.purple,
                      ),
                      _buildPhaseCard(
                        context,
                        'Phase 6',
                        'Interactive',
                        'Widget Playground',
                        Icons.touch_app,
                        const InteractiveDemo(),
                        Colors.teal,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhaseCard(
    BuildContext context,
    String phase,
    String title,
    String subtitle,
    IconData icon,
    Widget destination,
    Color color,
  ) {
    return Hero(
      tag: phase,
      child: Card(
        elevation: 8,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    destination,
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                      const begin = Offset(1.0, 0.0);
                      const end = Offset.zero;
                      const curve = Curves.ease;

                      var tween = Tween(
                        begin: begin,
                        end: end,
                      ).chain(CurveTween(curve: curve));

                      return SlideTransition(
                        position: animation.drive(tween),
                        child: child,
                      );
                    },
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                // ignore: deprecated_member_use
                colors: [
                  color.withValues(alpha: 0.1),
                  color.withValues(alpha: 0.05),
                ],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Icon(icon, size: 40, color: color)),
                const SizedBox(height: 8),
                Flexible(
                  child: Text(
                    phase,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Flexible(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 2),
                Flexible(
                  child: Text(
                    subtitle,
                    style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
