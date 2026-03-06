import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/sleep_record.dart';

class SleepDurationChart extends StatelessWidget {
  final List<SleepRecord> records;
  final int days;

  const SleepDurationChart({
    super.key,
    required this.records,
    this.days = 7,
  });

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return const Center(
        child: Text('Veri yok'),
      );
    }

    // Son X günün verilerini hazırla
    final chartData = _prepareChartData();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 12,
        minY: 0,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (group) => Colors.blueGrey.shade800,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                '${rod.toY.toStringAsFixed(1)} saat',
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
                if (index < 0 || index >= chartData.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    chartData[index]['label'] as String,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodySmall?.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                );
              },
              reservedSize: 30,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 3,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}s',
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodySmall?.color,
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
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          show: true,
          horizontalInterval: 3,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) {
            if (value == 7 || value == 9) {
              return FlLine(
                color: Colors.green.withOpacity(0.3),
                strokeWidth: 1,
                dashArray: [5, 5],
              );
            }
            return FlLine(
              color: Colors.grey.withOpacity(0.2),
              strokeWidth: 1,
            );
          },
        ),
        barGroups: chartData.asMap().entries.map((entry) {
          final index = entry.key;
          final data = entry.value;
          final duration = data['duration'] as double;
          
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: duration,
                color: _getBarColor(duration),
                width: days <= 7 ? 20 : 12,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  List<Map<String, dynamic>> _prepareChartData() {
    final List<Map<String, dynamic>> data = [];
    final now = DateTime.now();
    
    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = DateFormat('yyyy-MM-dd').format(date);
      
      // O güne ait kaydı bul
      final recordsForDay = records.where((r) {
        final recordDate = DateFormat('yyyy-MM-dd').format(r.wakeTime);
        return recordDate == dateKey;
      }).toList();
      
      double duration = 0;
      if (recordsForDay.isNotEmpty) {
        duration = recordsForDay.first.sleepDuration;
      }
      
      data.add({
        'date': date,
        'label': DateFormat('E', 'tr_TR').format(date).substring(0, 2),
        'duration': duration,
      });
    }
    
    return data;
  }

  Color _getBarColor(double hours) {
    if (hours == 0) return Colors.grey.shade300;
    if (hours < 6) return Colors.red.shade400;
    if (hours < 7) return Colors.orange.shade400;
    if (hours <= 9) return Colors.green.shade400;
    return Colors.blue.shade400;
  }
}
