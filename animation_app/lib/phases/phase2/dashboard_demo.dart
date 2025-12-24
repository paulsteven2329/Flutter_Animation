import 'package:flutter/material.dart';
import 'animated_dashboard_card.dart';

class DashboardDemo extends StatefulWidget {
  const DashboardDemo({super.key});

  @override
  State<DashboardDemo> createState() => _DashboardDemoState();
}

class _DashboardDemoState extends State<DashboardDemo> {
  bool _isDarkMode = false;

  final List<Map<String, dynamic>> _dashboardData = [
    {
      'title': 'Total Sales',
      'value': '24.5K',
      'subtitle': '+12% from last month',
      'icon': Icons.trending_up,
      'color': const Color(0xFF6C5CE7),
      'progress': 0.85,
    },
    {
      'title': 'Active Users',
      'value': '8.2K',
      'subtitle': '+5% from last week',
      'icon': Icons.people,
      'color': const Color(0xFF00B894),
      'progress': 0.65,
    },
    {
      'title': 'Conversion Rate',
      'value': '3.8%',
      'subtitle': '+0.5% improvement',
      'icon': Icons.analytics,
      'color': const Color(0xFFE17055),
      'progress': 0.38,
    },
    {
      'title': 'Revenue',
      'value': '142.3K',
      'subtitle': '+18% this quarter',
      'icon': Icons.attach_money,
      'color': const Color(0xFFF39C12),
      'progress': 0.92,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Phase 2: Dynamic Dashboard'),
          centerTitle: true,
          actions: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: IconButton(
                key: ValueKey(_isDarkMode),
                icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
                onPressed: () {
                  setState(() {
                    _isDarkMode = !_isDarkMode;
                  });
                },
              ),
            ),
          ],
        ),
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _isDarkMode
                  ? [
                      const Color(0xFF1A1A1A),
                      const Color(0xFF2D2D2D),
                    ]
                  : [
                      const Color(0xFFF8F9FA),
                      const Color(0xFFE9ECEF),
                    ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    'Implicit Animations Dashboard',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hover over cards to see smooth transitions',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: _dashboardData.length,
                      itemBuilder: (context, index) {
                        final data = _dashboardData[index];
                        return AnimatedDashboardCard(
                          title: data['title'],
                          value: data['value'],
                          subtitle: data['subtitle'],
                          icon: data['icon'],
                          color: data['color'],
                          progress: data['progress'],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Key Concepts in this Demo',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const _ConceptRow(
                            icon: Icons.animation,
                            text: 'AnimatedContainer for smooth transitions',
                          ),
                          const _ConceptRow(
                            icon: Icons.mouse,
                            text: 'MouseRegion for hover effects',
                          ),
                          const _ConceptRow(
                            icon: Icons.numbers,
                            text: 'TweenAnimationBuilder for counting animations',
                          ),
                          const _ConceptRow(
                            icon: Icons.swap_horiz,
                            text: 'AnimatedSwitcher for theme transitions',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConceptRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ConceptRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Theme.of(context).colorScheme.secondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}