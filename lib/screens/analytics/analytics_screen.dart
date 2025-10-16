import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  _AnalyticsScreenState createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _selectedTimeRange = 0; // 0: Week, 1: Month, 2: Year
  final List<String> _timeRanges = ['Week', 'Month', 'Year'];
  
  // Sample data
  final Map<String, double> weeklyData = {
    'Mon': 65,
    'Tue': 59,
    'Wed': 80,
    'Thu': 81,
    'Fri': 56,
    'Sat': 55,
    'Sun': 40,
  };

  final Map<String, double> monthlyData = {
    'Week 1': 320,
    'Week 2': 280,
    'Week 3': 310,
    'Week 4': 350,
  };

  final Map<String, double> yearlyData = {
    'Jan': 1200,
    'Feb': 1100,
    'Mar': 1300,
    'Apr': 1250,
    'May': 1400,
    'Jun': 1350,
    'Jul': 1500,
    'Aug': 1450,
    'Sep': 1600,
    'Oct': 1550,
    'Nov': 1700,
    'Dec': 1650,
  };

  Map<String, double> get currentData {
    switch (_selectedTimeRange) {
      case 0:
        return weeklyData;
      case 1:
        return monthlyData;
      case 2:
        return yearlyData;
      default:
        return weeklyData;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = currentData;
    final dataEntries = data.entries.toList();
    final maxY = data.values.reduce((a, b) => a > b ? a : b) * 1.2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        elevation: 0,
        actions: [
          PopupMenuButton<int>(
            onSelected: (value) {
              setState(() {
                _selectedTimeRange = value;
              });
            },
            itemBuilder: (context) => _timeRanges
                .asMap()
                .entries
                .map((e) => PopupMenuItem(
                      value: e.key,
                      child: Text(e.value),
                    ))
                .toList(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  Text(_timeRanges[_selectedTimeRange]),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Cards
            Row(
              children: [
                _buildSummaryCard(
                  context,
                  'Total Trips',
                  '${data.values.length}',
                  Icons.directions_car,
                  Colors.blue,
                ),
                const SizedBox(width: 16),
                _buildSummaryCard(
                  context,
                  'Avg. Speed',
                  '${(data.values.reduce((a, b) => a + b) / data.length).toStringAsFixed(1)} km/h',
                  Icons.speed,
                  Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildSummaryCard(
                  context,
                  'Distance',
                  '${(data.values.reduce((a, b) => a + b) * 2.5).toStringAsFixed(0)} km',
                  Icons.linear_scale,
                  Colors.orange,
                ),
                const SizedBox(width: 16),
                _buildSummaryCard(
                  context,
                  'Duration',
                  '${(data.values.reduce((a, b) => a + b) * 0.5).toStringAsFixed(0)} hrs',
                  Icons.timer,
                  Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Speed Chart
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Speed Overview',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 250,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: maxY,
                          barTouchData: BarTouchData(
                            enabled: true,
                            touchTooltipData: BarTouchTooltipData(
                              tooltipBgColor: theme.primaryColor,
                              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                                return BarTooltipItem(
                                  '${dataEntries[groupIndex].key}\n${rod.toY.toInt()} km/h',
                                  const TextStyle(
                                    color: Colors.white,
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
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index >= 0 && index < dataEntries.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        dataEntries[index].key,
                                        style: const TextStyle(fontSize: 10),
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
                                reservedSize: 40,
                                getTitlesWidget: (value, meta) {
                                  if (value % 20 == 0) {
                                    return Text(
                                      value.toInt().toString(),
                                      style: const TextStyle(fontSize: 10),
                                    );
                                  }
                                  return const Text('');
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
                          borderData: FlBorderData(show: false),
                          barGroups: dataEntries.asMap().entries.map((entry) {
                            final index = entry.key;
                            final data = entry.value;
                            return BarChartGroupData(
                              x: index,
                              barRods: [
                                BarChartRodData(
                                  toY: data.value,
                                  color: _getBarColor(data.value, maxY),
                                  width: 16,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(4),
                                    topRight: Radius.circular(4),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Recent Trips
            const Text(
              'Recent Trips',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...List.generate(3, (index) => _buildTripItem(context, index)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(icon, color: color, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTripItem(BuildContext context, int index) {
    final now = DateTime.now();
    final date = now.subtract(Duration(days: index));
    final distance = 15.0 + (index * 5.0);
    final duration = 30 + (index * 10);
    final avgSpeed = 50 + (index * 5);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.directions_car, color: Colors.blue),
        ),
        title: Text(
          'Trip to ${['Accra', 'Kumasi', 'Tamale'][index]}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(DateFormat('MMM d, y - hh:mm a').format(date)),
            const SizedBox(height: 4),
            Row(
              children: [
                _buildInfoChip(Icons.speed, '$avgSpeed km/h'),
                const SizedBox(width: 8),
                _buildInfoChip(Icons.timer, '$duration min'),
                const SizedBox(width: 8),
                _buildInfoChip(Icons.linear_scale, '${distance.toStringAsFixed(1)} km'),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () {
          // TODO: Navigate to trip details
        },
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(fontSize: 10, color: Colors.grey[800]),
          ),
        ],
      ),
    );
  }

  Color _getBarColor(double value, double maxY) {
    final percentage = value / maxY;
    if (percentage > 0.8) {
      return Colors.red[400]!;
    } else if (percentage > 0.5) {
      return Colors.orange[400]!;
    } else {
      return Colors.green[400]!;
    }
  }
}
