import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/user_service.dart';
import '../services/calorie_calculator.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

class UserInfoScreen extends StatefulWidget {
  @override
  _UserInfoScreenState createState() => _UserInfoScreenState();
}

class _UserInfoScreenState extends State<UserInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _targetWeightController = TextEditingController();

  Gender _selectedGender = Gender.male;
  ActivityLevel _selectedActivityLevel = ActivityLevel.moderatelyActive;
  GoalType _selectedGoalType = GoalType.maintainWeight;
  double _weeklyGoal = 0.5;

  bool _isLoading = false;
  int _currentStep = 0;

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      UserService userService =
          Provider.of<UserService>(context, listen: false);

      // Create user model with entered data
      UserModel user = UserModel(
        id: '', // Will be set by service
        name: '', // Will be fetched from auth
        email: '', // Will be fetched from auth
        age: int.parse(_ageController.text),
        gender: _selectedGender,
        height: double.parse(_heightController.text),
        currentWeight: double.parse(_weightController.text),
        targetWeight: double.parse(_targetWeightController.text),
        activityLevel: _selectedActivityLevel,
        weeklyGoal: _weeklyGoal,
        goalType: _selectedGoalType,
        dailyCalorieTarget: 2000, // Will be calculated by service
        proteinTarget: 150, // Will be calculated by service
        carbTarget: 225, // Will be calculated by service
        fatTarget: 67, // Will be calculated by service
        profileCompleted: true,
        createdAt: DateTime.now(),
      );

      bool success = await userService.saveUserProfile(user);

      if (success) {
        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/home');
          _showSuccessMessage(AppConstants.successProfileUpdate);
        }
      } else {
        if (mounted) {
          _showErrorMessage('Profil kaydedilemedi. Lütfen tekrar deneyin.');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorMessage(AppConstants.errorGeneric);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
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

  void _nextStep() {
    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    } else {
      _saveProfile();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return _ageController.text.isNotEmpty &&
            _heightController.text.isNotEmpty &&
            _weightController.text.isNotEmpty;
      case 1:
        return _targetWeightController.text.isNotEmpty;
      case 2:
        return true;
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.profileSetup),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: () {
              // Skip profile setup (not recommended)
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Profil Kurulumunu Atla'),
                  content: Text(
                      'Profil bilgilerini daha sonra girebilirsiniz. Ana sayfaya geçmek istiyorsunuz?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('İptal'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pushReplacementNamed('/home');
                      },
                      child: Text('Atla'),
                    ),
                  ],
                ),
              );
            },
            icon: Icon(Icons.skip_next),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Progress Indicator
            Container(
              padding: EdgeInsets.all(16),
              child: Row(
                children: List.generate(3, (index) {
                  return Expanded(
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 2),
                      height: 4,
                      decoration: BoxDecoration(
                        color: index <= _currentStep
                            ? AppTheme.primaryColor
                            : AppTheme.textHint,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),

            // Step Content
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(24),
                child: _buildCurrentStep(),
              ),
            ),

            // Navigation Buttons
            Container(
              padding: EdgeInsets.all(24),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousStep,
                        child: Text('Geri'),
                      ),
                    ),
                  if (_currentStep > 0) SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed:
                          _canProceed() && !_isLoading ? _nextStep : null,
                      child: _isLoading
                          ? CircularProgressIndicator(color: Colors.white)
                          : Text(_currentStep == 2 ? 'Tamamla' : 'Devam Et'),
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

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildBasicInfoStep();
      case 1:
        return _buildGoalStep();
      case 2:
        return _buildActivityStep();
      default:
        return _buildBasicInfoStep();
    }
  }

  Widget _buildBasicInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Temel Bilgiler',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
        ),
        SizedBox(height: 8),
        Text(
          'Size özel kalori hesaplaması yapabilmek için temel bilgilerinizi girmeniz gerekiyor',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
        ),
        SizedBox(height: 32),

        // Age Field
        TextFormField(
          controller: _ageController,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: AppStrings.age,
            prefixIcon: Icon(Icons.cake_outlined),
            suffixText: 'yaş',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Yaşınızı girin';
            }
            int? age = int.tryParse(value);
            if (age == null ||
                age < AppConstants.minAge ||
                age > AppConstants.maxAge) {
              return 'Geçerli bir yaş girin (${AppConstants.minAge}-${AppConstants.maxAge})';
            }
            return null;
          },
        ),

        SizedBox(height: 20),

        // Height Field
        TextFormField(
          controller: _heightController,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: AppStrings.height,
            prefixIcon: Icon(Icons.height_outlined),
            suffixText: 'cm',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Boyunuzu girin';
            }
            double? height = double.tryParse(value);
            if (height == null ||
                height < AppConstants.minHeight ||
                height > AppConstants.maxHeight) {
              return 'Geçerli bir boy girin (${AppConstants.minHeight}-${AppConstants.maxHeight} cm)';
            }
            return null;
          },
        ),

        SizedBox(height: 20),

        // Weight Field
        TextFormField(
          controller: _weightController,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: AppStrings.weight,
            prefixIcon: Icon(Icons.monitor_weight_outlined),
            suffixText: 'kg',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Mevcut kilonuzu girin';
            }
            double? weight = double.tryParse(value);
            if (weight == null ||
                weight < AppConstants.minWeight ||
                weight > AppConstants.maxWeight) {
              return 'Geçerli bir kilo girin (${AppConstants.minWeight}-${AppConstants.maxWeight} kg)';
            }
            return null;
          },
        ),

        SizedBox(height: 24),

        // Gender Selection
        Text(
          AppStrings.gender,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: RadioListTile<Gender>(
                title: Text(AppStrings.male),
                value: Gender.male,
                groupValue: _selectedGender,
                onChanged: (Gender? value) {
                  setState(() {
                    _selectedGender = value!;
                  });
                },
                contentPadding: EdgeInsets.zero,
              ),
            ),
            Expanded(
              child: RadioListTile<Gender>(
                title: Text(AppStrings.female),
                value: Gender.female,
                groupValue: _selectedGender,
                onChanged: (Gender? value) {
                  setState(() {
                    _selectedGender = value!;
                  });
                },
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGoalStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hedefleriniz',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
        ),
        SizedBox(height: 8),
        Text(
          'Hedef kilonuzu ve hangi hızda bu hedefe ulaşmak istediğinizi belirleyin',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
        ),
        SizedBox(height: 32),

        // Target Weight Field
        TextFormField(
          controller: _targetWeightController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Hedef Kilo',
            prefixIcon: Icon(Icons.flag_outlined),
            suffixText: 'kg',
            helperText: 'Ulaşmak istediğiniz kilo',
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Hedef kilonuzu girin';
            }
            double? targetWeight = double.tryParse(value);
            if (targetWeight == null ||
                targetWeight < AppConstants.minWeight ||
                targetWeight > AppConstants.maxWeight) {
              return 'Geçerli bir hedef kilo girin';
            }
            return null;
          },
        ),

        SizedBox(height: 24),

        // Goal Type Selection
        Text(
          'Hedefiniz',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        SizedBox(height: 12),
        Column(
          children: [
            RadioListTile<GoalType>(
              title: Text(AppStrings.loseWeight),
              subtitle: Text('Kilo vermek istiyorum'),
              value: GoalType.loseWeight,
              groupValue: _selectedGoalType,
              onChanged: (GoalType? value) {
                setState(() {
                  _selectedGoalType = value!;
                });
              },
            ),
            RadioListTile<GoalType>(
              title: Text(AppStrings.maintainWeight),
              subtitle: Text('Mevcut kilomu korumak istiyorum'),
              value: GoalType.maintainWeight,
              groupValue: _selectedGoalType,
              onChanged: (GoalType? value) {
                setState(() {
                  _selectedGoalType = value!;
                });
              },
            ),
            RadioListTile<GoalType>(
              title: Text(AppStrings.gainWeight),
              subtitle: Text('Kilo almak istiyorum'),
              value: GoalType.gainWeight,
              groupValue: _selectedGoalType,
              onChanged: (GoalType? value) {
                setState(() {
                  _selectedGoalType = value!;
                });
              },
            ),
          ],
        ),

        if (_selectedGoalType != GoalType.maintainWeight) ...[
          SizedBox(height: 24),
          Text(
            'Haftalık Hedef',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: 12),
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${_weeklyGoal.toStringAsFixed(1)} kg/hafta'),
                      Text(
                        _selectedGoalType == GoalType.loseWeight
                            ? 'Kilo Verme'
                            : 'Kilo Alma',
                        style: TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Slider(
                    value: _weeklyGoal,
                    min: 0.1,
                    max: 1.0,
                    divisions: 9,
                    label: '${_weeklyGoal.toStringAsFixed(1)} kg',
                    onChanged: (double value) {
                      setState(() {
                        _weeklyGoal = value;
                      });
                    },
                  ),
                  Text(
                    'Sağlıklı kilo değişimi hızı: 0.5-1.0 kg/hafta',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActivityStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Aktivite Seviyesi',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.bold,
              ),
        ),
        SizedBox(height: 8),
        Text(
          'Günlük aktivite seviyenizi seçin. Bu bilgi kalori ihtiyacınızı doğru hesaplamak için kullanılacak.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
              ),
        ),
        SizedBox(height: 32),

        // Activity Level Selection
        Column(
          children: [
            _buildActivityCard(
              ActivityLevel.sedentary,
              AppStrings.sedentary,
              'Masa başı iş, az hareket',
              Icons.chair_outlined,
            ),
            SizedBox(height: 12),
            _buildActivityCard(
              ActivityLevel.lightlyActive,
              AppStrings.lightlyActive,
              'Hafif egzersiz (haftada 1-3 gün)',
              Icons.directions_walk_outlined,
            ),
            SizedBox(height: 12),
            _buildActivityCard(
              ActivityLevel.moderatelyActive,
              AppStrings.moderatelyActive,
              'Orta egzersiz (haftada 3-5 gün)',
              Icons.directions_run_outlined,
            ),
            SizedBox(height: 12),
            _buildActivityCard(
              ActivityLevel.veryActive,
              AppStrings.veryActive,
              'Yoğun egzersiz (haftada 6-7 gün)',
              Icons.fitness_center_outlined,
            ),
          ],
        ),

        SizedBox(height: 32),

        // BMI Preview
        if (_weightController.text.isNotEmpty &&
            _heightController.text.isNotEmpty) ...[
          Card(
            color: AppTheme.primaryColor.withOpacity(0.1),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'BMI Önizleme',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 8),
                  _buildBMIPreview(),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActivityCard(
      ActivityLevel level, String title, String description, IconData icon) {
    bool isSelected = _selectedActivityLevel == level;

    return Card(
      color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : null,
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedActivityLevel = level;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Radio<ActivityLevel>(
                value: level,
                groupValue: _selectedActivityLevel,
                onChanged: (ActivityLevel? value) {
                  setState(() {
                    _selectedActivityLevel = value!;
                  });
                },
              ),
              Icon(
                icon,
                color:
                    isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
                size: 32,
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isSelected ? AppTheme.primaryColor : null,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBMIPreview() {
    double weight = double.tryParse(_weightController.text) ?? 0;
    double height = double.tryParse(_heightController.text) ?? 0;

    if (weight <= 0 || height <= 0) return SizedBox();

    CalorieCalculator calculator = CalorieCalculator();
    double bmi = calculator.calculateBMI(weight, height);
    String category = calculator.getBMICategory(bmi);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        Column(
          children: [
            Text(
              bmi.toStringAsFixed(1),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            Text('BMI'),
          ],
        ),
        Column(
          children: [
            Text(
              category,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryColor,
              ),
            ),
            Text('Kategori'),
          ],
        ),
      ],
    );
  }
}
