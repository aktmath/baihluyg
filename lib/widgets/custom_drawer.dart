import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

class CustomDrawer extends StatefulWidget {
  @override
  _CustomDrawerState createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      UserService userService =
          Provider.of<UserService>(context, listen: false);
      UserModel? user = await userService.getUserProfile();
      if (mounted) {
        setState(() {
          _user = user;
        });
      }
    } catch (e) {
      print('Error loading user data in drawer: $e');
    }
  }

  void _navigateTo(String routeName) {
    Navigator.of(context).pop(); // Close drawer
    Navigator.of(context).pushNamed(routeName);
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Çıkış yapılırken hata oluştu'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.secondaryColor,
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Image
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: AppTheme.primaryColor,
                      ),
                    ),

                    SizedBox(height: 16),

                    // User Name
                    Text(
                      _user?.name ?? 'Kullanıcı',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 4),

                    // User Goal
                    if (_user != null) ...[
                      Text(
                        _user!.goalTypeDisplayName,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 8),

                      // BMI Badge
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'BMI: ${_user!.bmi.toStringAsFixed(1)} (${_user!.bmiCategory})',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildMenuItem(
                  icon: Icons.home_outlined,
                  title: 'Ana Sayfa',
                  onTap: () => _navigateTo('/home'),
                  isSelected: true,
                ),
                _buildMenuItem(
                  icon: Icons.person_outline,
                  title: 'Profil',
                  onTap: () => _navigateTo('/profile'),
                ),
                _buildMenuItem(
                  icon: Icons.monitor_weight_outlined,
                  title: 'Kilo Takibi',
                  onTap: () => _navigateTo('/weight_tracking'),
                ),
                _buildMenuItem(
                  icon: Icons.flag_outlined,
                  title: 'Hedefler',
                  onTap: () => _navigateTo('/goal_setting'),
                ),
                _buildMenuItem(
                  icon: Icons.analytics_outlined,
                  title: 'İstatistikler',
                  onTap: () {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('İstatistikler özelliği yakında eklenecek')),
                    );
                  },
                ),
                _buildMenuItem(
                  icon: Icons.restaurant_menu_outlined,
                  title: 'Yiyecek Veritabanı',
                  onTap: () {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text('Yiyecek veritabanı yakında eklenecek')),
                    );
                  },
                ),
                Divider(height: 32),
                _buildMenuItem(
                  icon: Icons.settings_outlined,
                  title: 'Ayarlar',
                  onTap: () => _navigateTo('/settings'),
                ),
                _buildMenuItem(
                  icon: Icons.help_outline,
                  title: 'Yardım',
                  onTap: () {
                    Navigator.of(context).pop();
                    _showHelpDialog();
                  },
                ),
                _buildMenuItem(
                  icon: Icons.info_outline,
                  title: 'Hakkında',
                  onTap: () {
                    Navigator.of(context).pop();
                    _showAboutDialog();
                  },
                ),
              ],
            ),
          ),

          // Logout Button
          Padding(
            padding: EdgeInsets.all(16),
            child: ListTile(
              leading: Icon(
                Icons.logout,
                color: AppTheme.errorColor,
              ),
              title: Text(
                'Çıkış Yap',
                style: TextStyle(
                  color: AppTheme.errorColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: _showLogoutDialog,
              contentPadding: EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),

          // App Version
          Container(
            padding: EdgeInsets.all(16),
            child: Text(
              'Sürüm ${AppConstants.appVersion}',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? AppTheme.primaryColor : AppTheme.textPrimary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedTileColor: AppTheme.primaryColor.withOpacity(0.1),
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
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
            Text('Uygulama Nasıl Kullanılır?'),
            SizedBox(height: 16),
            Text('• Ana sayfada günlük beslenmenizi takip edin'),
            Text('• Öğünlere yiyecek ekleyin'),
            Text('• Egzersizlerinizi kaydedin'),
            Text('• Günü tamamlayarak AI yorumu alın'),
            Text('• Kilo takibi ile hedeflerinizi izleyin'),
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
}
