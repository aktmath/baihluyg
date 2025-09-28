import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/user_service.dart';
import '../services/calorie_calculator.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

class WeightTrackingScreen extends StatefulWidget {
  @override
  _WeightTrackingScreenState createState() => _WeightTrackingScreenState();
}

class _WeightTrackingScreenState extends State<WeightTrackingScreen> {
  final _weightController = TextEditingController();
  final _dateController = TextEditingController();

  UserModel? _user;
  List<WeightEntry> _weightHistory = [];
  bool _isLoading = true;
  bool _isSaving = false;

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _dateController.text = _formatDate(_selectedDate);
    _loadData();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      UserService userService =
          Provider.of<UserService>(context, listen: false);

      UserModel? user = await userService.getUserProfile();
      List<WeightEntry> history = await userService.getWeightHistory(days: 30);

      if (mounted) {
        setState(() {
          _user = user;
          _weightHistory = history;
          _isLoading = false;
        });

        // Set current weight as default
        if (user != null) {
          _weightController.text = user.currentWeight.toString();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showErrorMessage('Veriler yüklenemedi');
      }
    }
  }

  Future<void> _saveWeight() async {
    if (!_validateWeight()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      UserService userService =
          Provider.of<UserService>(context, listen: false);
      double newWeight = double.parse(_weightController.text);

      bool success = await userService.updateWeight(newWeight);

      if (success && mounted) {
        _showSuccessMessage(AppConstants.successWeightAdded);
        await _loadData(); // Reload data
        _weightController.clear();
      } else if (mounted) {
        _showErrorMessage('Kilo kaydedilemedi');
      }
    } catch (e) {
      if (mounted) {
        _showErrorMessage(AppConstants.errorGeneric);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  bool _validateWeight() {
    double? weight = double.tryParse(_weightController.text);
    if (weight == null ||
        weight < AppConstants.minWeight ||
        weight > AppConstants.maxWeight) {
      _showErrorMessage(
          'Geçerli bir kilo girin (${AppConstants.minWeight}-${AppConstants.maxWeight} kg)');
      return false;
    }
    return true;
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
        appBar: AppBar(title: Text('Kilo Takibi')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Kilo Takibi'),
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: _showInfoDialog,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Status Card
            if (_user != null) _buildCurrentStatusCard(),

            SizedBox(height: 20),

            // Add New Weight Card
            _buildAddWeightCard(),

            SizedBox(height: 20),

            // Weight Chart
            if (_weightHistory.isNotEmpty) _buildWeightChart(),

            SizedBox(height: 20),

            // Progress Analysis
            if (_user != null && _weightHistory.length > 1)
              _buildProgressAnalysis(),

            SizedBox(height: 20),

            // Recent Entries
            _buildRecentEntries(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStatusCard() {
    CalorieCalculator calculator = CalorieCalculator();
    double bmi = calculator.calculateBMI(_user!.currentWeight, _user!.height);
    String bmiCategory = calculator.getBMICategory(bmi);

    double weightDifference = _user!.currentWeight - _user!.targetWeight;
    bool atGoal = weightDifference.abs() < 0.5;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mevcut Durum',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatusItem(
                  'Mevcut Kilo',
                  '${_user!.currentWeight} kg',
                  Icons.monitor_weight,
                  AppTheme.primaryColor,
                ),
                _buildStatusItem(
                  'Hedef Kilo',
                  '${_user!.targetWeight} kg',
                  Icons.flag,
                  AppTheme.secondaryColor,
                ),
                _buildStatusItem(
                  atGoal
                      ? 'Hedefte!'
                      : '${weightDifference > 0 ? "Fazla" : "Eksik"}',
                  '${weightDifference.abs().toStringAsFixed(1)} kg',
                  atGoal ? Icons.check_circle : Icons.trending_up,
                  atGoal ? AppTheme.successColor : AppTheme.warningColor,
                ),
              ],
            ),
            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.analytics, color: AppTheme.primaryColor),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BMI: ${bmi.toStringAsFixed(1)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'Kategori: $bmiCategory',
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
          ],
        ),
      ),
    );
  }

  Widget _buildStatusItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAddWeightCard() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Yeni Kilo Kaydı',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Kilo (kg)',
                      prefixIcon: Icon(Icons.monitor_weight),
                      hintText: 'Örn: 75.5',
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _dateController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Tarih',
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    onTap: _selectDate,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveWeight,
                child: _isSaving
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text(
                        'Kiloyu Kaydet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightChart() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kilo Grafiği (Son 30 Gün)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(height: 20),
            Container(
              height: 200,
              child: LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: _weightHistory
                          .asMap()
                          .entries
                          .map((entry) => FlSpot(
                                entry.key.toDouble(),
                                entry.value.weight,
                              ))
                          .toList(),
                      isCurved: true,
                      color: AppTheme.primaryColor,
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                    ),
                  ],
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() < _weightHistory.length) {
                            DateTime date = _weightHistory[value.toInt()].date;
                            return Text('${date.day}/${date.month}');
                          }
                          return Text('');
                        },
                      ),
                    ),
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(show: true),
                  borderData: FlBorderData(show: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressAnalysis() {
    if (_weightHistory.length < 2) return SizedBox.shrink();

    double firstWeight = _weightHistory.first.weight;
    double lastWeight = _weightHistory.last.weight;
    double totalChange = lastWeight - firstWeight;
    int daysPassed =
        _weightHistory.last.date.difference(_weightHistory.first.date).inDays;

    String trend;
    Color trendColor;
    IconData trendIcon;

    if (totalChange > 0.5) {
      trend = 'Kilo alıyorsunuz';
      trendColor = AppTheme.warningColor;
      trendIcon = Icons.trending_up;
    } else if (totalChange < -0.5) {
      trend = 'Kilo veriyorsunuz';
      trendColor = AppTheme.successColor;
      trendIcon = Icons.trending_down;
    } else {
      trend = 'Kilo stabil';
      trendColor = AppTheme.primaryColor;
      trendIcon = Icons.trending_flat;
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'İlerleme Analizi',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: trendColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: trendColor.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(trendIcon, color: trendColor, size: 28),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trend,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: trendColor,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '$daysPassed günde ${totalChange.toStringAsFixed(1)} kg ${totalChange > 0 ? "artış" : "azalış"}',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        if (daysPassed > 0)
                          Text(
                            'Haftalık ortalama: ${(totalChange * 7 / daysPassed).toStringAsFixed(2)} kg',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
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

  Widget _buildRecentEntries() {
    if (_weightHistory.isEmpty) {
      return Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(Icons.timeline, size: 48, color: AppTheme.textHint),
              SizedBox(height: 16),
              Text(
                'Henüz kilo kaydınız yok',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'İlk kilo kaydınızı yapmak için yukarıdaki formu kullanın',
                style: TextStyle(
                  color: AppTheme.textHint,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Son Kayıtlar',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(height: 16),
            ..._weightHistory.reversed.take(5).map((entry) => Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: AppTheme.primaryColor),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _formatDate(entry.date),
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        '${entry.weight} kg',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(Duration(days: 30)),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = _formatDate(picked);
      });
    }
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Kilo Takibi Hakkında'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                '• Düzenli kilo takibi hedeflerinize ulaşmanızı kolaylaştırır'),
            SizedBox(height: 8),
            Text('• Haftada 0.5-1 kg değişim sağlıklı kabul edilir'),
            SizedBox(height: 8),
            Text('• En doğru sonuç için sabah aç karnına ölçüm yapın'),
            SizedBox(height: 8),
            Text('• Günlük dalgalanmalar normal, haftalık trende odaklanın'),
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
}
