import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/sleep_record.dart';

class SleepQualityChart extends StatelessWidget {
  final List<SleepRecord> records;

  const SleepQualityChart({
    super.key,
    required this.records,
  });

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return const Center(
        child: Text('Veri yok'),
      );
    }

    // Kalite dağılımını hesapla
    final qualityCount = <int, int>{
      1: 0,
      2: 0,
      3: 0,
      4: 0,
      5: 0,
    };
    
    for (var record in records) {
      qualityCount[record.quality] = (qualityCount[record.quality] ?? 0) + 1;
    }

    final sections = <PieChartSectionData>[];
    final total = records.length;

    final colors = {
      1: Colors.red.shade400,
      2: Colors.orange.shade400,
      3: Colors.yellow.shade600,
      4: Colors.lightGreen.shade400,
      5: Colors.green.shade600,
    };

    final emojis = {
      1: '😫',
      2: '😕',
      3: '😐',
      4: '😊',
      5: '😴',
    };

    for (int i = 1; i <= 5; i++) {
      final count = qualityCount[i] ?? 0;
      if (count > 0) {
        final percentage = (count / total) * 100;
        sections.add(
          PieChartSectionData(
            value: count.toDouble(),
            title: percentage >= 10 ? '${percentage.toStringAsFixed(0)}%' : '',
            color: colors[i],
            radius: 60,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            badgeWidget: percentage >= 15
                ? Text(emojis[i]!, style: const TextStyle(fontSize: 16))
                : null,
            badgePositionPercentageOffset: 1.3,
          ),
        );
      }
    }

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: PieChart(
            PieChartData(
              sections: sections,
              sectionsSpace: 2,
              centerSpaceRadius: 30,
              pieTouchData: PieTouchData(
                enabled: true,
                touchCallback: (FlTouchEvent event, PieTouchResponse? response) {
                  // Touch handling
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 1,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 5; i >= 1; i--)
                if ((qualityCount[i] ?? 0) > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: colors[i],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${emojis[i]} ${qualityCount[i]}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}
