import 'package:flutter/material.dart';

class RecommendationCard extends StatelessWidget {
  final String recommendation;

  const RecommendationCard({
    super.key,
    required this.recommendation,
  });

  @override
  Widget build(BuildContext context) {
    // Emoji'yi ve içeriği ayır
    IconData icon;
    Color color;
    String text = recommendation;

    if (recommendation.startsWith('✅')) {
      icon = Icons.check_circle;
      color = Colors.green;
      text = recommendation.substring(2).trim();
    } else if (recommendation.startsWith('⚠️')) {
      icon = Icons.warning;
      color = Colors.orange;
      text = recommendation.substring(2).trim();
    } else if (recommendation.startsWith('💡')) {
      icon = Icons.lightbulb;
      color = Colors.amber;
      text = recommendation.substring(2).trim();
    } else if (recommendation.startsWith('😟')) {
      icon = Icons.sentiment_dissatisfied;
      color = Colors.red;
      text = recommendation.substring(2).trim();
    } else if (recommendation.startsWith('✨')) {
      icon = Icons.auto_awesome;
      color = Colors.purple;
      text = recommendation.substring(2).trim();
    } else if (recommendation.startsWith('📅')) {
      icon = Icons.calendar_today;
      color = Colors.blue;
      text = recommendation.substring(2).trim();
    } else if (recommendation.startsWith('🎯')) {
      icon = Icons.gps_fixed;
      color = Colors.teal;
      text = recommendation.substring(2).trim();
    } else if (recommendation.startsWith('📈')) {
      icon = Icons.trending_up;
      color = Colors.green;
      text = recommendation.substring(2).trim();
    } else if (recommendation.startsWith('📉')) {
      icon = Icons.trending_down;
      color = Colors.red;
      text = recommendation.substring(2).trim();
    } else if (recommendation.startsWith('🌙')) {
      icon = Icons.nightlight_round;
      color = Colors.indigo;
      text = recommendation.substring(2).trim();
    } else if (recommendation.startsWith('💤')) {
      icon = Icons.hotel;
      color = Colors.blue;
      text = recommendation.substring(2).trim();
    } else if (recommendation.startsWith('   •')) {
      // Alt madde
      return Padding(
        padding: const EdgeInsets.only(left: 32),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '•',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                recommendation.substring(4).trim(),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      );
    } else {
      icon = Icons.info;
      color = Colors.grey;
    }

    return Card(
      elevation: 0,
      color: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
