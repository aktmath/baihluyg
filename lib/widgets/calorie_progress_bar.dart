import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CalorieProgressBar extends StatelessWidget {
  final int targetCalories;
  final int consumedCalories;
  final int exerciseCalories;
  final int remainingCalories;

  const CalorieProgressBar({
    Key? key,
    required this.targetCalories,
    required this.consumedCalories,
    required this.exerciseCalories,
    required this.remainingCalories,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double progress = consumedCalories / targetCalories;
    progress = progress.clamp(0.0, 1.0);

    Color progressColor = _getProgressColor(progress);
    bool isOverTarget = consumedCalories > targetCalories;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Title
            Text(
              'Günlük Kalori Takibi',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            const SizedBox(height: 20),

            // Main Calorie Display
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Consumed
                _buildCalorieInfo(
                  'Tüketilen',
                  consumedCalories.toString(),
                  AppTheme.primaryColor,
                  Icons.restaurant,
                ),

                // Target
                _buildCalorieInfo(
                  'Hedef',
                  targetCalories.toString(),
                  AppTheme.textSecondary,
                  Icons.flag,
                ),

                // Remaining
                _buildCalorieInfo(
                  isOverTarget ? 'Aşılan' : 'Kalan',
                  remainingCalories.abs().toString(),
                  isOverTarget ? AppTheme.errorColor : AppTheme.successColor,
                  isOverTarget ? Icons.warning : Icons.check_circle,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Progress Bar
            Container(
              height: 12,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Stack(
                children: [
                  // Base progress
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),

                  // Progress fill
                  FractionallySizedBox(
                    widthFactor: progress,
                    child: Container(
                      decoration: BoxDecoration(
                        color: progressColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),

                  // Over-target indicator
                  if (isOverTarget)
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppTheme.errorColor.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Progress percentage and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(progress * 100).toInt()}% tamamlandı',
                  style: TextStyle(
                    color: progressColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _getStatusText(progress, isOverTarget),
                  style: TextStyle(
                    color: isOverTarget
                        ? AppTheme.errorColor
                        : AppTheme.successColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            // Exercise calories if any
            if (exerciseCalories > 0) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.fitness_center,
                      color: AppTheme.successColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Egzersiz: -$exerciseCalories kcal',
                      style: TextStyle(
                        color: AppTheme.successColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Additional info
            const SizedBox(height: 16),
            _buildAdditionalInfo(isOverTarget, remainingCalories),
          ],
        ),
      ),
    );
  }

  Widget _buildCalorieInfo(
      String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildAdditionalInfo(bool isOverTarget, int remaining) {
    if (isOverTarget) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.errorColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppTheme.errorColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: AppTheme.errorColor,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hedef kaloriyi aştınız!',
                    style: TextStyle(
                      color: AppTheme.errorColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Yarın biraz daha dikkatli olmaya çalışın.',
                    style: TextStyle(
                      color: AppTheme.errorColor.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (remaining > 500) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.warningColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppTheme.warningColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.lightbulb_outline,
              color: AppTheme.warningColor,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Henüz çok kalori kaldı',
                    style: TextStyle(
                      color: AppTheme.warningColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sağlıklı atıştırmalıklar eklemeyi unutmayın.',
                    style: TextStyle(
                      color: AppTheme.warningColor.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (remaining <= 100 && remaining > 0) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.successColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppTheme.successColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              color: AppTheme.successColor,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Harika! Hedefinize çok yakınsınız.',
                style: TextStyle(
                  color: AppTheme.successColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Color _getProgressColor(double progress) {
    if (progress < 0.3) {
      return AppTheme.errorColor;
    } else if (progress < 0.7) {
      return AppTheme.warningColor;
    } else if (progress <= 1.0) {
      return AppTheme.successColor;
    } else {
      return AppTheme.errorColor;
    }
  }

  String _getStatusText(double progress, bool isOverTarget) {
    if (isOverTarget) {
      return 'Hedef aşıldı';
    } else if (progress >= 0.95) {
      return 'Mükemmel!';
    } else if (progress >= 0.8) {
      return 'İyi gidiyor';
    } else if (progress >= 0.5) {
      return 'Devam edin';
    } else {
      return 'Başlangıç';
    }
  }
}
