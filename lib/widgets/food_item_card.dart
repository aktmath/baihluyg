import 'package:flutter/material.dart';
import '../models/food_model.dart';
import '../theme/app_theme.dart';

class FoodItemCard extends StatelessWidget {
  final FoodModel food;
  final VoidCallback onTap;
  final bool isSelected;
  final bool isFavorite;
  final bool showLastUsed;
  final bool showNutritionSummary;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onLongPress;

  const FoodItemCard({
    Key? key,
    required this.food,
    required this.onTap,
    this.isSelected = false,
    this.isFavorite = false,
    this.showLastUsed = false,
    this.showNutritionSummary = true,
    this.onFavoriteToggle,
    this.onLongPress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: isSelected ? 4 : 2,
      color: isSelected ? AppTheme.primaryColor.withOpacity(0.05) : null,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  // Food Category Icon
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: _getCategoryColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getCategoryIcon(),
                      color: _getCategoryColor(),
                      size: 24,
                    ),
                  ),

                  SizedBox(width: 12),

                  // Food Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Food Name
                        Text(
                          food.displayName,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color:
                                    isSelected ? AppTheme.primaryColor : null,
                              ),
                        ),

                        SizedBox(height: 4),

                        // Category and verification badge
                        Row(
                          children: [
                            Text(
                              food.category,
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            if (food.isVerified) ...[
                              SizedBox(width: 8),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppTheme.successColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified,
                                      size: 12,
                                      color: AppTheme.successColor,
                                    ),
                                    SizedBox(width: 2),
                                    Text(
                                      'Doğrulandı',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: AppTheme.successColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),

                        // Last used info
                        if (showLastUsed && food.lastUsed != null) ...[
                          SizedBox(height: 2),
                          Text(
                            'Son kullanım: ${_formatLastUsed()}',
                            style: TextStyle(
                              color: AppTheme.textHint,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Calories per 100g
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${food.caloriesPer100g}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? AppTheme.primaryColor
                              : AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        'kcal/100${food.unit == 'gram' ? 'g' : food.unit == 'ml' ? 'ml' : 'adet'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),

                  // Favorite button
                  SizedBox(width: 8),
                  IconButton(
                    onPressed: onFavoriteToggle,
                    icon: Icon(
                      isFavorite || food.isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: isFavorite || food.isFavorite
                          ? Colors.red
                          : AppTheme.textHint,
                    ),
                    padding: EdgeInsets.all(8),
                    constraints: BoxConstraints(),
                  ),
                ],
              ),

              // Nutrition Summary
              if (showNutritionSummary) ...[
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryColor.withOpacity(0.05)
                        : Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNutrientInfo(
                        'P',
                        food.proteinPer100g,
                        'g',
                        Color(0xFF4CAF50),
                      ),
                      _buildNutrientInfo(
                        'K',
                        food.carbsPer100g,
                        'g',
                        Color(0xFF2196F3),
                      ),
                      _buildNutrientInfo(
                        'Y',
                        food.fatPer100g,
                        'g',
                        Color(0xFFFF9800),
                      ),
                    ],
                  ),
                ),
              ],

              // Additional badges
              if (_shouldShowBadges()) ...[
                SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: _buildNutritionBadges(),
                ),
              ],

              // Usage count (for debugging/admin)
              if (food.usageCount > 0) ...[
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.trending_up,
                      size: 14,
                      color: AppTheme.textHint,
                    ),
                    SizedBox(width: 4),
                    Text(
                      '${food.usageCount} kez kullanıldı',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textHint,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNutrientInfo(
      String label, double value, String unit, Color color) {
    return Column(
      children: [
        Text(
          value.toStringAsFixed(1),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          '$label ($unit)',
          style: TextStyle(
            fontSize: 11,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor() {
    switch (food.category.toLowerCase()) {
      case 'et ve alternatifi':
      case 'et ve alternatifleri':
        return Color(0xFFE91E63); // Pink for meat
      case 'süt ve ürünleri':
        return Color(0xFF2196F3); // Blue for dairy
      case 'tahıllar':
        return Color(0xFFFF9800); // Orange for grains
      case 'sebzeler':
        return Color(0xFF4CAF50); // Green for vegetables
      case 'meyveler':
        return Color(0xFFFF5722); // Deep orange for fruits
      case 'yağlar':
        return Color(0xFFFFC107); // Amber for fats
      case 'atıştırmalıklar':
        return Color(0xFF9C27B0); // Purple for snacks
      case 'içecekler':
        return Color(0xFF00BCD4); // Cyan for beverages
      default:
        return AppTheme.primaryColor;
    }
  }

  IconData _getCategoryIcon() {
    switch (food.category.toLowerCase()) {
      case 'et ve alternatifi':
      case 'et ve alternatifleri':
        return Icons.set_meal;
      case 'süt ve ürünleri':
        return Icons.local_drink;
      case 'tahıllar':
        return Icons.grain;
      case 'sebzeler':
        return Icons.eco;
      case 'meyveler':
        return Icons.apple;
      case 'yağlar':
        return Icons.opacity;
      case 'atıştırmalıklar':
        return Icons.cookie;
      case 'içecekler':
        return Icons.local_cafe;
      default:
        return Icons.restaurant;
    }
  }

  bool _shouldShowBadges() {
    return food.isHighProtein ||
        food.isHighCarb ||
        food.isHighFat ||
        food.isLowCalorie;
  }

  List<Widget> _buildNutritionBadges() {
    List<Widget> badges = [];

    if (food.isHighProtein) {
      badges.add(_buildBadge(
        'Yüksek Protein',
        Color(0xFF4CAF50),
        Icons.fitness_center,
      ));
    }

    if (food.isLowCalorie) {
      badges.add(_buildBadge(
        'Düşük Kalori',
        Color(0xFF2196F3),
        Icons.trending_down,
      ));
    }

    if (food.isHighFat) {
      badges.add(_buildBadge(
        'Yüksek Yağ',
        Color(0xFFFF9800),
        Icons.warning,
      ));
    }

    if (food.isHighCarb) {
      badges.add(_buildBadge(
        'Yüksek Karb',
        Color(0xFF9C27B0),
        Icons.energy_savings_leaf,
      ));
    }

    // Primary macro badge
    badges.add(_buildBadge(
      food.primaryMacro,
      _getPrimaryMacroColor(),
      Icons.star,
    ));

    return badges;
  }

  Widget _buildBadge(String text, Color color, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: color,
          ),
          SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getPrimaryMacroColor() {
    switch (food.primaryMacro) {
      case 'Protein':
        return Color(0xFF4CAF50);
      case 'Karbonhidrat':
        return Color(0xFF2196F3);
      case 'Yağ':
        return Color(0xFFFF9800);
      default:
        return AppTheme.primaryColor;
    }
  }

  String _formatLastUsed() {
    if (food.lastUsed == null) return '';

    DateTime now = DateTime.now();
    Duration difference = now.difference(food.lastUsed!);

    if (difference.inDays > 0) {
      return '${difference.inDays} gün önce';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} saat önce';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} dakika önce';
    } else {
      return 'Az önce';
    }
  }
}

// Compact version of food item card for small spaces
class CompactFoodItemCard extends StatelessWidget {
  final FoodModel food;
  final VoidCallback onTap;
  final bool isSelected;
  final double? amount;
  final String? unit;

  const CompactFoodItemCard({
    Key? key,
    required this.food,
    required this.onTap,
    this.isSelected = false,
    this.amount,
    this.unit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 8),
      elevation: isSelected ? 2 : 1,
      color: isSelected ? AppTheme.primaryColor.withOpacity(0.05) : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              // Category Icon
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.restaurant,
                  size: 16,
                  color: AppTheme.primaryColor,
                ),
              ),

              SizedBox(width: 12),

              // Food Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (amount != null && unit != null)
                      Text(
                        '$amount $unit',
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
                '${food.caloriesPer100g} kcal',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
