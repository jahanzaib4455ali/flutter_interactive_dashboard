// Flutter Interactive Dashboard
// Save this file as lib/main.dart in a new Flutter project.

import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Interactive Dashboard',
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
      ),
      home: const DashboardPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Data for the chart
  List<FlSpot> _spots = List.generate(
    8,
        (i) => FlSpot(i.toDouble(), Random().nextDouble() * 10),
  );

  // Cards for the draggable grid
  List<DashboardCardModel> _cards = List.generate(
    6,
        (i) => DashboardCardModel('Item ${i + 1}', 'Subtitle ${i + 1}'),
  );

  // Page controller for swipeable cards
  final PageController _pageController = PageController(viewportFraction: 0.86);

  // Keep track of expanded card index (for tap expand/collapse)
  int? _expandedIndex;

  // Helper: generate new random chart data (animated)
  void _randomizeChart() {
    setState(() {
      _spots = List.generate(
        8,
            (i) => FlSpot(i.toDouble(), Random().nextDouble() * 10),
      );
    });
  }

  // Swap two cards by index (used when a drag completes on a target)
  void _swapCards(int from, int to) {
    setState(() {
      final item = _cards.removeAt(from);
      _cards.insert(to, item);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Interactive Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Randomize chart',
            onPressed: _randomizeChart,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              // --- Dynamic chart ---
              SizedBox(
                height: 220,
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Sales (animated)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 700),
                            child: LineChartWidget(spots: _spots, key: ValueKey(_spots.map((s) => s.y).join(','))),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // --- Draggable & reorderable grid ---
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Widgets (drag to reorder)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Expanded(
                      child: GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.2,
                        ),
                        itemCount: _cards.length,
                        itemBuilder: (context, index) {
                          final card = _cards[index];
                          return LongPressDraggable<int>(
                            data: index,
                            dragAnchorStrategy: pointerDragAnchorStrategy,
                            feedback: Material(
                              color: Colors.transparent,
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width * 0.42,
                                child: Opacity(
                                  opacity: 0.95,
                                  child: Card(
                                    elevation: 6,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(card.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                          const SizedBox(height: 6),
                                          Text(card.subtitle),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            child: DragTarget<int>(
                              onWillAccept: (fromIndex) => fromIndex != index,
                              onAccept: (fromIndex) => _swapCards(fromIndex, index),
                              builder: (context, candidateData, rejectedData) {
                                return Card(
                                  elevation: candidateData.isNotEmpty ? 8 : 3,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(card.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 6),
                                        Text(card.subtitle),
                                        const Spacer(),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Icon(Icons.bar_chart),
                                            Text('Status: ${index + 1}'),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // --- Swipeable, tappable cards (PageView) ---
              SizedBox(
                height: 160,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Featured (swipe & tap to expand)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: 5,
                        padEnds: true,
                        itemBuilder: (context, index) {
                          final expanded = _expandedIndex == index;
                          return GestureDetector(
                            onTap: () => setState(() => _expandedIndex = expanded ? null : index),
                            child: AnimatedPadding(
                              duration: const Duration(milliseconds: 350),
                              padding: EdgeInsets.symmetric(vertical: expanded ? 0 : 12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeInOut,
                                margin: const EdgeInsets.symmetric(horizontal: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 4)),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Card ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 6),
                                      Text('Tap to ${expanded ? 'collapse' : 'expand'} this card.'),
                                      const Spacer(),
                                      if (expanded)
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Divider(),
                                            const SizedBox(height: 6),
                                            const Text('Expanded content — charts, details, buttons.'),
                                            const SizedBox(height: 6),
                                            Row(
                                              children: [
                                                ElevatedButton(onPressed: () {}, child: const Text('Action')),
                                                const SizedBox(width: 8),
                                                OutlinedButton(onPressed: () {}, child: const Text('More')),
                                              ],
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Simple model for dashboard cards
class DashboardCardModel {
  final String title;
  final String subtitle;
  DashboardCardModel(this.title, this.subtitle);
}

// --- Line chart widget using fl_chart ---
class LineChartWidget extends StatelessWidget {
  final List<FlSpot> spots;

  const LineChartWidget({super.key, required this.spots});

  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (spots.isEmpty ? 1 : spots.last.x),
        minY: 0,
        maxY: 12,
        lineTouchData: LineTouchData(enabled: true),
        gridData: FlGridData(show: true),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
        ),
        borderData: FlBorderData(show: true),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            barWidth: 3,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [Colors.orange.withOpacity(0.3), Colors.transparent], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
          ),
        ],
        // Animate changes — fl_chart supports animation when the entire widget is rebuilt.
      ),

    );
  }
}

