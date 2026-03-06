import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../models/user_profile.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editProfile(context),
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, child) {
          final user = auth.currentUser;
          
          if (user == null) {
            return const Center(
              child: Text('Kullanıcı bilgisi bulunamadı'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Profil avatarı
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user.email,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 24),

                // Kişisel bilgiler
                _buildSectionCard(
                  context,
                  title: 'Kişisel Bilgiler',
                  icon: Icons.person,
                  children: [
                    _buildInfoRow('Yaş', user.age?.toString() ?? 'Belirlenmedi'),
                    _buildInfoRow('Cinsiyet', _getGenderText(user.gender)),
                    _buildInfoRow(
                      'Kayıt Tarihi',
                      DateFormat('d MMMM yyyy', 'tr_TR').format(user.createdAt),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Uyku hedefleri
                _buildSectionCard(
                  context,
                  title: 'Uyku Hedefleri',
                  icon: Icons.bedtime,
                  children: [
                    _buildInfoRow(
                      'Hedef Uyku Süresi',
                      user.targetSleepHours != null
                          ? '${user.targetSleepHours} saat'
                          : 'Belirlenmedi',
                    ),
                    _buildInfoRow('Hedef Yatış Saati', user.formattedTargetBedtime),
                    _buildInfoRow('Hedef Kalkış Saati', user.formattedTargetWakeTime),
                    _buildInfoRow('Önerilen Uyku', user.recommendedSleepHours),
                  ],
                ),
                const SizedBox(height: 16),

                // Hesap işlemleri
                _buildSectionCard(
                  context,
                  title: 'Hesap',
                  icon: Icons.settings,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: const Text('Şifre Değiştir'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _changePassword(context),
                    ),
                    ListTile(
                      leading: const Icon(Icons.logout, color: Colors.orange),
                      title: const Text('Çıkış Yap'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _logout(context),
                    ),
                    ListTile(
                      leading: const Icon(Icons.delete_forever, color: Colors.red),
                      title: const Text(
                        'Hesabı Sil',
                        style: TextStyle(color: Colors.red),
                      ),
                      trailing: const Icon(Icons.chevron_right, color: Colors.red),
                      onTap: () => _deleteAccount(context),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  String _getGenderText(String? gender) {
    switch (gender) {
      case 'male':
        return 'Erkek';
      case 'female':
        return 'Kadın';
      case 'other':
        return 'Diğer';
      default:
        return 'Belirlenmedi';
    }
  }

  void _editProfile(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _EditProfileSheet(user: user),
    );
  }

  void _changePassword(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _ChangePasswordDialog(),
    );
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Çıkış Yap'),
        content: const Text('Çıkış yapmak istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );
  }

  void _deleteAccount(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hesabı Sil'),
        content: const Text(
          'Hesabınızı silmek istediğinizden emin misiniz? '
          'Bu işlem geri alınamaz ve tüm verileriniz silinir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final success = await context.read<AuthProvider>().deleteAccount();
              if (success && context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Hesabı Sil'),
          ),
        ],
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  final UserProfile user;

  const _EditProfileSheet({required this.user});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late TextEditingController _nameController;
  late int _targetSleepHours;
  late TimeOfDay _targetBedtime;
  late TimeOfDay _targetWakeTime;
  DateTime? _birthDate;
  String? _gender;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _targetSleepHours = widget.user.targetSleepHours ?? 8;
    _targetBedtime = TimeOfDay(
      hour: widget.user.targetBedtimeHour ?? 23,
      minute: widget.user.targetBedtimeMinute ?? 0,
    );
    _targetWakeTime = TimeOfDay(
      hour: widget.user.targetWakeHour ?? 7,
      minute: widget.user.targetWakeMinute ?? 0,
    );
    _birthDate = widget.user.birthDate;
    _gender = widget.user.gender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Profili Düzenle',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Ad
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Ad Soyad',
                    prefixIcon: const Icon(Icons.person_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Doğum tarihi
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.cake_outlined),
                  title: const Text('Doğum Tarihi'),
                  subtitle: Text(
                    _birthDate != null
                        ? DateFormat('d MMMM yyyy', 'tr_TR').format(_birthDate!)
                        : 'Belirlenmedi',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _selectBirthDate,
                ),
                const Divider(),

                // Cinsiyet
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.wc_outlined),
                  title: const Text('Cinsiyet'),
                  subtitle: Text(_getGenderText(_gender)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _selectGender,
                ),
                const Divider(),

                const SizedBox(height: 16),
                Text(
                  'Uyku Hedefleri',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Hedef uyku süresi
                Row(
                  children: [
                    const Icon(Icons.access_time, color: Colors.grey),
                    const SizedBox(width: 16),
                    const Text('Hedef Uyku Süresi:'),
                    const Spacer(),
                    DropdownButton<int>(
                      value: _targetSleepHours,
                      items: List.generate(8, (i) => i + 5)
                          .map((h) => DropdownMenuItem(
                                value: h,
                                child: Text('$h saat'),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _targetSleepHours = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Hedef yatış saati
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.bedtime_outlined),
                  title: const Text('Hedef Yatış Saati'),
                  subtitle: Text(_targetBedtime.format(context)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _targetBedtime,
                    );
                    if (time != null) {
                      setState(() {
                        _targetBedtime = time;
                      });
                    }
                  },
                ),

                // Hedef kalkış saati
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.wb_sunny_outlined),
                  title: const Text('Hedef Kalkış Saati'),
                  subtitle: Text(_targetWakeTime.format(context)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _targetWakeTime,
                    );
                    if (time != null) {
                      setState(() {
                        _targetWakeTime = time;
                      });
                    }
                  },
                ),

                const SizedBox(height: 32),

                FilledButton(
                  onPressed: _saveProfile,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Kaydet'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _selectBirthDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(1990),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() {
        _birthDate = date;
      });
    }
  }

  void _selectGender() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.male),
            title: const Text('Erkek'),
            onTap: () {
              setState(() {
                _gender = 'male';
              });
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.female),
            title: const Text('Kadın'),
            onTap: () {
              setState(() {
                _gender = 'female';
              });
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.transgender),
            title: const Text('Diğer'),
            onTap: () {
              setState(() {
                _gender = 'other';
              });
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  String _getGenderText(String? gender) {
    switch (gender) {
      case 'male':
        return 'Erkek';
      case 'female':
        return 'Kadın';
      case 'other':
        return 'Diğer';
      default:
        return 'Belirlenmedi';
    }
  }

  Future<void> _saveProfile() async {
    final updatedUser = widget.user.copyWith(
      name: _nameController.text.trim(),
      targetSleepHours: _targetSleepHours,
      targetBedtimeHour: _targetBedtime.hour,
      targetBedtimeMinute: _targetBedtime.minute,
      targetWakeHour: _targetWakeTime.hour,
      targetWakeMinute: _targetWakeTime.minute,
      birthDate: _birthDate,
      gender: _gender,
    );

    final success = await context.read<AuthProvider>().updateProfile(updatedUser);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Profil güncellendi!' : 'Hata oluştu'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Şifre Değiştir'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _currentPasswordController,
              obscureText: _obscureCurrent,
              decoration: InputDecoration(
                labelText: 'Mevcut Şifre',
                suffixIcon: IconButton(
                  icon: Icon(_obscureCurrent
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined),
                  onPressed: () {
                    setState(() {
                      _obscureCurrent = !_obscureCurrent;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _newPasswordController,
              obscureText: _obscureNew,
              decoration: InputDecoration(
                labelText: 'Yeni Şifre',
                suffixIcon: IconButton(
                  icon: Icon(_obscureNew
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined),
                  onPressed: () {
                    setState(() {
                      _obscureNew = !_obscureNew;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Yeni Şifre (Tekrar)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('İptal'),
        ),
        FilledButton(
          onPressed: _changePassword,
          child: const Text('Değiştir'),
        ),
      ],
    );
  }

  Future<void> _changePassword() async {
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Şifreler eşleşmiyor'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final success = await context.read<AuthProvider>().changePassword(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
    );

    if (mounted) {
      Navigator.pop(context);
      final auth = context.read<AuthProvider>();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Şifre değiştirildi!' : auth.error ?? 'Hata oluştu'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }
}
