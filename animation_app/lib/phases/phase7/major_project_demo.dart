import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'animated_onboarding.dart';
import 'portfolio_section.dart';
import 'game_section.dart';
import 'settings_panel.dart';
import 'performance_dashboard.dart';
import 'core_animation_utils.dart';

class MajorProjectDemo extends StatefulWidget {
  const MajorProjectDemo({super.key});

  @override
  State<MajorProjectDemo> createState() => _MajorProjectDemoState();
}

class _MajorProjectDemoState extends State<MajorProjectDemo>
    with TickerProviderStateMixin {
  late AnimationControllerManager _controllerManager;
  late PerformanceMonitor _performanceMonitor;
  
  int _currentIndex = 0;
  bool _showOnboarding = true;

  final List<Widget> _pages = [];
  final List<String> _titles = [
    'Portfolio',
    'Games',
    'Performance',
    'Settings',
  ];

  @override
  void initState() {
    super.initState();
    _controllerManager = AnimationControllerManager();
    _performanceMonitor = PerformanceMonitor();
    
    _pages.addAll([
      const PortfolioSection(),
      const GameSection(),
      const PerformanceDashboard(),
      const SettingsPanel(),
    ]);

    // Start performance monitoring
    _performanceMonitor.startAnimation('major_project');
  }

  @override
  void dispose() {
    _controllerManager.disposeAll();
    _performanceMonitor.stopAnimation('major_project');
    super.dispose();
  }

  void _completeOnboarding() {
    setState(() {
      _showOnboarding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showOnboarding) {
      return AnimatedOnboarding(
        onComplete: _completeOnboarding,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () {
              setState(() {
                _currentIndex = 2; // Performance tab
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              HapticFeedback.lightImpact();
              setState(() {
                _showOnboarding = true;
              });
            },
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeInOut,
        transitionBuilder: (child, animation) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(animation),
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
        child: Container(
          key: ValueKey(_currentIndex),
          child: _pages[_currentIndex],
        ),
      ),
      bottomNavigationBar: _buildAnimatedBottomNav(),
    );
  }

  Widget _buildAnimatedBottomNav() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: List.generate(4, (index) {
          final isSelected = index == _currentIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() {
                  _currentIndex = index;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getIconForIndex(index),
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey,
                        size: isSelected ? 28 : 24,
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 300),
                      opacity: isSelected ? 1.0 : 0.0,
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  IconData _getIconForIndex(int index) {
    const icons = [
      Icons.person,
      Icons.games,
      Icons.analytics,
      Icons.settings,
    ];
    return icons[index];
  }
}