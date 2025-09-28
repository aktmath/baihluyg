import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/user_service.dart';
import '../services/calorie_calculator.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _targetWeightController = TextEditingController();

  UserModel? _user;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;

  Gender _selectedGender = Gender.male;
  ActivityLevel _selectedActivityLevel = ActivityLevel.moderatelyActive;
  GoalType _selectedGoalType = GoalType.maintainWeight;
  double _weeklyGoal = 0.5;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    try {
      UserService userService =
          Provider.of<UserService>(context, listen: false);
      UserModel? user = await userService.getUserProfile();

      if (user != null) {
        setState(() {
          _user = user;
          _isLoading = false;
        });

        // Populate form fields
        _nameController.text = user.name;
        _ageController.text = user.age.toString();
        _heightController.text = user.height.toString();
        _targetWeightController.text = user.targetWeight.toString();
        _selectedGender = user.gender;
        _selectedActivityLevel = user.activityLevel;
        _selectedGoalType = user.goalType;
        _weeklyGoal = user.weeklyGoal;
      } else {
        setState(() {
          _isLoading = false;
        });
        _showErrorMessage('Profil bilgileri yüklenemedi');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorMessage('Bir hata oluştu: $e');
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      UserService userService =
          Provider.of<UserService>(context, listen: false);

      UserModel updatedUser = _user!.copyWith(
        name: _nameController.text.trim(),
        age: int.parse(_ageController.text),
        height: double.parse(_heightController.text),
        targetWeight: double.parse(_targetWeightController.text),
        gender: _selectedGender,
        activityLevel: _selectedActivityLevel,
        goalType: _selectedGoalType,
        weeklyGoal: _weeklyGoal,
      );

      bool success = await userService.saveUserProfile(updatedUser);

      if (success) {
        await _loadUserProfile(); // Reload to get updated calculations
        setState(() {
          _isEditing = false;
        });
        _showSuccessMessage(AppConstants.successProfileUpdate);
      } else {
        _showErrorMessage('Profil güncellenemedi');
      }
    } catch (e) {
      _showErrorMessage('Bir hata oluştu: $e');
    } finally {
      setState(() {
        _isSaving = false;
      });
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('Profil')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_user == null) {
      return Scaffold(
        appBar: AppBar(title: Text('Profil')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
              SizedBox(height: 16),
              Text('Profil bilgileri yüklenemedi'),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadUserProfile,
                child: Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Profil'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
            )
          else ...[
            IconButton(
              icon: Icon(Icons.close),
              onPressed: () {
                setState(() {
                  _isEditing = false;
                });
                _loadUserProfile(); // Reset form
              },
            ),
            IconButton(
              icon: Icon(Icons.check),
              onPressed: _isSaving ? null : _saveProfile,
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Header
              _buildProfileHeader(),

              SizedBox(height: 24),

              // BMI Card
              _buildBMICard(),

              SizedBox(height: 24),

              // Personal Information
              _buildPersonalInformation(),

              SizedBox(height: 24),

              // Goals Section
              _buildGoalsSection(),

              SizedBox(height: 24),

              // Activity Level
              _buildActivitySection(),

              SizedBox(height: 24),

              // Targets Summary
              _buildTargetsSummary(),

              if (_isEditing) ...[
                SizedBox(height: 32),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    child: _isSaving
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'Profili Güncelle',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],

              SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Row(
          children: [
            // Profile Avatar
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _user!.gender == Gender.male ? Icons.man : Icons.woman,
                size: 40,
                color: Colors.white,
              ),
            ),

            SizedBox(width: 20),

            // User Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isEditing) ...[
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Ad Soyad',
                        isDense: true,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Ad soyad gerekli';
                        }
                        return null;
                      },
                    ),
                  ] else ...[
                    Text(
                      _user!.name,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      _user!.email,
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _user!.goalTypeDisplayName,
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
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

  Widget _buildBMICard() {
    CalorieCalculator calculator = CalorieCalculator();
    double bmi = calculator.calculateBMI(_user!.currentWeight, _user!.height);
    String bmiCategory = calculator.getBMICategory(bmi);

    Color bmiColor = bmi < 18.5
        ? Colors.blue
        : bmi < 25
            ? Colors.green
            : bmi < 30
                ? Colors.orange
                : Colors.red;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, color: AppTheme.primaryColor),
                SizedBox(width: 12),
                Text(
                  'Vücut Kitle İndeksi (BMI)',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),

            SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Text(
                      bmi.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: bmiColor,
                      ),
                    ),
                    Text(
                      'BMI',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      bmiCategory,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: bmiColor,
                      ),
                    ),
                    Text(
                      'Kategori',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Text(
                      '${_user!.currentWeight}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    Text(
                      'Mevcut (kg)',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            SizedBox(height: 16),

            // BMI Scale Visualization
            Container(
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  colors: [
                    Colors.blue, // Underweight
                    Colors.green, // Normal
                    Colors.orange, // Overweight
                    Colors.red, // Obese
                  ],
                  stops: [0.2, 0.5, 0.7, 1.0],
                ),
              ),
            ),

            SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Zayıf', style: TextStyle(fontSize: 10)),
                Text('Normal', style: TextStyle(fontSize: 10)),
                Text('Kilolu', style: TextStyle(fontSize: 10)),
                Text('Obez', style: TextStyle(fontSize: 10)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInformation() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kişisel Bilgiler',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            SizedBox(height: 20),

            // Age
            if (_isEditing) ...[
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Yaş',
                  suffixText: 'yaş',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Yaş gerekli';
                  }
                  int? age = int.tryParse(value);
                  if (age == null ||
                      age < AppConstants.minAge ||
                      age > AppConstants.maxAge) {
                    return 'Geçerli yaş girin';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
            ] else ...[
              _buildInfoRow('Yaş', '${_user!.age} yaş', Icons.cake),
            ],

            // Height
            if (_isEditing) ...[
              TextFormField(
                controller: _heightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Boy',
                  suffixText: 'cm',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Boy gerekli';
                  }
                  double? height = double.tryParse(value);
                  if (height == null ||
                      height < AppConstants.minHeight ||
                      height > AppConstants.maxHeight) {
                    return 'Geçerli boy girin';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
            ] else ...[
              _buildInfoRow('Boy', '${_user!.height} cm', Icons.height),
            ],

            // Current Weight
            _buildInfoRow('Mevcut Kilo', '${_user!.currentWeight} kg',
                Icons.monitor_weight),

            // Target Weight
            if (_isEditing) ...[
              TextFormField(
                controller: _targetWeightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Hedef Kilo',
                  suffixText: 'kg',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Hedef kilo gerekli';
                  }
                  double? weight = double.tryParse(value);
                  if (weight == null ||
                      weight < AppConstants.minWeight ||
                      weight > AppConstants.maxWeight) {
                    return 'Geçerli kilo girin';
                  }
                  return null;
                },
              ),
            ] else ...[
              _buildInfoRow(
                  'Hedef Kilo', '${_user!.targetWeight} kg', Icons.flag),
            ],

            // Gender
            if (_isEditing) ...[
              SizedBox(height: 16),
              Text('Cinsiyet', style: TextStyle(fontWeight: FontWeight.w600)),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<Gender>(
                      title: Text('Erkek'),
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
                      title: Text('Kadın'),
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
            ] else ...[
              _buildInfoRow(
                  'Cinsiyet',
                  _user!.gender == Gender.male ? 'Erkek' : 'Kadın',
                  Icons.person),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGoalsSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hedefler',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(height: 20),
            if (_isEditing) ...[
              // Goal Type Selection
              Text('Hedefiniz', style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(height: 8),

              Column(
                children: [
                  RadioListTile<GoalType>(
                    title: Text('Kilo Vermek'),
                    value: GoalType.loseWeight,
                    groupValue: _selectedGoalType,
                    onChanged: (GoalType? value) {
                      setState(() {
                        _selectedGoalType = value!;
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                  RadioListTile<GoalType>(
                    title: Text('Kilomu Korumak'),
                    value: GoalType.maintainWeight,
                    groupValue: _selectedGoalType,
                    onChanged: (GoalType? value) {
                      setState(() {
                        _selectedGoalType = value!;
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                  RadioListTile<GoalType>(
                    title: Text('Kilo Almak'),
                    value: GoalType.gainWeight,
                    groupValue: _selectedGoalType,
                    onChanged: (GoalType? value) {
                      setState(() {
                        _selectedGoalType = value!;
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),

              if (_selectedGoalType != GoalType.maintainWeight) ...[
                SizedBox(height: 16),
                Text('Haftalık Hedef',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                SizedBox(height: 8),
                Card(
                  color: AppTheme.primaryColor.withOpacity(0.05),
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
                        SizedBox(height: 12),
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
                      ],
                    ),
                  ),
                ),
              ],
            ] else ...[
              _buildInfoRow(
                  'Hedef Türü', _user!.goalTypeDisplayName, Icons.my_location),
              if (_user!.goalType != GoalType.maintainWeight)
                _buildInfoRow('Haftalık Hedef', '${_user!.weeklyGoal} kg/hafta',
                    Icons.timeline),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActivitySection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aktivite Seviyesi',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(height: 20),
            if (_isEditing) ...[
              ...ActivityLevel.values.map((level) {
                return RadioListTile<ActivityLevel>(
                  title: Text(_getActivityLevelName(level)),
                  subtitle: Text(_getActivityLevelDescription(level)),
                  value: level,
                  groupValue: _selectedActivityLevel,
                  onChanged: (ActivityLevel? value) {
                    setState(() {
                      _selectedActivityLevel = value!;
                    });
                  },
                  contentPadding: EdgeInsets.zero,
                );
              }),
            ] else ...[
              _buildInfoRow(
                'Aktivite Seviyesi',
                _user!.activityLevelDisplayName,
                Icons.fitness_center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTargetsSummary() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Günlük Hedefler',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildTargetItem(
                  'Kalori',
                  '${_user!.dailyCalorieTarget}',
                  'kcal',
                  Colors.orange,
                ),
                _buildTargetItem(
                  'Protein',
                  '${_user!.proteinTarget}',
                  'g',
                  Colors.green,
                ),
                _buildTargetItem(
                  'Karb',
                  '${_user!.carbTarget}',
                  'g',
                  Colors.blue,
                ),
                _buildTargetItem(
                  'Yağ',
                  '${_user!.fatTarget}',
                  'g',
                  Colors.purple,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetItem(
      String label, String value, String unit, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          unit,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _getActivityLevelName(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary:
        return 'Az Hareketli';
      case ActivityLevel.lightlyActive:
        return 'Hafif Aktif';
      case ActivityLevel.moderatelyActive:
        return 'Orta Aktif';
      case ActivityLevel.veryActive:
        return 'Çok Aktif';
    }
  }

  String _getActivityLevelDescription(ActivityLevel level) {
    switch (level) {
      case ActivityLevel.sedentary:
        return 'Masa başı iş, az hareket';
      case ActivityLevel.lightlyActive:
        return 'Hafif egzersiz (haftada 1-3 gün)';
      case ActivityLevel.moderatelyActive:
        return 'Orta egzersiz (haftada 3-5 gün)';
      case ActivityLevel.veryActive:
        return 'Yoğun egzersiz (haftada 6-7 gün)';
    }
  }
}
