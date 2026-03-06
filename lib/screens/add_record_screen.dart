import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/sleep_record.dart';
import '../providers/sleep_provider.dart';

class AddRecordScreen extends StatefulWidget {
  final SleepRecord? editRecord;

  const AddRecordScreen({super.key, this.editRecord});

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  late DateTime _bedTime;
  late DateTime _wakeTime;
  int _quality = 3;
  final TextEditingController _notesController = TextEditingController();
  bool _isSaving = false;

  bool get isEditing => widget.editRecord != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _bedTime = widget.editRecord!.bedTime;
      _wakeTime = widget.editRecord!.wakeTime;
      _quality = widget.editRecord!.quality;
      _notesController.text = widget.editRecord!.notes ?? '';
    } else {
      // Varsayılan değerler
      final now = DateTime.now();
      _bedTime = DateTime(now.year, now.month, now.day - 1, 23, 0);
      _wakeTime = DateTime(now.year, now.month, now.day, 7, 0);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Kaydı Düzenle' : 'Uyku Kaydı Ekle'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Yatış Zamanı
            _buildTimeCard(
              context,
              title: 'Yatış Zamanı',
              icon: Icons.bedtime,
              iconColor: Colors.indigo,
              dateTime: _bedTime,
              onTap: () => _selectDateTime(context, isWakeTime: false),
            ),
            const SizedBox(height: 16),

            // Kalkış Zamanı
            _buildTimeCard(
              context,
              title: 'Kalkış Zamanı',
              icon: Icons.wb_sunny,
              iconColor: Colors.orange,
              dateTime: _wakeTime,
              onTap: () => _selectDateTime(context, isWakeTime: true),
            ),
            const SizedBox(height: 16),

            // Uyku Süresi Özeti
            _buildDurationCard(context),
            const SizedBox(height: 24),

            // Uyku Kalitesi
            _buildQualitySelector(context),
            const SizedBox(height: 24),

            // Notlar
            _buildNotesField(context),
            const SizedBox(height: 32),

            // Kaydet Butonu
            FilledButton.icon(
              onPressed: _isSaving ? null : _saveRecord,
              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(isEditing ? 'Güncelle' : 'Kaydet'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required DateTime dateTime,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd MMM yyyy, HH:mm', 'tr_TR').format(dateTime),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.edit_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDurationCard(BuildContext context) {
    final duration = _wakeTime.difference(_bedTime);
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    Color durationColor;
    String durationStatus;
    if (hours < 6) {
      durationColor = Colors.red;
      durationStatus = 'Yetersiz';
    } else if (hours < 7) {
      durationColor = Colors.orange;
      durationStatus = 'Az';
    } else if (hours <= 9) {
      durationColor = Colors.green;
      durationStatus = 'İdeal';
    } else {
      durationColor = Colors.blue;
      durationStatus = 'Fazla';
    }

    return Card(
      color: durationColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.access_time, color: durationColor),
            const SizedBox(width: 8),
            Text(
              '${hours}s ${minutes}dk',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: durationColor,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: durationColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                durationStatus,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQualitySelector(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Uyku Kalitesi',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(5, (index) {
                final value = index + 1;
                final isSelected = _quality == value;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _quality = value;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _getQualityEmoji(value),
                          style: const TextStyle(fontSize: 28),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$value',
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                _getQualityText(_quality),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesField(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notlar (Opsiyonel)',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Uykunuzla ilgili notlar ekleyin...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getQualityEmoji(int quality) {
    switch (quality) {
      case 1:
        return '😫';
      case 2:
        return '😕';
      case 3:
        return '😐';
      case 4:
        return '😊';
      case 5:
        return '😴';
      default:
        return '😐';
    }
  }

  String _getQualityText(int quality) {
    switch (quality) {
      case 1:
        return 'Çok Kötü';
      case 2:
        return 'Kötü';
      case 3:
        return 'Normal';
      case 4:
        return 'İyi';
      case 5:
        return 'Mükemmel';
      default:
        return 'Normal';
    }
  }

  Future<void> _selectDateTime(BuildContext context, {required bool isWakeTime}) async {
    final currentDateTime = isWakeTime ? _wakeTime : _bedTime;

    // Tarih seç
    final date = await showDatePicker(
      context: context,
      initialDate: currentDateTime,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      locale: const Locale('tr', 'TR'),
    );

    if (date == null) return;

    // Saat seç
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(currentDateTime),
    );

    if (time == null) return;

    setState(() {
      final newDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );

      if (isWakeTime) {
        _wakeTime = newDateTime;
      } else {
        _bedTime = newDateTime;
      }
    });
  }

  Future<void> _saveRecord() async {
    // Validasyon
    if (_wakeTime.isBefore(_bedTime)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kalkış zamanı yatış zamanından önce olamaz!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final record = SleepRecord(
      id: widget.editRecord?.id,
      bedTime: _bedTime,
      wakeTime: _wakeTime,
      quality: _quality,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
    );

    final provider = context.read<SleepProvider>();
    bool success;

    if (isEditing) {
      success = await provider.updateRecord(record);
    } else {
      success = await provider.addRecord(record);
    }

    setState(() {
      _isSaving = false;
    });

    if (success && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEditing ? 'Kayıt güncellendi!' : 'Uyku kaydı eklendi!'),
          backgroundColor: Colors.green,
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Bir hata oluştu'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
