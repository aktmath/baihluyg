import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/daily_log_service.dart';
import '../utils/constants.dart';
import '../utils/date_helper.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealType;
  final List<Map<String, dynamic>> foods;
  final DateTime date;

  const MealDetailScreen({
    Key? key,
    required this.mealType,
    required this.foods,
    required this.date,
  }) : super(key: key);

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  List<Map<String, dynamic>> _foods = [];
  bool _isEditing = false;
  bool _isLoading = false;

  // Nutrition totals
  int _totalCalories = 0;
  double _totalProtein = 0.0;
  double _totalCarbs = 0.0;
  double _totalFat = 0.0;

  @override
  void initState() {
    super.initState();
    _foods = List<Map<String, dynamic>>.from(widget.foods);
    _calculateTotals();
  }

  void _calculateTotals() {
    _totalCalories = 0;
    _totalProtein = 0.0;
    _totalCarbs = 0.0;
    _totalFat = 0.0;

    for (final food in _foods) {
      _totalCalories += (food['calories'] as num).toInt();
      _totalProtein += (food['protein'] as num).toDouble();
      _totalCarbs += (food['carbs'] as num).toDouble();
      _totalFat += (food['fat'] as num).toDouble();
    }
  }

  void _updateFoodQuantity(int index, double newQuantity) async {
    if (index >= _foods.length) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final food = _foods[index];
      final originalQuantity = (food['quantity'] as num).toDouble();
      final multiplier = newQuantity / originalQuantity;

      // Update the food item
      final updatedFood = Map<String, dynamic>.from(food);
      updatedFood['quantity'] = newQuantity;
      updatedFood['calories'] = ((food['calories'] as num) *
              multiplier /
              originalQuantity *
              newQuantity)
          .round();
      updatedFood['protein'] = (food['protein'] as num) *
          multiplier /
          originalQuantity *
          newQuantity;
      updatedFood['carbs'] =
          (food['carbs'] as num) * multiplier / originalQuantity * newQuantity;
      updatedFood['fat'] =
          (food['fat'] as num) * multiplier / originalQuantity * newQuantity;

      setState(() {
        _foods[index] = updatedFood;
        _calculateTotals();
      });

      // Update in database
      final dailyLogService =
          Provider.of<DailyLogService>(context, listen: false);
      await dailyLogService.updateFoodInMeal(
          widget.date, widget.mealType, index, updatedFood);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${food['name']} miktarı güncellendi'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Güncelleme hatası: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _removeFood(int index) async {
    if (index >= _foods.length) return;

    final food = _foods[index];

    // Confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Yiyeceği Kaldır'),
        content: Text('${food['name']} öğününden kaldırılsın mı?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text('Kaldır'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final dailyLogService =
          Provider.of<DailyLogService>(context, listen: false);
      await dailyLogService.removeFoodFromMeal(
          widget.date, widget.mealType, index);

      setState(() {
        _foods.removeAt(index);
        _calculateTotals();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${food['name']} kaldırıldı'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kaldırma hatası: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _addNewFood() async {
    final result = await Navigator.pushNamed(
      context,
      '/food_search',
      arguments: {
        'mealType': widget.mealType,
        'date': widget.date,
      },
    );

    if (result == true) {
      // Refresh the meal data
      _refreshMealData();
    }
  }

  void _refreshMealData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final dailyLogService =
          Provider.of<DailyLogService>(context, listen: false);
      final mealData =
          await dailyLogService.getMealTotals(widget.date, widget.mealType);

      setState(() {
        _foods = List<Map<String, dynamic>>.from(mealData['foods'] ?? []);
        _calculateTotals();
      });
    } catch (e) {
      print('Meal data refresh error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getMealTitle()),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.check : Icons.edit),
            onPressed: () {
              setState(() {
                _isEditing = !_isEditing;
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.add),
            onPressed: _addNewFood,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Column(
              children: [
                // Nutrition summary
                _buildNutritionSummary(),

                // Food list
                Expanded(
                  child: _foods.isEmpty ? _buildEmptyState() : _buildFoodList(),
                ),
              ],
            ),
    );
  }

  Widget _buildNutritionSummary() {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Toplam Besin Değerleri',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                DateHelper.formatRelativeDate(widget.date),
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNutrientCard(
                  'Kalori', '$_totalCalories', 'kal', AppColors.caloriesColor),
              _buildNutrientCard('Protein', _totalProtein.toStringAsFixed(1),
                  'g', AppColors.proteinColor),
              _buildNutrientCard('Karb', _totalCarbs.toStringAsFixed(1), 'g',
                  AppColors.carbsColor),
              _buildNutrientCard(
                  'Yağ', _totalFat.toStringAsFixed(1), 'g', AppColors.fatColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientCard(
      String label, String value, String unit, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            unit,
            style: TextStyle(
              fontSize: 10,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.restaurant_menu,
            size: 64,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: 16),
          Text(
            'Henüz yiyecek eklenmedi',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Yiyecek eklemek için + butonuna tıklayın',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
          SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _addNewFood,
            icon: Icon(Icons.add),
            label: Text('Yiyecek Ekle'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodList() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16),
      itemCount: _foods.length,
      itemBuilder: (context, index) {
        final food = _foods[index];
        return Card(
          margin: EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  _getFoodCategoryColor(food['category']).withOpacity(0.1),
              child: Text(
                food['name'].toString()[0].toUpperCase(),
                style: TextStyle(
                  color: _getFoodCategoryColor(food['category']),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              food['name'] ?? 'Bilinmeyen yiyecek',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${food['quantity']} ${food['unit']} • ${food['calories']} kal',
                  style: TextStyle(fontSize: 12),
                ),
                Text(
                  'P: ${(food['protein'] as num).toStringAsFixed(1)}g '
                  'K: ${(food['carbs'] as num).toStringAsFixed(1)}g '
                  'Y: ${(food['fat'] as num).toStringAsFixed(1)}g',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            trailing: _isEditing
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, size: 20),
                        onPressed: () => _showEditQuantityDialog(index),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete,
                            size: 20, color: AppColors.error),
                        onPressed: () => _removeFood(index),
                      ),
                    ],
                  )
                : Icon(Icons.arrow_forward_ios,
                    size: 16, color: AppColors.textSecondary),
            onTap: _isEditing ? null : () => _showFoodDetails(food),
          ),
        );
      },
    );
  }

  void _showEditQuantityDialog(int index) {
    final food = _foods[index];
    final controller = TextEditingController(text: food['quantity'].toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Miktar Düzenle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(food['name']),
            SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Miktar (${food['unit']})',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              final newQuantity = double.tryParse(controller.text);
              if (newQuantity != null && newQuantity > 0) {
                _updateFoodQuantity(index, newQuantity);
                Navigator.pop(context);
              }
            },
            child: Text('Güncelle'),
          ),
        ],
      ),
    );
  }

  void _showFoodDetails(Map<String, dynamic> food) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(food['name']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Miktar', '${food['quantity']} ${food['unit']}'),
            _buildDetailRow('Kalori', '${food['calories']} kal'),
            _buildDetailRow(
                'Protein', '${(food['protein'] as num).toStringAsFixed(1)} g'),
            _buildDetailRow('Karbonhidrat',
                '${(food['carbs'] as num).toStringAsFixed(1)} g'),
            _buildDetailRow(
                'Yağ', '${(food['fat'] as num).toStringAsFixed(1)} g'),
            if (food['category'] != null)
              _buildDetailRow('Kategori', food['category']),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Kapat'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(value),
        ],
      ),
    );
  }

  Color _getFoodCategoryColor(String? category) {
    switch (category?.toLowerCase()) {
      case 'et ve ürünleri':
        return AppColors.proteinColor;
      case 'tahıllar':
        return AppColors.carbsColor;
      case 'meyve':
        return AppColors.success;
      case 'sebze':
        return Colors.green.shade600;
      case 'süt ürünleri':
        return Colors.blue.shade500;
      default:
        return AppColors.primary;
    }
  }

  String _getMealTitle() {
    switch (widget.mealType) {
      case 'breakfast':
        return 'Kahvaltı Detayı';
      case 'lunch':
        return 'Öğle Yemeği Detayı';
      case 'dinner':
        return 'Akşam Yemeği Detayı';
      case 'snack':
        return 'Atıştırmalık Detayı';
      default:
        return 'Öğün Detayı';
    }
  }
}
