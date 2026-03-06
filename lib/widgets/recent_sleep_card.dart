import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/sleep_record.dart';

class RecentSleepCard extends StatelessWidget {
  final SleepRecord record;

  const RecentSleepCard({
    super.key,
    required this.record,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Emoji ve tarih
            Column(
              children: [
                Text(
                  record.qualityEmoji,
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('d MMM', 'tr_TR').format(record.bedTime),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            
            // Detaylar
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.bedtime,
                        size: 14,
                        color: Colors.indigo.shade300,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('HH:mm').format(record.bedTime),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward,
                        size: 12,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.wb_sunny,
                        size: 14,
                        color: Colors.orange.shade300,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('HH:mm').format(record.wakeTime),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (record.notes != null && record.notes!.isNotEmpty)
                    Text(
                      record.notes!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            
            // Süre
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _getDurationColor(record.sleepDuration).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                record.formattedDuration,
                style: TextStyle(
                  color: _getDurationColor(record.sleepDuration),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getDurationColor(double hours) {
    if (hours < 6) return Colors.red;
    if (hours < 7) return Colors.orange;
    if (hours <= 9) return Colors.green;
    return Colors.blue;
  }
}
