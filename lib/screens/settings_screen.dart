import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _mealRemindersEnabled = true;
  bool _exerciseRemindersEnabled = true;
  bool _weeklyReportsEnabled = true;
  bool _darkModeEnabled = false;
  bool _analyticsEnabled = true;

  String _selectedLanguage = 'tr';
  String _selectedTheme = 'light';
  String _selectedDateFormat = 'dd/MM/yyyy';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      setState(() {
        _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
        _mealRemindersEnabled = prefs.getBool('meal_reminders_enabled') ?? true;
        _exerciseRemindersEnabled =
            prefs.getBool('exercise_reminders_enabled') ?? true;
        _weeklyReportsEnabled = prefs.getBool('weekly_reports_enabled') ?? true;
        _darkModeEnabled = prefs.getBool('dark_mode_enabled') ?? false;
        _analyticsEnabled = prefs.getBool('analytics_enabled') ?? true;
        _selectedLanguage = prefs.getString('selected_language') ?? 'tr';
        _selectedTheme = prefs.getString('selected_theme') ?? 'light';
        _selectedDateFormat =
            prefs.getString('selected_date_format') ?? 'dd/MM/yyyy';
      });
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is String) {
        await prefs.setString(key, value);
      } else if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      }
    } catch (e) {
      print('Error saving setting: $e');
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Çıkış Yap'),
        content: Text('Hesabınızdan çıkış yapmak istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _logout();
            },
            child: Text(
              'Çıkış Yap',
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    try {
      AuthService authService =
          Provider.of<AuthService>(context, listen: false);
      await authService.signOut();
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    } catch (e) {
      _showErrorMessage('Çıkış yapılırken hata oluştu');
    }
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hesabı Sil'),
        content: Text(
          'Hesabınızı kalıcı olarak silmek istediğinize emin misiniz? Bu işlem geri alınamaz ve tüm verileriniz silinecektir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _showDeleteConfirmationDialog();
            },
            child: Text(
              'Devam Et',
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog() {
    final TextEditingController confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hesap Silme Onayı'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Hesabınızı silmek için "HESABI SIL" yazın:'),
            SizedBox(height: 16),
            TextField(
              controller: confirmController,
              decoration: InputDecoration(
                hintText: 'HESABI SIL',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('İptal'),
          ),
          TextButton(
            onPressed: () async {
              if (confirmController.text == 'HESABI SIL') {
                Navigator.of(context).pop();
                await _deleteAccount();
              } else {
                _showErrorMessage('Doğru metni yazın');
              }
            },
            child: Text(
              'Hesabı Sil',
              style: TextStyle(color: AppTheme.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount() async {
    try {
      AuthService authService =
          Provider.of<AuthService>(context, listen: false);
      AuthResult result = await authService.deleteAccount();

      if (result.success) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/login', (route) => false);
        _showSuccessMessage('Hesap başarıyla silindi');
      } else {
        _showErrorMessage(result.error ?? 'Hesap silinemedi');
      }
    } catch (e) {
      _showErrorMessage('Hesap silinirken hata oluştu');
    }
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: AppConstants.appVersion,
      applicationIcon: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.health_and_safety,
          color: Colors.white,
          size: 32,
        ),
      ),
      children: [
        SizedBox(height: 16),
        Text('Sağlıklı yaşam için beslenme ve kalori takip uygulaması.'),
        SizedBox(height: 8),
        Text(
            'Yapay zeka destekli diyetisyen önerileri ile hedeflerinize ulaşın.'),
        SizedBox(height: 16),
        Text('© 2024 Baihl Team'),
      ],
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
      ),
    );
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ayarlar'),
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          // Notifications Section
          _buildSectionHeader('Bildirimler'),
          _buildNotificationSettings(),

          SizedBox(height: 24),

          // Appearance Section
          _buildSectionHeader('Görünüm'),
          _buildAppearanceSettings(),

          SizedBox(height: 24),

          // Privacy & Data Section
          _buildSectionHeader('Gizlilik ve Veriler'),
          _buildPrivacySettings(),

          SizedBox(height: 24),

          // App Info Section
          _buildSectionHeader('Uygulama Bilgileri'),
          _buildAppInfoSettings(),

          SizedBox(height: 24),

          // Account Section
          _buildSectionHeader('Hesap İşlemleri'),
          _buildAccountSettings(),

          SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
      ),
    );
  }

  Widget _buildNotificationSettings() {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            title: Text('Bildirimler'),
            subtitle: Text('Tüm bildirimleri aç/kapat'),
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() {
                _notificationsEnabled = value;
              });
              _saveSetting('notifications_enabled', value);
            },
            secondary: Icon(Icons.notifications),
          ),
          if (_notificationsEnabled) ...[
            Divider(height: 1),
            SwitchListTile(
              title: Text('Öğün Hatırlatıcıları'),
              subtitle: Text('Yemek zamanlarında hatırlat'),
              value: _mealRemindersEnabled,
              onChanged: (value) {
                setState(() {
                  _mealRemindersEnabled = value;
                });
                _saveSetting('meal_reminders_enabled', value);
              },
              secondary: Icon(Icons.restaurant),
            ),
            Divider(height: 1),
            SwitchListTile(
              title: Text('Egzersiz Hatırlatıcıları'),
              subtitle: Text('Aktivite zamanlarında hatırlat'),
              value: _exerciseRemindersEnabled,
              onChanged: (value) {
                setState(() {
                  _exerciseRemindersEnabled = value;
                });
                _saveSetting('exercise_reminders_enabled', value);
              },
              secondary: Icon(Icons.fitness_center),
            ),
            Divider(height: 1),
            SwitchListTile(
              title: Text('Haftalık Raporlar'),
              subtitle: Text('Haftalık ilerleme raporları gönder'),
              value: _weeklyReportsEnabled,
              onChanged: (value) {
                setState(() {
                  _weeklyReportsEnabled = value;
                });
                _saveSetting('weekly_reports_enabled', value);
              },
              secondary: Icon(Icons.analytics),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAppearanceSettings() {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            title: Text('Karanlık Mod'),
            subtitle: Text('Koyu tema kullan'),
            value: _darkModeEnabled,
            onChanged: (value) {
              setState(() {
                _darkModeEnabled = value;
              });
              _saveSetting('dark_mode_enabled', value);
              _showSuccessMessage(
                  'Tema değişikliği uygulamayı yeniden başlattığınızda aktif olacak');
            },
            secondary: Icon(Icons.dark_mode),
          ),
          Divider(height: 1),
          ListTile(
            title: Text('Dil'),
            subtitle: Text('Türkçe'),
            leading: Icon(Icons.language),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showLanguageDialog();
            },
          ),
          Divider(height: 1),
          ListTile(
            title: Text('Tarih Formatı'),
            subtitle: Text(_selectedDateFormat),
            leading: Icon(Icons.calendar_today),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showDateFormatDialog();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacySettings() {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            title: Text('Kullanım Analitiği'),
            subtitle: Text('Uygulamayı geliştirmek için anonim veriler paylaş'),
            value: _analyticsEnabled,
            onChanged: (value) {
              setState(() {
                _analyticsEnabled = value;
              });
              _saveSetting('analytics_enabled', value);
            },
            secondary: Icon(Icons.analytics),
          ),
          Divider(height: 1),
          ListTile(
            title: Text('Gizlilik Politikası'),
            subtitle: Text('Veri kullanım politikalarımızı görüntüle'),
            leading: Icon(Icons.privacy_tip),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showPrivacyPolicy();
            },
          ),
          Divider(height: 1),
          ListTile(
            title: Text('Kullanım Koşulları'),
            subtitle: Text('Hizmet şartlarımızı görüntüle'),
            leading: Icon(Icons.description),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showTermsOfService();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAppInfoSettings() {
    return Card(
      child: Column(
        children: [
          ListTile(
            title: Text('Uygulama Hakkında'),
            subtitle: Text('Sürüm ${AppConstants.appVersion}'),
            leading: Icon(Icons.info),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: _showAboutDialog,
          ),
          Divider(height: 1),
          ListTile(
            title: Text('Yardım ve Destek'),
            subtitle: Text('SSS ve destek kaynakları'),
            leading: Icon(Icons.help),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showHelpDialog();
            },
          ),
          Divider(height: 1),
          ListTile(
            title: Text('Geri Bildirim Gönder'),
            subtitle: Text('Önerilerinizi bizimle paylaşın'),
            leading: Icon(Icons.feedback),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              _showFeedbackDialog();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSettings() {
    return Card(
      child: Column(
        children: [
          ListTile(
            title: Text('Çıkış Yap'),
            subtitle: Text('Hesabınızdan güvenle çıkış yapın'),
            leading: Icon(Icons.logout, color: AppTheme.warningColor),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: _showLogoutDialog,
          ),
          Divider(height: 1),
          ListTile(
            title: Text(
              'Hesabı Sil',
              style: TextStyle(color: AppTheme.errorColor),
            ),
            subtitle:
                Text('Hesabınızı ve tüm verilerinizi kalıcı olarak silin'),
            leading: Icon(Icons.delete_forever, color: AppTheme.errorColor),
            trailing: Icon(Icons.arrow_forward_ios,
                size: 16, color: AppTheme.errorColor),
            onTap: _showDeleteAccountDialog,
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Dil Seçin'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: Text('Türkçe'),
              value: 'tr',
              groupValue: _selectedLanguage,
              onChanged: (value) {
                setState(() {
                  _selectedLanguage = value!;
                });
                _saveSetting('selected_language', value!);
                Navigator.of(context).pop();
              },
            ),
            RadioListTile<String>(
              title: Text('English'),
              value: 'en',
              groupValue: _selectedLanguage,
              onChanged: (value) {
                setState(() {
                  _selectedLanguage = value!;
                });
                _saveSetting('selected_language', value!);
                Navigator.of(context).pop();
                _showSuccessMessage(
                    'Language changes will take effect after app restart');
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('İptal'),
          ),
        ],
      ),
    );
  }

  void _showDateFormatDialog() {
    List<String> formats = ['dd/MM/yyyy', 'MM/dd/yyyy', 'yyyy-MM-dd'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Tarih Formatı'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: formats.map((format) {
            return RadioListTile<String>(
              title: Text(format),
              value: format,
              groupValue: _selectedDateFormat,
              onChanged: (value) {
                setState(() {
                  _selectedDateFormat = value!;
                });
                _saveSetting('selected_date_format', value!);
                Navigator.of(context).pop();
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('İptal'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Gizlilik Politikası'),
        content: SingleChildScrollView(
          child: Text(
            'Bu uygulama kişisel verilerinizi korur ve gizliliğinize saygı duyar. '
            'Toplanan veriler sadece uygulamanın işlevselliği için kullanılır ve '
            'üçüncü taraflarla paylaşılmaz.\n\n'
            'Daha detaylı bilgi için web sitemizi ziyaret edebilirsiniz.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Kullanım Koşulları'),
        content: SingleChildScrollView(
          child: Text(
            'Bu uygulamayı kullanarak aşağıdaki koşulları kabul etmiş olursunuz:\n\n'
            '• Uygulamayı kişisel kullanım amacıyla kullanacaksınız\n'
            '• Doğru ve güncel bilgiler sağlayacaksınız\n'
            '• Uygulamayı kötüye kullanmayacaksınız\n'
            '• Tıbbi tavsiyeleri için profesyonel destek alacaksınız\n\n'
            'Detaylı koşullar için web sitemizi ziyaret edebilirsiniz.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Yardım'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sık Sorulan Sorular:'),
            SizedBox(height: 16),
            Text('• Nasıl kilo hedefi belirlerim?'),
            Text('• Yiyecek nasıl eklerim?'),
            Text('• AI önerileri nasıl çalışır?'),
            Text('• Verilerim güvende mi?'),
            SizedBox(height: 16),
            Text('Daha fazla yardım için: destek@baihl.com'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog() {
    final TextEditingController feedbackController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Geri Bildirim'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Önerilerinizi bizimle paylaşın:'),
            SizedBox(height: 16),
            TextField(
              controller: feedbackController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Geri bildiriminizi yazın...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Send feedback
              Navigator.of(context).pop();
              _showSuccessMessage('Geri bildiriminiz için teşekkürler!');
            },
            child: Text('Gönder'),
          ),
        ],
      ),
    );
  }
}
