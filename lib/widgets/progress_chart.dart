import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../utils/app_theme.dart';

/// Reusable widget for displaying habit completion progress chart
class ProgressChart extends StatelessWidget {
  final Map<String, int> data;
  final String title;
  final Color? barColor;

  const ProgressChart({
    super.key,
    required this.data,
    required this.title,
    this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    final displayColor = barColor ?? AppTheme.primaryColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            // Scroll hint
            if (data.length > 7)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.swipe,
                    size: 14,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Swipe to see all days',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 10,
                      color: Colors.grey.shade600,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: _calculateChartWidth(),
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: _getMaxY(),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final date = data.keys.elementAt(groupIndex);
                        final value = rod.toY.toInt();
                        return BarTooltipItem(
                          '$date\n$value completed',
                          TextStyle(
                            color: isDark ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < data.keys.length) {
                            // Show all labels since chart is now scrollable
                            final date = data.keys.elementAt(index);
                            final parts = date.split('/');
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                parts[0],
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontSize: 10,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: isDark
                            ? Colors.grey.shade800
                            : Colors.grey.shade300,
                        strokeWidth: 1,
                      );
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: _generateBarGroups(displayColor),
                ),
              ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _getMaxY() {
    if (data.isEmpty) return 10;
    final maxValue = data.values.reduce((a, b) => a > b ? a : b);
    return (maxValue + 2).toDouble();
  }

  double _calculateChartWidth() {
    // Calculate width based on number of data points
    // Give each bar ~40px of space for comfortable viewing
    final barWidth = 40.0;
    final minWidth = 300.0; // Minimum width for small datasets
    final calculatedWidth = data.length * barWidth;
    return calculatedWidth > minWidth ? calculatedWidth : minWidth;
  }

  List<BarChartGroupData> _generateBarGroups(Color color) {
    return data.entries.toList().asMap().entries.map((entry) {
      final index = entry.key;
      final value = entry.value.value.toDouble();

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: value,
            color: color,
            width: 16,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                color.withOpacity(0.7),
                color,
              ],
            ),
          ),
        ],
      );
    }).toList();
  }
}

/// Widget for displaying completion rate with circular progress
class CompletionRateChart extends StatelessWidget {
  final double completionRate;
  final String label;

  const CompletionRateChart({
    super.key,
    required this.completionRate,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (completionRate * 100).toInt();
    final color = _getColorForRate(completionRate);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: CircularProgressIndicator(
                      value: completionRate,
                      strokeWidth: 12,
                      backgroundColor: Theme.of(context).brightness ==
                              Brightness.dark
                          ? Colors.grey.shade800
                          : Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$percentage%',
                        style:
                            Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: color,
                                ),
                      ),
                      Text(
                        'Completed',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColorForRate(double rate) {
    if (rate >= 0.8) return AppTheme.successColor;
    if (rate >= 0.6) return AppTheme.primaryColor;
    if (rate >= 0.4) return AppTheme.warningColor;
    return AppTheme.errorColor;
  }
}
