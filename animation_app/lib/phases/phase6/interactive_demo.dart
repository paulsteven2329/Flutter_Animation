import 'package:flutter/material.dart';

class InteractiveDemo extends StatefulWidget {
  const InteractiveDemo({super.key});

  @override
  State<InteractiveDemo> createState() => _InteractiveDemoState();
}

class _InteractiveDemoState extends State<InteractiveDemo> {
  int _selectedIndex = 0;

  final List<Widget> _demos = [
    const DraggableCardsDemo(),
    const SwipeToDismissDemo(),
    const InteractiveChartDemo(),
  ];

  final List<String> _titles = [
    'Draggable Cards',
    'Swipe to Dismiss',
    'Interactive Chart',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Phase 6: ${_titles[_selectedIndex]}'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            height: 60,
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: List.generate(_titles.length, (index) {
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
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Center(
                        child: Text(
                          _titles[index].split(' ')[0],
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
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _demos[_selectedIndex],
            ),
          ),
        ],
      ),
    );
  }
}

class DraggableCardsDemo extends StatefulWidget {
  const DraggableCardsDemo({super.key});

  @override
  State<DraggableCardsDemo> createState() => _DraggableCardsDemoState();
}

class _DraggableCardsDemoState extends State<DraggableCardsDemo> {
  final List<CardData> _cards = [
    CardData(
      id: 1,
      title: 'Card 1',
      color: const Color(0xFF6C5CE7),
      offset: Offset.zero,
    ),
    CardData(
      id: 2,
      title: 'Card 2',
      color: const Color(0xFF00B894),
      offset: const Offset(20, 20),
    ),
    CardData(
      id: 3,
      title: 'Card 3',
      color: const Color(0xFFE17055),
      offset: const Offset(40, 40),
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
            'Drag the cards around!',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Stack(
              children: _cards.map((card) {
                return AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  left: card.offset.dx,
                  top: card.offset.dy,
                  child: Draggable<CardData>(
                    data: card,
                    feedback: _buildCard(card, isDragging: true),
                    childWhenDragging: Container(),
                    onDragEnd: (details) {
                      setState(() {
                        final renderBox =
                            context.findRenderObject() as RenderBox;
                        final localPosition = renderBox.globalToLocal(
                          details.offset,
                        );
                        card.offset = Offset(
                          localPosition.dx - 75,
                          localPosition.dy -
                              75 -
                              120, // Adjust for AppBar and padding
                        );
                      });
                    },
                    child: _buildCard(card),
                  ),
                );
              }).toList(),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Interaction Features:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('• Drag cards to reposition them'),
                  const Text('• Smooth animations when released'),
                  const Text('• Visual feedback during drag'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(CardData card, {bool isDragging = false}) {
    return Container(
      width: 150,
      height: 100,
      decoration: BoxDecoration(
        color: card.color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: card.color.withOpacity(0.3),
            blurRadius: isDragging ? 20 : 8,
            spreadRadius: isDragging ? 4 : 2,
          ),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.drag_handle, color: Colors.white, size: 24),
            const SizedBox(height: 8),
            Text(
              card.title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CardData {
  final int id;
  final String title;
  final Color color;
  Offset offset;

  CardData({
    required this.id,
    required this.title,
    required this.color,
    required this.offset,
  });
}

class SwipeToDismissDemo extends StatefulWidget {
  const SwipeToDismissDemo({super.key});

  @override
  State<SwipeToDismissDemo> createState() => _SwipeToDismissDemoState();
}

class _SwipeToDismissDemoState extends State<SwipeToDismissDemo> {
  final List<String> _items = [
    'Swipe me left to delete',
    'I can be dismissed too!',
    'Try swiping this one',
    'Drag me to remove',
    'Interactive dismissal',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Swipe items left to dismiss',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return Dismissible(
                  key: Key(item),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  onDismissed: (direction) {
                    setState(() {
                      _items.removeAt(index);
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$item dismissed'),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () {
                            setState(() {
                              _items.insert(index, item);
                            });
                          },
                        ),
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text('${index + 1}'),
                      ),
                      title: Text(item),
                      trailing: const Icon(Icons.arrow_back_ios),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_items.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 80,
                      color: Colors.green[300],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'All items dismissed!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _items.addAll([
                            'Swipe me left to delete',
                            'I can be dismissed too!',
                            'Try swiping this one',
                            'Drag me to remove',
                            'Interactive dismissal',
                          ]);
                        });
                      },
                      child: const Text('Reset Items'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class InteractiveChartDemo extends StatefulWidget {
  const InteractiveChartDemo({super.key});

  @override
  State<InteractiveChartDemo> createState() => _InteractiveChartDemoState();
}

class _InteractiveChartDemoState extends State<InteractiveChartDemo>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  final List<double> _data = [20, 45, 28, 80, 99, 40, 55];
  int _selectedIndex = -1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tap on chart bars to interact',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (_selectedIndex >= 0)
            Card(
              // ignore: deprecated_member_use
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.bar_chart,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bar ${_selectedIndex + 1} Selected',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Value: ${_data[_selectedIndex].toInt()}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),
          Expanded(
            child: GestureDetector(
              onTapUp: (details) {
                final RenderBox renderBox =
                    context.findRenderObject() as RenderBox;
                final localPosition = renderBox.globalToLocal(
                  details.globalPosition,
                );
                _handleTap(localPosition);
              },
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size.infinite,
                    painter: InteractiveChartPainter(
                      _data,
                      _selectedIndex,
                      _controller.value,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleTap(Offset position) {
    // Calculate which bar was tapped based on position
    const barCount = 7;
    final barWidth = (context.size?.width ?? 0) / (barCount * 2);
    final tappedIndex = (position.dx / (barWidth * 2)).floor();

    if (tappedIndex >= 0 && tappedIndex < _data.length) {
      setState(() {
        _selectedIndex = tappedIndex;
      });
      _controller.forward().then((_) => _controller.reverse());
    }
  }
}

class InteractiveChartPainter extends CustomPainter {
  final List<double> data;
  final int selectedIndex;
  final double animationValue;

  InteractiveChartPainter(this.data, this.selectedIndex, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final barWidth = size.width / (data.length * 2);
    final maxValue = data.reduce((a, b) => a > b ? a : b);

    for (int i = 0; i < data.length; i++) {
      final isSelected = i == selectedIndex;
      final barHeight = (data[i] / maxValue) * size.height * 0.8;
      final animatedHeight = isSelected
          ? barHeight * (1 + animationValue * 0.1)
          : barHeight;

      final x = i * barWidth * 2 + barWidth * 0.5;
      final y = size.height - animatedHeight - 40;

      paint.color = isSelected
          ? Color.lerp(
              const Color(0xFF6C5CE7),
              const Color(0xFFE17055),
              animationValue,
            )!
          : Color.lerp(
              const Color(0xFF6C5CE7),
              const Color(0xFFE17055),
              i / data.length,
              // ignore: deprecated_member_use
            )!.withOpacity(0.7);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth, animatedHeight),
          const Radius.circular(8),
        ),
        paint,
      );

      // Draw selection indicator
      if (isSelected) {
        final indicatorPaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 2, y - 2, barWidth + 4, animatedHeight + 4),
            const Radius.circular(10),
          ),
          indicatorPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
