import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/user_service.dart';
import '../services/daily_log_service.dart';
import '../models/user_model.dart';
import '../models/daily_log_model.dart';
import '../models/food_model.dart'; // ✅ GERİ EKLENDİ
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/custom_drawer.dart';
import '../widgets/calorie_progress_bar.dart';
import '../widgets/macro_chart.dart';
import '../widgets/meal_card.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  UserModel? _user;
  DailyLog? _dailyLog;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      UserService userService =
          Provider.of<UserService>(context, listen: false);
      DailyLogService dailyLogService =
          Provider.of<DailyLogService>(context, listen: false);

      UserModel? user = await userService.getUserProfile();
      DailyLog? todaysLog = await dailyLogService.getDailyLog(DateTime.now());

      if (user != null) {
        setState(() {
          _user = user;
          _dailyLog = todaysLog ??
              DailyLog.empty(userId: user.id, date: DateTime.now());
          _isLoading = false;
        });
      } else {
        // If no profile found, redirect to profile setup
        Navigator.of(context).pushReplacementNamed('/user_info');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showErrorMessage('Kullanıcı bilgileri yüklenemedi: $e');
    }
  }

  Future<void> _refreshData() async {
    await _loadUserData();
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

  void _completeDay() {
    if (_dailyLog == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Günü Tamamla'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bugünkü beslenme özeti:'),
            SizedBox(height: 16),
            Text('• Tüketilen: ${_dailyLog!.totalCalories} kcal'),
            Text('• Hedef: ${_user?.dailyCalorieTarget ?? 0} kcal'),
            Text('• Egzersiz: -${_dailyLog!.exerciseCalories} kcal'),
            Text(
                '• Kalan: ${(_user?.dailyCalorieTarget ?? 0) - _dailyLog!.totalCalories + _dailyLog!.exerciseCalories} kcal'),
            SizedBox(height: 16),
            Text('AI diyetisyen yorumu ve kilo tahmini için günü tamamlayın.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _navigateToSummary();
            },
            child: Text('Tamamla'),
          ),
        ],
      ),
    );
  }

  void _navigateToSummary() {
    if (_dailyLog == null) return;

    Navigator.of(context).pushNamed(
      '/day_summary',
      arguments: {
        'consumedCalories': _dailyLog!.totalCalories,
        'exerciseCalories': _dailyLog!.exerciseCalories,
        'consumedProtein': _dailyLog!.totalProtein,
        'consumedCarbs': _dailyLog!.totalCarbs,
        'consumedFat': _dailyLog!.totalFat,
      },
    );
  }

  Future<void> _addFood(String mealType) async {
    final result = await Navigator.of(context).pushNamed(
      '/food_search',
      arguments: {
        'mealType': mealType,
        'mealTitle': _getMealTitle(mealType),
      },
    );

    if (result != null && result is Map<String, dynamic>) {
      // Food was added, refresh the data
      await _refreshData();
      _showSuccessMessage('Yiyecek başarıyla eklendi');
    }
  }

  String _getMealTitle(String mealType) {
    switch (mealType) {
      case 'breakfast':
        return AppStrings.breakfast;
      case 'lunch':
        return AppStrings.lunch;
      case 'dinner':
        return AppStrings.dinner;
      case 'snacks':
        return AppStrings.snacks;
      default:
        return 'Öğün';
    }
  }

  Future<void> _addExercise() async {
    final result = await Navigator.of(context).pushNamed(
      '/exercise',
      arguments: {
        'selectedDate': DateTime.now(),
      },
    );

    if (result != null) {
      // Exercise was added, refresh the data
      await _refreshData();
      _showSuccessMessage('Egzersiz başarıyla eklendi');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppTheme.primaryColor),
              SizedBox(height: 16),
              Text('Veriler yükleniyor...'),
            ],
          ),
        ),
      );
    }

    if (_user == null || _dailyLog == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
              SizedBox(height: 16),
              Text('Veriler yüklenemedi'),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadUserData,
                child: Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
      );
    }

    int targetCalories = _user!.dailyCalorieTarget;
    int remainingCalories =
        targetCalories - _dailyLog!.totalCalories + _dailyLog!.exerciseCalories;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text('${_getTodayString()} Günlüğü'),
        leading: IconButton(
          icon: Icon(Icons.menu),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () => _addFood('snacks'), // Quick add to snacks
          ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _refreshData,
          ),
        ],
      ),
      drawer: CustomDrawer(),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Calorie Progress Section
              CalorieProgressBar(
                targetCalories: targetCalories,
                consumedCalories: _dailyLog!.totalCalories,
                exerciseCalories: _dailyLog!.exerciseCalories,
                remainingCalories: remainingCalories,
              ),

              SizedBox(height: 24),

              // Macro Chart
              MacroChart(
                targetProtein: _user!.proteinTarget.toDouble(),
                targetCarbs: _user!.carbTarget.toDouble(),
                targetFat: _user!.fatTarget.toDouble(),
                consumedProtein: _dailyLog!.totalProtein,
                consumedCarbs: _dailyLog!.totalCarbs,
                consumedFat: _dailyLog!.totalFat,
              ),

              SizedBox(height: 24),

              // Meals Section
              Text(
                AppStrings.todaysDiary,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),

              SizedBox(height: 16),

              // Breakfast
              MealCard(
                mealType: 'breakfast',
                mealTitle: AppStrings.breakfast,
                mealIcon: Icons.wb_sunny_outlined,
                foods: _getMealFoods('breakfast'),
                onAddFood: () => _addFood('breakfast'),
              ),

              SizedBox(height: 16),

              // Lunch
              MealCard(
                mealType: 'lunch',
                mealTitle: AppStrings.lunch,
                mealIcon: Icons.wb_sunny,
                foods: _getMealFoods('lunch'),
                onAddFood: () => _addFood('lunch'),
              ),

              SizedBox(height: 16),

              // Dinner
              MealCard(
                mealType: 'dinner',
                mealTitle: AppStrings.dinner,
                mealIcon: Icons.nightlight_round,
                foods: _getMealFoods('dinner'),
                onAddFood: () => _addFood('dinner'),
              ),

              SizedBox(height: 16),

              // Snacks
              MealCard(
                mealType: 'snacks',
                mealTitle: AppStrings.snacks,
                mealIcon: Icons.cookie_outlined,
                foods: _getMealFoods('snacks'),
                onAddFood: () => _addFood('snacks'),
              ),

              SizedBox(height: 16),

              // Exercise Section
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.fitness_center,
                              color: AppTheme.primaryColor),
                          SizedBox(width: 12),
                          Text(
                            AppStrings.exercise,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          Spacer(),
                          Text(
                            '- ${_dailyLog!.exerciseCalories} kcal',
                            style: TextStyle(
                              color: AppTheme.successColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      if (_dailyLog!.exercises.isNotEmpty) ...[
                        SizedBox(height: 12),
                        ..._dailyLog!.exercises.map((exercise) => Padding(
                              padding: EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Icon(Icons.circle,
                                      size: 8, color: AppTheme.primaryColor),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      '${exercise.name} (${exercise.duration} dk)',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ),
                                  Text(
                                    '${exercise.caloriesBurned} kcal',
                                    style: TextStyle(
                                      color: AppTheme.successColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            )),
                        SizedBox(height: 12),
                      ],
                      OutlinedButton.icon(
                        onPressed: _addExercise,
                        icon: Icon(Icons.add),
                        label: Text('Egzersiz Ekle'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size(double.infinity, 48),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 24),

              // Complete Day Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _completeDay,
                  icon: Icon(Icons.check_circle_outline),
                  label: Text(
                    AppStrings.completeDay,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ FoodItem artık daily_log_model.dart'dan geliyor
  List<FoodItem> _getMealFoods(String mealType) {
    if (_dailyLog == null) return [];

    try {
      Meal? meal = _dailyLog!.meals.firstWhere(
        (meal) => meal.name.toLowerCase() == mealType.toLowerCase(),
      );
      return meal.foods;
    } catch (e) {
      return [];
    }
  }

  String _getTodayString() {
    DateTime now = DateTime.now();
    List<String> days = [
      'Pazar',
      'Pazartesi',
      'Salı',
      'Çarşamba',
      'Perşembe',
      'Cuma',
      'Cumartesi'
    ];
    List<String> months = [
      '',
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık'
    ];

    return '${now.day} ${months[now.month]}';
  }
}
