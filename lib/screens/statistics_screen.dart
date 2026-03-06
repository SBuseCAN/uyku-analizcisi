import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/sleep_provider.dart';
import '../services/analysis_service.dart';
import '../widgets/sleep_duration_chart.dart';
import '../widgets/sleep_quality_chart.dart';
import '../widgets/recommendation_card.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int _selectedPeriod = 7; // 7, 14, 30 gün

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('İstatistikler'),
        centerTitle: true,
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.calendar_today),
            onSelected: (value) {
              setState(() {
                _selectedPeriod = value;
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 7,
                child: Row(
                  children: [
                    if (_selectedPeriod == 7)
                      const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    const Text('Son 7 Gün'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 14,
                child: Row(
                  children: [
                    if (_selectedPeriod == 14)
                      const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    const Text('Son 14 Gün'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 30,
                child: Row(
                  children: [
                    if (_selectedPeriod == 30)
                      const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    const Text('Son 30 Gün'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<SleepProvider>(
        builder: (context, provider, child) {
          return FutureBuilder<SleepAnalysis>(
            future: provider.getAnalysisForDays(_selectedPeriod),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.totalRecords == 0) {
                return _buildEmptyState(context);
              }

              final analysis = snapshot.data!;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Dönem başlığı
                    Text(
                      'Son $_selectedPeriod Gün',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${analysis.totalRecords} uyku kaydı analiz edildi',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Özet kartları
                    _buildSummaryCards(context, analysis),
                    const SizedBox(height: 24),

                    // Uyku Süresi Grafiği
                    _buildChartCard(
                      context,
                      title: 'Günlük Uyku Süresi',
                      child: SizedBox(
                        height: 200,
                        child: SleepDurationChart(
                          records: provider.weeklyRecords,
                          days: _selectedPeriod,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Uyku Kalitesi Grafiği
                    _buildChartCard(
                      context,
                      title: 'Uyku Kalitesi Dağılımı',
                      child: SizedBox(
                        height: 200,
                        child: SleepQualityChart(
                          records: provider.weeklyRecords,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Öneriler
                    Text(
                      '💡 Öneriler',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...analysis.recommendations.map(
                      (rec) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: RecommendationCard(recommendation: rec),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context, SleepAnalysis analysis) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard(
          context,
          icon: Icons.access_time,
          iconColor: Colors.blue,
          label: 'Ort. Uyku',
          value: '${analysis.averageDuration.toStringAsFixed(1)}s',
        ),
        _buildStatCard(
          context,
          icon: Icons.star,
          iconColor: Colors.amber,
          label: 'Ort. Kalite',
          value: '${analysis.averageQuality.toStringAsFixed(1)}/5',
        ),
        _buildStatCard(
          context,
          icon: Icons.bedtime,
          iconColor: Colors.indigo,
          label: 'Ort. Yatış',
          value: _formatHour(analysis.averageBedTimeHour),
        ),
        _buildStatCard(
          context,
          icon: Icons.wb_sunny,
          iconColor: Colors.orange,
          label: 'Ort. Kalkış',
          value: _formatHour(analysis.averageWakeTimeHour),
        ),
        _buildStatCard(
          context,
          icon: Icons.sync,
          iconColor: Colors.green,
          label: 'Tutarlılık',
          value: '${analysis.consistencyScore.toStringAsFixed(0)}%',
        ),
        _buildStatCard(
          context,
          icon: Icons.calendar_today,
          iconColor: Colors.purple,
          label: 'Kayıt Sayısı',
          value: '${analysis.totalRecords}',
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: iconColor, size: 20),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Henüz yeterli veri yok',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'İstatistikleri görmek için uyku kaydı ekleyin',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  String _formatHour(double hour) {
    // Normalize et (24'ten büyükse 24'ü çıkar)
    final normalizedHour = hour > 24 ? hour - 24 : hour;
    final h = normalizedHour.floor();
    final m = ((normalizedHour - h) * 60).round();
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }
}
