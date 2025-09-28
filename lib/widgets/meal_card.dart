import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/daily_log_model.dart'; // ✅ FoodItem için eklendi

class MealCard extends StatelessWidget {
  final String mealType;
  final String mealTitle;
  final IconData mealIcon;
  final List<FoodItem> foods;
  final VoidCallback onAddFood;

  const MealCard({
    Key? key,
    required this.mealType,
    required this.mealTitle,
    required this.mealIcon,
    required this.foods,
    required this.onAddFood,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ✅ FoodItem modelindeki property'leri kullan
    int totalCalories = foods.fold(0, (sum, food) => sum + food.totalCalories);
    double totalProtein =
        foods.fold(0.0, (sum, food) => sum + food.totalProtein);
    double totalCarbs = foods.fold(0.0, (sum, food) => sum + food.totalCarbs);
    double totalFat = foods.fold(0.0, (sum, food) => sum + food.totalFat);

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    mealIcon,
                    color: AppTheme.primaryColor,
                    size: 24,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mealTitle,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      if (foods.isNotEmpty)
                        Text(
                          '${foods.length} yiyecek',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                    ],
                  ),
                ),

                // Total calories
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$totalCalories',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    Text(
                      'kcal',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Food items
            if (foods.isNotEmpty) ...[
              ...foods.map((food) => _buildFoodItem(food)).toList(),

              const SizedBox(height: 12),

              // Macros summary
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMacroSummary(
                        'P', totalProtein, const Color(0xFF4CAF50)),
                    _buildMacroSummary(
                        'K', totalCarbs, const Color(0xFF2196F3)),
                    _buildMacroSummary('Y', totalFat, const Color(0xFFFF9800)),
                  ],
                ),
              ),

              const SizedBox(height: 16),
            ] else ...[
              // Empty state
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    Icon(
                      Icons.restaurant_outlined,
                      color: AppTheme.textHint,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Henüz yiyecek eklenmedi',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Add food button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onAddFood,
                icon: const Icon(Icons.add),
                label: Text(_getAddButtonText()),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryColor,
                  side: BorderSide(color: AppTheme.primaryColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFoodItem(FoodItem food) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          // Food icon
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              shape: BoxShape.circle,
            ),
          ),

          const SizedBox(width: 12),

          // Food details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                Text(
                  '${food.quantity} ${food.unit}', // ✅ FoodItem modelindeki property'ler
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Calories
          Text(
            '${food.totalCalories} kcal', // ✅ FoodItem modelindeki getter
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),

          // Edit/Delete buttons
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              color: AppTheme.textHint,
              size: 18,
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 18),
                    SizedBox(width: 8),
                    Text('Düzenle'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 18, color: AppTheme.errorColor),
                    SizedBox(width: 8),
                    Text('Sil', style: TextStyle(color: AppTheme.errorColor)),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'edit') {
                _editFood(food);
              } else if (value == 'delete') {
                _deleteFood(food);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMacroSummary(String label, double value, Color color) {
    return Column(
      children: [
        Text(
          value.toStringAsFixed(1),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: color.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  String _getAddButtonText() {
    switch (mealType) {
      case 'breakfast':
        return 'Kahvaltı Ekle';
      case 'lunch':
        return 'Öğle Yemeği Ekle';
      case 'dinner':
        return 'Akşam Yemeği Ekle';
      case 'snacks':
        return 'Atıştırmalık Ekle';
      default:
        return 'Yiyecek Ekle';
    }
  }

  void _editFood(FoodItem food) {
    // TODO: Navigate to food edit screen
    print('Edit food: ${food.name}');
  }

  void _deleteFood(FoodItem food) {
    // TODO: Show delete confirmation and remove food
    print('Delete food: ${food.name}');
  }
}

// Extension for food recommendations
extension MealRecommendations on MealCard {
  static List<String> getRecommendationsForMeal(String mealType) {
    switch (mealType) {
      case 'breakfast':
        return [
          'Yumurta ve sebze omlet',
          'Yulaf ezmesi ve meyve',
          'Tam tahıllı ekmek ve peynir',
          'Yoğurt ve granola',
        ];
      case 'lunch':
        return [
          'Tavuk salatası',
          'Balık ve pilav',
          'Mercimek çorbası',
          'Sebzeli makarna',
        ];
      case 'dinner':
        return [
          'Izgara et ve sebze',
          'Balık ve salata',
          'Tavuklu pilav',
          'Sebze yemeği',
        ];
      case 'snacks':
        return [
          'Meyve ve fındık',
          'Yoğurt',
          'Tam tahıllı kraker',
          'Smoothie',
        ];
      default:
        return [];
    }
  }
}
