import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/weight_entry_model.dart';
import '../utils/constants.dart';
import '../utils/date_helper.dart';

class WeightChart extends StatelessWidget {
  final List<WeightEntry> weightEntries;
  final double? targetWeight;
  final double width;
  final double height;
  final bool showTarget;
  final bool showTrend;
  final int daysToShow;

  const WeightChart({
    Key? key,
    required this.weightEntries,
    this.targetWeight,
    this.width = 350,
    this.height = 200,
    this.showTarget = true,
    this.showTrend = true,
    this.daysToShow = 30,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (weightEntries.isEmpty) {
      return _buildEmptyChart();
    }

    return Container(
      width: width,
      height: height + 100, // Extra space for labels and stats
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildChartHeader(),
          const SizedBox(height: 16),
          Container(
            height: height,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: LineChart(
              _createLineChartData(),
            ),
          ),
          const SizedBox(height: 16),
          _buildChartStats(),
        ],
      ),
    );
  }

  Widget _buildEmptyChart() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Kilo takibi için en az 2 ölçüm gerekli',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'İlk kilonu kaydet ve gelişimini takip et!',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartHeader() {
    final trend = _calculateTrend();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kilo Değişimi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${daysToShow} günlük trend',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        if (trend != null) _buildTrendIndicator(trend),
      ],
    );
  }

  Widget _buildTrendIndicator(double trend) {
    final isPositive = trend > 0;
    final isNegative = trend < 0;
    final color = isPositive
        ? Colors.red.shade500
        : isNegative
            ? Colors.green.shade500
            : Colors.grey.shade500;

    final icon = isPositive
        ? Icons.trending_up
        : isNegative
            ? Icons.trending_down
            : Icons.trending_flat;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 4),
          Text(
            '${isPositive ? '+' : ''}${trend.toStringAsFixed(1)} kg',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartStats() {
    final latest = weightEntries.isNotEmpty ? weightEntries.last.weight : 0.0;
    final highest = weightEntries.isEmpty
        ? 0.0
        : weightEntries.map((e) => e.weight).reduce((a, b) => a > b ? a : b);
    final lowest = weightEntries.isEmpty
        ? 0.0
        : weightEntries.map((e) => e.weight).reduce((a, b) => a < b ? a : b);

    return Row(
      children: [
        Expanded(
            child: _buildStatCard('Mevcut', '${latest.toStringAsFixed(1)} kg',
                AppColors.primary)),
        const SizedBox(width: 8),
        Expanded(
            child: _buildStatCard('En Yüksek',
                '${highest.toStringAsFixed(1)} kg', Colors.red.shade500)),
        const SizedBox(width: 8),
        Expanded(
            child: _buildStatCard('En Düşük', '${lowest.toStringAsFixed(1)} kg',
                Colors.green.shade500)),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  LineChartData _createLineChartData() {
    final spots = _createSpots();
    final minY = _getMinY();
    final maxY = _getMaxY();

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: 1,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: Colors.grey.shade300,
            strokeWidth: 0.5,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: spots.length > 7 ? spots.length / 4 : 1,
            getTitlesWidget: _buildBottomTitles,
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 2,
            reservedSize: 40,
            getTitlesWidget: _buildLeftTitles,
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      minX: 0,
      maxX: spots.length.toDouble() - 1,
      minY: minY,
      maxY: maxY,
      lineBarsData: [
        // Ana kilo çizgisi
        LineChartBarData(
          spots: spots,
          isCurved: true,
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withOpacity(0.8),
              AppColors.secondary.withOpacity(0.8),
            ],
          ),
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              return FlDotCirclePainter(
                radius: 4,
                color: Colors.white,
                strokeWidth: 2,
                strokeColor: AppColors.primary,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withOpacity(0.2),
                AppColors.primary.withOpacity(0.05),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        // Hedef kilo çizgisi
        if (showTarget && targetWeight != null)
          LineChartBarData(
            spots: List.generate(
              spots.length,
              (index) => FlSpot(index.toDouble(), targetWeight!),
            ),
            isCurved: false,
            color: Colors.orange.shade400,
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: FlDotData(show: false),
            dashArray: [5, 5],
          ),
      ],
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems: _buildTooltipItems,
          tooltipBgColor: Colors.black87,
          tooltipRoundedRadius: 8,
        ),
      ),
    );
  }

  List<FlSpot> _createSpots() {
    final sortedEntries = List<WeightEntry>.from(weightEntries)
      ..sort((a, b) => a.date.compareTo(b.date));

    return sortedEntries.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.weight);
    }).toList();
  }

  double _getMinY() {
    if (weightEntries.isEmpty) return 0;
    double min =
        weightEntries.map((e) => e.weight).reduce((a, b) => a < b ? a : b);

    if (showTarget && targetWeight != null) {
      min = min < targetWeight! ? min : targetWeight!;
    }

    return (min - 3).clamp(0, double.infinity);
  }

  double _getMaxY() {
    if (weightEntries.isEmpty) return 100;
    double max =
        weightEntries.map((e) => e.weight).reduce((a, b) => a > b ? a : b);

    if (showTarget && targetWeight != null) {
      max = max > targetWeight! ? max : targetWeight!;
    }

    return max + 3;
  }

  Widget _buildBottomTitles(double value, TitleMeta meta) {
    if (value < 0 || value >= weightEntries.length) return Container();

    final sortedEntries = List<WeightEntry>.from(weightEntries)
      ..sort((a, b) => a.date.compareTo(b.date));

    final date = sortedEntries[value.toInt()].date;
    return SideTitleWidget(
      axisSide: meta.axisSide,
      child: Text(
        DateHelper.formatDay(date),
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 10,
        ),
      ),
    );
  }

  Widget _buildLeftTitles(double value, TitleMeta meta) {
    return SideTitleWidget(
      axisSide: meta.axisSide,
      child: Text(
        '${value.toInt()}',
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 10,
        ),
      ),
    );
  }

  List<LineTooltipItem> _buildTooltipItems(List<LineBarSpot> touchedSpots) {
    return touchedSpots.map((barSpot) {
      final sortedEntries = List<WeightEntry>.from(weightEntries)
        ..sort((a, b) => a.date.compareTo(b.date));

      if (barSpot.x < 0 || barSpot.x >= sortedEntries.length) {
        return LineTooltipItem('', const TextStyle());
      }

      final entry = sortedEntries[barSpot.x.toInt()];
      final date = DateHelper.formatDate(entry.date);

      return LineTooltipItem(
        '$date\n${entry.weight.toStringAsFixed(1)} kg',
        const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      );
    }).toList();
  }

  double? _calculateTrend() {
    if (weightEntries.length < 2) return null;

    final sortedEntries = List<WeightEntry>.from(weightEntries)
      ..sort((a, b) => a.date.compareTo(b.date));

    final first = sortedEntries.first.weight;
    final last = sortedEntries.last.weight;

    return last - first;
  }
}

// Mini Weight Progress Widget (Dashboard için)
class WeightMiniProgress extends StatelessWidget {
  final double currentWeight;
  final double? targetWeight;
  final double? startWeight;
  final double size;

  const WeightMiniProgress({
    Key? key,
    required this.currentWeight,
    this.targetWeight,
    this.startWeight,
    this.size = 80,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progress = _calculateProgress();

    return Container(
      width: size,
      height: size,
      child: Stack(
        children: [
          // Progress Circle
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress >= 1.0 ? Colors.green.shade500 : AppColors.primary,
              ),
              strokeWidth: 4,
            ),
          ),

          // Center content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${currentWeight.toStringAsFixed(1)}',
                  style: TextStyle(
                    fontSize: size * 0.2,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'kg',
                  style: TextStyle(
                    fontSize: size * 0.12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double _calculateProgress() {
    if (targetWeight == null || startWeight == null) return 0.0;

    final totalChange = (startWeight! - targetWeight!).abs();
    final currentChange = (startWeight! - currentWeight).abs();

    if (totalChange == 0) return 1.0;

    return (currentChange / totalChange).clamp(0.0, 1.0);
  }
}
