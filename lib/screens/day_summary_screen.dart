import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/ai_service.dart';
import '../services/user_service.dart';
import '../models/user_model.dart';
import '../models/ai_suggestion_model.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/ai_suggestion_card.dart';

class DaySummaryScreen extends StatefulWidget {
  final int consumedCalories;
  final int exerciseCalories;
  final double consumedProtein;
  final double consumedCarbs;
  final double consumedFat;

  const DaySummaryScreen({
    Key? key,
    required this.consumedCalories,
    required this.exerciseCalories,
    required this.consumedProtein,
    required this.consumedCarbs,
    required this.consumedFat,
  }) : super(key: key);

  @override
  _DaySummaryScreenState createState() => _DaySummaryScreenState();
}

class _DaySummaryScreenState extends State<DaySummaryScreen>
    with TickerProviderStateMixin {
  UserModel? _user;
  AISuggestionModel? _aiSuggestion;
  String? _weightPrediction;
  List<String> _foodSuggestions = [];

  bool _isLoadingAI = true;
  bool _isLoadingWeight = false;
  bool _showCelebration = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadUserAndGenerateAI();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  Future<void> _loadUserAndGenerateAI() async {
    try {
      UserService userService =
          Provider.of<UserService>(context, listen: false);
      UserModel? user = await userService.getUserProfile();

      if (user != null) {
        setState(() {
          _user = user;
        });

        await _generateAISummary(user);
      } else {
        _showErrorMessage('Kullanıcı bilgileri bulunamadı');
        setState(() {
          _isLoadingAI = false;
        });
      }
    } catch (e) {
      _showErrorMessage('Veriler yüklenemedi: $e');
      setState(() {
        _isLoadingAI = false;
      });
    }
  }

  Future<void> _generateAISummary(UserModel user) async {
    try {
      AISuggestionModel suggestion = await AIService.generateDailySummary(
        user: user,
        consumedCalories: widget.consumedCalories,
        targetCalories: user.dailyCalorieTarget,
        consumedProtein: widget.consumedProtein,
        targetProtein: user.proteinTarget.toDouble(),
        consumedCarbs: widget.consumedCarbs,
        targetCarbs: user.carbTarget.toDouble(),
        consumedFat: widget.consumedFat,
        targetFat: user.fatTarget.toDouble(),
        exerciseCalories: widget.exerciseCalories,
      );

      if (mounted) {
        setState(() {
          _aiSuggestion = suggestion;
          _isLoadingAI = false;

          // Show celebration if rating is excellent
          if (suggestion.rating == AssessmentRating.excellent) {
            _showCelebration = true;
            Future.delayed(Duration(milliseconds: 500), () {
              if (mounted) _showCelebrationAnimation();
            });
          }
        });

        // Generate weight prediction
        _generateWeightPrediction(user, suggestion.calorieBalance);
      }
    } catch (e) {
      _showErrorMessage('AI analizi oluşturulamadı: $e');
      setState(() {
        _isLoadingAI = false;
      });
    }
  }

  Future<void> _generateWeightPrediction(
      UserModel user, int calorieBalance) async {
    setState(() {
      _isLoadingWeight = true;
    });

    try {
      String prediction = await AIService.generateWeightPrediction(
        user: user,
        averageDailyCalorieBalance: calorieBalance,
        days: 30, // 1 month prediction
      );

      if (mounted) {
        setState(() {
          _weightPrediction = prediction;
          _isLoadingWeight = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoadingWeight = false;
      });
    }
  }

  void _showCelebrationAnimation() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Center(
          child: Container(
            padding: EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.celebration,
                  size: 64,
                  color: AppTheme.successColor,
                ),
                SizedBox(height: 16),
                Text(
                  'Mükemmel Gün!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.successColor,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Beslenmeniz bugün hedeflerinizle\nmükemmel uyum içindeydi!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.textSecondary,
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Teşekkürler!'),
                ),
              ],
            ),
          ),
        ),
      ),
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

  void _shareResults() {
    if (_aiSuggestion == null) return;

    // TODO: Implement sharing functionality
    _showErrorMessage('Paylaşım özelliği yakında eklenecek');
  }

  void _retryAIAnalysis() {
    if (_user != null) {
      setState(() {
        _isLoadingAI = true;
        _aiSuggestion = null;
        _weightPrediction = null;
      });
      _generateAISummary(_user!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Günlük Özet'),
        actions: [
          if (_aiSuggestion != null)
            IconButton(
              icon: Icon(Icons.share),
              onPressed: _shareResults,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                _buildHeader(),

                SizedBox(height: 24),

                // Daily Summary Card
                _buildDailySummaryCard(),

                SizedBox(height: 20),

                // AI Analysis
                if (_isLoadingAI)
                  _buildLoadingCard()
                else if (_aiSuggestion != null)
                  AISuggestionCard(suggestion: _aiSuggestion!)
                else
                  _buildErrorCard(),

                SizedBox(height: 20),

                // Weight Prediction
                _buildWeightPredictionCard(),

                SizedBox(height: 20),

                // Action Buttons
                _buildActionButtons(),

                SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    DateTime now = DateTime.now();
    String todayString = '${now.day}.${now.month}.${now.year}';

    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.calendar_today,
                color: AppTheme.primaryColor,
                size: 32,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$todayString Günü Tamamlandı',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'AI diyetisyen analizi ve öneriler',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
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

  Widget _buildDailySummaryCard() {
    if (_user == null) return SizedBox.shrink();

    int netCalories = widget.consumedCalories - widget.exerciseCalories;
    int calorieBalance = netCalories - _user!.dailyCalorieTarget;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Günlük Özet',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            SizedBox(height: 16),

            // Calories
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  'Tüketilen',
                  '${widget.consumedCalories}',
                  'kcal',
                  AppTheme.primaryColor,
                ),
                _buildSummaryItem(
                  'Egzersiz',
                  '-${widget.exerciseCalories}',
                  'kcal',
                  AppTheme.successColor,
                ),
                _buildSummaryItem(
                  'Net',
                  '$netCalories',
                  'kcal',
                  calorieBalance > 0
                      ? AppTheme.warningColor
                      : AppTheme.primaryColor,
                ),
              ],
            ),

            SizedBox(height: 20),

            Divider(),

            SizedBox(height: 16),

            // Macros
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMacroItem(
                  'Protein',
                  widget.consumedProtein,
                  _user!.proteinTarget.toDouble(),
                  Color(0xFF4CAF50),
                ),
                _buildMacroItem(
                  'Karb',
                  widget.consumedCarbs,
                  _user!.carbTarget.toDouble(),
                  Color(0xFF2196F3),
                ),
                _buildMacroItem(
                  'Yağ',
                  widget.consumedFat,
                  _user!.fatTarget.toDouble(),
                  Color(0xFFFF9800),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
      String label, String value, String unit, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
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
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildMacroItem(
      String name, double consumed, double target, Color color) {
    double percentage = target > 0 ? (consumed / target) * 100 : 0;

    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: CircularProgressIndicator(
                value: (percentage / 100).clamp(0.0, 1.0),
                strokeWidth: 6,
                backgroundColor: color.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            Text(
              '${percentage.toInt()}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Text(
          name,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          '${consumed.toInt()}/${target.toInt()}g',
          style: TextStyle(
            fontSize: 10,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingCard() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              'AI Diyetisyen Analiz Yapıyor...',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Beslenmeniz analiz ediliyor ve size özel öneriler hazırlanıyor',
              style: TextStyle(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: AppTheme.errorColor,
            ),
            SizedBox(height: 16),
            Text(
              'AI Analizi Oluşturulamadı',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.errorColor,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Bir hata oluştu. Lütfen tekrar deneyin.',
              style: TextStyle(
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _retryAIAnalysis,
              child: Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightPredictionCard() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.trending_up,
                  color: AppTheme.secondaryColor,
                ),
                SizedBox(width: 12),
                Text(
                  'Kilo Tahmini (30 Gün)',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            SizedBox(height: 16),
            if (_isLoadingWeight)
              Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text('Kilo tahmini hesaplanıyor...'),
                ],
              )
            else if (_weightPrediction != null)
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.secondaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.secondaryColor.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  _weightPrediction!,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
              )
            else
              Text(
                'Bu tempoda devam ederseniz hedef kilonuza yaklaşacaksınız.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () =>
                Navigator.of(context).pushReplacementNamed('/home'),
            icon: Icon(Icons.home),
            label: Text(
              'Ana Sayfaya Dön',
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
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    Navigator.of(context).pushNamed('/weight_tracking'),
                icon: Icon(Icons.monitor_weight),
                label: Text('Kilo Güncelle'),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _shareResults,
                icon: Icon(Icons.share),
                label: Text('Paylaş'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
