import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';

class MacroChart extends StatelessWidget {
  final double targetProtein;
  final double targetCarbs;
  final double targetFat;
  final double consumedProtein;
  final double consumedCarbs;
  final double consumedFat;

  const MacroChart({
    Key? key,
    required this.targetProtein,
    required this.targetCarbs,
    required this.targetFat,
    required this.consumedProtein,
    required this.consumedCarbs,
    required this.consumedFat,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Makro Besinler',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            const SizedBox(height: 20),

            // Chart and Legend
            Row(
              children: [
                // Pie Chart
                Expanded(
                  flex: 2,
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                        sections: _createPieChartSections(),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 20),

                // Legend
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      _buildMacroLegendItem(
                        'Protein',
                        consumedProtein,
                        targetProtein,
                        const Color(0xFF4CAF50),
                        'g',
                      ),
                      const SizedBox(height: 12),
                      _buildMacroLegendItem(
                        'Karbonhidrat',
                        consumedCarbs,
                        targetCarbs,
                        const Color(0xFF2196F3),
                        'g',
                      ),
                      const SizedBox(height: 12),
                      _buildMacroLegendItem(
                        'Yağ',
                        consumedFat,
                        targetFat,
                        const Color(0xFFFF9800),
                        'g',
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Progress Bars
            _buildMacroProgressBars(),

            const SizedBox(height: 16),

            // Macro Tips
            _buildMacroTips(),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _createPieChartSections() {
    double totalConsumed = consumedProtein + consumedCarbs + consumedFat;

    if (totalConsumed == 0) {
      return [
        PieChartSectionData(
          value: 100,
          color: Colors.grey[300]!,
          title: '',
          radius: 30,
        ),
      ];
    }

    double proteinPercentage = (consumedProtein / totalConsumed) * 100;
    double carbsPercentage = (consumedCarbs / totalConsumed) * 100;
    double fatPercentage = (consumedFat / totalConsumed) * 100;

    return [
      PieChartSectionData(
        value: proteinPercentage,
        color: const Color(0xFF4CAF50),
        title: '${proteinPercentage.toInt()}%',
        radius: 30,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: carbsPercentage,
        color: const Color(0xFF2196F3),
        title: '${carbsPercentage.toInt()}%',
        radius: 30,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: fatPercentage,
        color: const Color(0xFFFF9800),
        title: '${fatPercentage.toInt()}%',
        radius: 30,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ];
  }

  Widget _buildMacroLegendItem(
    String name,
    double consumed,
    double target,
    Color color,
    String unit,
  ) {
    double percentage = target > 0 ? (consumed / target) : 0;
    bool isLow = percentage < 0.8;
    bool isHigh = percentage > 1.2;

    return Row(
      children: [
        // Color indicator
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),

        const SizedBox(width: 12),

        // Macro info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    '${consumed.toInt()}/${target.toInt()}$unit',
                    style: TextStyle(
                      fontSize: 12,
                      color: isLow
                          ? AppTheme.warningColor
                          : isHigh
                              ? AppTheme.errorColor
                              : AppTheme.successColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 4),

              // Mini progress bar
              LinearProgressIndicator(
                value: percentage.clamp(0.0, 1.0),
                backgroundColor: color.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  isLow
                      ? AppTheme.warningColor
                      : isHigh
                          ? AppTheme.errorColor
                          : color,
                ),
                minHeight: 4,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMacroProgressBars() {
    return Column(
      children: [
        Text(
          'Günlük İlerleme',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildCircularProgress(
              'Protein',
              consumedProtein,
              targetProtein,
              const Color(0xFF4CAF50),
            ),
            _buildCircularProgress(
              'Karb',
              consumedCarbs,
              targetCarbs,
              const Color(0xFF2196F3),
            ),
            _buildCircularProgress(
              'Yağ',
              consumedFat,
              targetFat,
              const Color(0xFFFF9800),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCircularProgress(
    String name,
    double consumed,
    double target,
    Color color,
  ) {
    double percentage = target > 0 ? (consumed / target) : 0;
    percentage = percentage.clamp(0.0, 1.0);

    return Column(
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: CircularProgressIndicator(
            value: percentage,
            strokeWidth: 6,
            backgroundColor: color.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${(percentage * 100).toInt()}%',
          style: TextStyle(
            fontSize: 10,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildMacroTips() {
    List<String> tips = [];

    // Analyze macros and provide tips
    double proteinPercentage =
        targetProtein > 0 ? consumedProtein / targetProtein : 0;
    double carbsPercentage = targetCarbs > 0 ? consumedCarbs / targetCarbs : 0;
    double fatPercentage = targetFat > 0 ? consumedFat / targetFat : 0;

    if (proteinPercentage < 0.7) {
      tips.add('🥩 Protein alımınızı artırın (tavuk, balık, yumurta)');
    }

    if (carbsPercentage < 0.7) {
      tips.add('🍞 Sağlıklı karbonhidrat ekleyin (tam tahıl, meyve)');
    }

    if (fatPercentage < 0.7) {
      tips.add('🥑 Sağlıklı yağ kaynakları ekleyin (avokado, fındık)');
    }

    if (proteinPercentage > 1.3) {
      tips.add(
          '⚠️ Protein alımınız yüksek, diğer besinleri dengelemeyi unutmayın');
    }

    if (tips.isEmpty) {
      tips.add('✅ Makro beslenmeniz dengeli görünüyor!');
    }

    if (tips.length > 2) {
      tips = tips.take(2).toList();
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: AppTheme.primaryColor,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Makro Önerileri',
                style: TextStyle(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...tips.map((tip) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  tip,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textPrimary,
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
