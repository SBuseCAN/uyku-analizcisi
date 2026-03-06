import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sleep_record.dart';
import '../providers/sleep_provider.dart';

class QuickAddButton extends StatelessWidget {
  const QuickAddButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.flash_on,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Hızlı Kayıt',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Dün gece uyudunuz mu?',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildQuickOption(
                    context,
                    icon: Icons.sentiment_satisfied_alt,
                    label: 'İyi uyudum',
                    color: Colors.green,
                    quality: 4,
                    bedHour: 23,
                    wakeHour: 7,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildQuickOption(
                    context,
                    icon: Icons.sentiment_neutral,
                    label: 'Normal',
                    color: Colors.orange,
                    quality: 3,
                    bedHour: 0,
                    wakeHour: 7,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildQuickOption(
                    context,
                    icon: Icons.sentiment_dissatisfied,
                    label: 'Kötü uyudum',
                    color: Colors.red,
                    quality: 2,
                    bedHour: 1,
                    wakeHour: 6,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required int quality,
    required int bedHour,
    required int wakeHour,
  }) {
    return InkWell(
      onTap: () => _addQuickRecord(
        context,
        quality: quality,
        bedHour: bedHour,
        wakeHour: wakeHour,
      ),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addQuickRecord(
    BuildContext context, {
    required int quality,
    required int bedHour,
    required int wakeHour,
  }) async {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    
    DateTime bedTime;
    if (bedHour >= 20) {
      bedTime = DateTime(yesterday.year, yesterday.month, yesterday.day, bedHour, 0);
    } else {
      bedTime = DateTime(now.year, now.month, now.day, bedHour, 0);
    }
    
    final wakeTime = DateTime(now.year, now.month, now.day, wakeHour, 0);

    final record = SleepRecord(
      bedTime: bedTime,
      wakeTime: wakeTime,
      quality: quality,
    );

    final provider = context.read<SleepProvider>();
    final success = await provider.addRecord(record);

    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Uyku kaydı eklendi! 🎉'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Bir hata oluştu'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
