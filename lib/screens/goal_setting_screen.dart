import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/user_service.dart';
import '../services/calorie_calculator.dart';
import '../utils/constants.dart';

class GoalSettingScreen extends StatefulWidget {
  const GoalSettingScreen({Key? key}) : super(key: key);

  @override
  State<GoalSettingScreen> createState() => _GoalSettingScreenState();
}

class _GoalSettingScreenState extends State<GoalSettingScreen> {
  final _formKey = GlobalKey<FormState>();

  String _goalType = 'maintain'; // lose, gain, maintain
  double _weeklyGoal = 0.5; // kg per week
  double _targetWeight = 70;
  int _targetDuration = 12; // weeks
  String _activityLevel = 'moderate';
  bool _isLoading = false;

  final TextEditingController _targetWeightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCurrentUserData();
  }

  Future<void> _loadCurrentUserData() async {
    final userService = Provider.of<UserService>(context, listen: false);
    final user = await userService.getCurrentUser();

    if (user != null && mounted) {
      setState(() {
        _targetWeight = user.currentWeight ?? 70;
        _targetWeightController.text = _targetWeight.toString();
        _activityLevel = user.activityLevel ?? 'moderate';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hedeflerimi Belirle'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryColor.withOpacity(0.1),
                      Colors.white
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.track_changes,
                      size: 48,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Hedeflerinizi belirleyerek size özel beslenme planı oluşturalım',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Hedef Türü
              _buildSectionTitle('Ne yapmak istiyorsun?'),
              const SizedBox(height: 12),
              _buildGoalTypeSelector(),

              const SizedBox(height: 24),

              // Hedef Kilo
              _buildSectionTitle('Hedef Kilom'),
              const SizedBox(height: 12),
              _buildTargetWeightField(),

              const SizedBox(height: 24),

              // Haftalık Hedef (sadece kilo verme/alma için)
              if (_goalType != 'maintain') ...[
                _buildSectionTitle(_goalType == 'lose'
                    ? 'Haftada kaç kilo vermek istiyorum?'
                    : 'Haftada kaç kilo almak istiyorum?'),
                const SizedBox(height: 12),
                _buildWeeklyGoalSlider(),
                const SizedBox(height: 24),
              ],

              // Aktivite Seviyesi
              _buildSectionTitle('Aktivite Seviyem'),
              const SizedBox(height: 12),
              _buildActivityLevelSelector(),

              const SizedBox(height: 24),

              // Hedef Özeti
              _buildGoalSummary(),

              const SizedBox(height: 32),

              // Kaydet Butonu
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveGoals,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Hedefleri Kaydet',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildGoalTypeSelector() {
    return Column(
      children: [
        _buildGoalOption(
          'lose',
          'Kilo Vermek',
          'Sağlıklı şekilde kilo vererek hedef kiloma ulaşmak istiyorum',
          Icons.trending_down,
          Colors.orange,
        ),
        const SizedBox(height: 8),
        _buildGoalOption(
          'maintain',
          'Kilomu Korumak',
          'Mevcut kilomu koruyarak sağlıklı beslenmeyi sürdürmek istiyorum',
          Icons.balance,
          Colors.green,
        ),
        const SizedBox(height: 8),
        _buildGoalOption(
          'gain',
          'Kilo Almak',
          'Sağlıklı şekilde kilo alarak hedef kiloma ulaşmak istiyorum',
          Icons.trending_up,
          Colors.blue,
        ),
      ],
    );
  }

  Widget _buildGoalOption(String value, String title, String description,
      IconData icon, Color color) {
    final isSelected = _goalType == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _goalType = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.grey[50],
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? color : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected) Icon(Icons.check_circle, color: color, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTargetWeightField() {
    return TextFormField(
      controller: _targetWeightController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Hedef Kilo (kg)',
        hintText: 'Örn: 70',
        prefixIcon: const Icon(Icons.monitor_weight),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      validator: (value) {
        if (value?.isEmpty ?? true) {
          return 'Hedef kilo giriniz';
        }
        final weight = double.tryParse(value!);
        if (weight == null || weight < 40 || weight > 200) {
          return 'Geçerli bir kilo giriniz (40-200 kg)';
        }
        return null;
      },
      onChanged: (value) {
        final weight = double.tryParse(value);
        if (weight != null) {
          setState(() {
            _targetWeight = weight;
          });
        }
      },
    );
  }

  Widget _buildWeeklyGoalSlider() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Haftalık Hedef',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Text(
                '${_weeklyGoal.toStringAsFixed(1)} kg',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: _weeklyGoal,
            min: 0.1,
            max: 1.0,
            divisions: 9,
            activeColor: AppTheme.primaryColor,
            onChanged: (value) {
              setState(() {
                _weeklyGoal = value;
              });
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0.1 kg',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              Text('1.0 kg',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _getWeeklyGoalAdvice(),
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityLevelSelector() {
    return Column(
      children: [
        _buildActivityOption(
            'sedentary', 'Az Hareketli', 'Masabaşı iş, çok az egzersiz'),
        const SizedBox(height: 8),
        _buildActivityOption(
            'light', 'Hafif Aktif', 'Haftada 1-3 gün hafif egzersiz'),
        const SizedBox(height: 8),
        _buildActivityOption(
            'moderate', 'Orta Aktif', 'Haftada 3-5 gün orta egzersiz'),
        const SizedBox(height: 8),
        _buildActivityOption(
            'active', 'Çok Aktif', 'Haftada 6-7 gün yoğun egzersiz'),
      ],
    );
  }

  Widget _buildActivityOption(String value, String title, String description) {
    final isSelected = _activityLevel == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _activityLevel = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor.withOpacity(0.1)
              : Colors.grey[50],
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color:
                          isSelected ? AppTheme.primaryColor : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: AppTheme.primaryColor, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalSummary() {
    final currentWeight = 75.0; // Bu gerçek kullanıcı verisinden gelecek
    final weightDifference = (_targetWeight - currentWeight).abs();
    final estimatedWeeks =
        _goalType == 'maintain' ? 0 : (weightDifference / _weeklyGoal).ceil();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryColor.withOpacity(0.1), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.summarize, color: AppTheme.primaryColor),
              const SizedBox(width: 8),
              const Text(
                'Hedef Özeti',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSummaryRow('Hedef Türü:', _getGoalTypeText()),
          _buildSummaryRow(
              'Hedef Kilo:', '${_targetWeight.toStringAsFixed(1)} kg'),
          if (_goalType != 'maintain') ...[
            _buildSummaryRow(
                'Haftalık Hedef:', '${_weeklyGoal.toStringAsFixed(1)} kg'),
            _buildSummaryRow('Tahmini Süre:', '$estimatedWeeks hafta'),
          ],
          _buildSummaryRow('Aktivite Seviyesi:', _getActivityLevelText()),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  String _getGoalTypeText() {
    switch (_goalType) {
      case 'lose':
        return 'Kilo Vermek';
      case 'gain':
        return 'Kilo Almak';
      case 'maintain':
        return 'Kilomu Korumak';
      default:
        return '';
    }
  }

  String _getActivityLevelText() {
    switch (_activityLevel) {
      case 'sedentary':
        return 'Az Hareketli';
      case 'light':
        return 'Hafif Aktif';
      case 'moderate':
        return 'Orta Aktif';
      case 'active':
        return 'Çok Aktif';
      default:
        return '';
    }
  }

  String _getWeeklyGoalAdvice() {
    if (_weeklyGoal <= 0.3) {
      return '✓ Çok sağlıklı bir hedef! Yavaş ama kalıcı sonuçlar alacaksınız.';
    } else if (_weeklyGoal <= 0.7) {
      return '✓ İyi bir hedef! Sağlıklı kilo ${_goalType == 'lose' ? 'kaybı' : 'alımı'} için ideal.';
    } else {
      return '⚠ Biraz hızlı olabilir. Diyetisyen desteği almanızı öneririz.';
    }
  }

  Future<void> _saveGoals() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final userService = Provider.of<UserService>(context, listen: false);

      // Günlük kalori ihtiyacını hesapla
      final user = await userService.getCurrentUser();
      if (user != null) {
        final dailyCalories = CalorieCalculator.calculateDailyCalories(
          age: user.age ?? 25,
          gender: user.gender ?? 'M',
          height: user.height ?? 170,
          weight: user.currentWeight ?? 70,
          activityLevel: _activityLevel,
          goal: _goalType,
          weeklyGoalKg: _weeklyGoal,
        );

        // Kullanıcı hedeflerini güncelle
        await userService.updateUserGoals({
          'goalType': _goalType,
          'targetWeight': _targetWeight,
          'weeklyGoal': _weeklyGoal,
          'activityLevel': _activityLevel,
          'dailyCalories': dailyCalories,
          'updatedAt': DateTime.now().toIso8601String(),
        });

        // Başarı mesajı ve ana ekrana dönüş
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 8),
                  const Text('Hedefleriniz başarıyla kaydedildi!'),
                ],
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );

          // Ana ekrana git
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/home',
            (route) => false,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Text('Hata: ${e.toString()}'),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _targetWeightController.dispose();
    super.dispose();
  }
}
