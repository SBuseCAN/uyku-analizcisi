import 'package:flutter/material.dart';
import '../services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final NotificationService _notificationService = NotificationService.instance;
  
  bool _bedtimeReminderEnabled = false;
  TimeOfDay _bedtimeReminder = const TimeOfDay(hour: 23, minute: 0);
  
  bool _wakeupReminderEnabled = false;
  TimeOfDay _wakeupReminder = const TimeOfDay(hour: 7, minute: 0);
  
  bool _weeklyReportEnabled = false;
  
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await _notificationService.getPreferences();
    
    setState(() {
      _bedtimeReminderEnabled = prefs['bedtime_enabled'] as bool;
      _bedtimeReminder = TimeOfDay(
        hour: prefs['bedtime_hour'] as int,
        minute: prefs['bedtime_minute'] as int,
      );
      
      _wakeupReminderEnabled = prefs['wakeup_enabled'] as bool;
      _wakeupReminder = TimeOfDay(
        hour: prefs['wakeup_hour'] as int,
        minute: prefs['wakeup_minute'] as int,
      );
      
      _weeklyReportEnabled = prefs['weekly_report_enabled'] as bool;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayarlar'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Hatırlatıcılar Bölümü
                _buildSectionHeader(context, 'Hatırlatıcılar', Icons.notifications),
                const SizedBox(height: 8),
                _buildReminderCard(
                  context,
                  title: 'Yatma Hatırlatıcısı',
                  subtitle: 'Her gün yatma saatinizi hatırlatır',
                  icon: Icons.bedtime,
                  iconColor: Colors.indigo,
                  enabled: _bedtimeReminderEnabled,
                  time: _bedtimeReminder,
                  onToggle: (value) => _toggleBedtimeReminder(value),
                  onTimeSelect: () => _selectTime(context, isBedtime: true),
                ),
                const SizedBox(height: 8),
                _buildReminderCard(
                  context,
                  title: 'Uyanma Hatırlatıcısı',
                  subtitle: 'Uyku kaydı eklemenizi hatırlatır',
                  icon: Icons.wb_sunny,
                  iconColor: Colors.orange,
                  enabled: _wakeupReminderEnabled,
                  time: _wakeupReminder,
                  onToggle: (value) => _toggleWakeupReminder(value),
                  onTimeSelect: () => _selectTime(context, isBedtime: false),
                ),
                const SizedBox(height: 8),
                _buildSimpleToggleCard(
                  context,
                  title: 'Haftalık Rapor',
                  subtitle: 'Her Pazar saat 10:00\'da haftalık özet',
                  icon: Icons.assessment,
                  iconColor: Colors.purple,
                  enabled: _weeklyReportEnabled,
                  onToggle: (value) => _toggleWeeklyReport(value),
                ),
                
                const SizedBox(height: 24),
                
                // Uyku Hedefleri Bölümü
                _buildSectionHeader(context, 'Uyku Hedefleri', Icons.flag),
                const SizedBox(height: 8),
                _buildInfoCard(
                  context,
                  title: 'Önerilen Uyku Süresi',
                  content: 'Yetişkinler için 7-9 saat',
                  icon: Icons.access_time,
                ),
                const SizedBox(height: 8),
                _buildInfoCard(
                  context,
                  title: 'İdeal Yatış Saati',
                  content: '22:00 - 23:00 arası',
                  icon: Icons.bedtime,
                ),
                
                const SizedBox(height: 24),
                
                // Hakkında Bölümü
                _buildSectionHeader(context, 'Hakkında', Icons.info),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.nightlight_round,
                              color: Theme.of(context).colorScheme.primary,
                              size: 32,
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Uyku Kalitesi Analizcisi',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Versiyon 1.0.0',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Bu uygulama uyku düzeninizi takip etmenize, '
                          'analizler yapmanıza ve daha kaliteli uyku için '
                          'öneriler almanıza yardımcı olur.',
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildReminderCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required bool enabled,
    required TimeOfDay time,
    required ValueChanged<bool> onToggle,
    required VoidCallback onTimeSelect,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: enabled,
                  onChanged: onToggle,
                ),
              ],
            ),
            if (enabled) ...[
              const Divider(height: 24),
              InkWell(
                onTap: onTimeSelect,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.access_time, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.edit, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleToggleCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required bool enabled,
    required ValueChanged<bool> onToggle,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: enabled,
              onChanged: onToggle,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context, {
    required String title,
    required String content,
    required IconData icon,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    content,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectTime(BuildContext context, {required bool isBedtime}) async {
    final initialTime = isBedtime ? _bedtimeReminder : _wakeupReminder;
    
    final time = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );
    
    if (time != null) {
      setState(() {
        if (isBedtime) {
          _bedtimeReminder = time;
        } else {
          _wakeupReminder = time;
        }
      });
      
      // Bildirimi güncelle
      if (isBedtime && _bedtimeReminderEnabled) {
        await _notificationService.scheduleBedtimeReminder(time.hour, time.minute);
      } else if (!isBedtime && _wakeupReminderEnabled) {
        await _notificationService.scheduleWakeupReminder(time.hour, time.minute);
      }
    }
  }

  Future<void> _toggleBedtimeReminder(bool enabled) async {
    setState(() {
      _bedtimeReminderEnabled = enabled;
    });
    
    if (enabled) {
      final hasPermission = await _notificationService.requestPermission();
      if (hasPermission) {
        await _notificationService.scheduleBedtimeReminder(
          _bedtimeReminder.hour,
          _bedtimeReminder.minute,
        );
      } else {
        setState(() {
          _bedtimeReminderEnabled = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bildirim izni gerekli'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } else {
      await _notificationService.cancelBedtimeReminder();
    }
  }

  Future<void> _toggleWakeupReminder(bool enabled) async {
    setState(() {
      _wakeupReminderEnabled = enabled;
    });
    
    if (enabled) {
      final hasPermission = await _notificationService.requestPermission();
      if (hasPermission) {
        await _notificationService.scheduleWakeupReminder(
          _wakeupReminder.hour,
          _wakeupReminder.minute,
        );
      } else {
        setState(() {
          _wakeupReminderEnabled = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bildirim izni gerekli'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } else {
      await _notificationService.cancelWakeupReminder();
    }
  }

  Future<void> _toggleWeeklyReport(bool enabled) async {
    setState(() {
      _weeklyReportEnabled = enabled;
    });
    
    if (enabled) {
      final hasPermission = await _notificationService.requestPermission();
      if (hasPermission) {
        await _notificationService.scheduleWeeklyReport();
      } else {
        setState(() {
          _weeklyReportEnabled = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bildirim izni gerekli'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    } else {
      await _notificationService.cancelWeeklyReport();
    }
  }
}
