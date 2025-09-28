import 'package:flutter/material.dart';
import '../utils/constants.dart';

class BMIScaleWidget extends StatelessWidget {
  final double bmi;
  final double width;
  final double height;
  final bool showLabels;
  final bool showValue;
  final bool animated;

  const BMIScaleWidget({
    Key? key,
    required this.bmi,
    this.width = 300,
    this.height = 80,
    this.showLabels = true,
    this.showValue = true,
    this.animated = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      child: Column(
        children: [
          if (showValue) ...[
            _buildBMIValue(),
            const SizedBox(height: 16),
          ],
          _buildBMIScale(),
          if (showLabels) ...[
            const SizedBox(height: 12),
            _buildLabels(),
          ],
          const SizedBox(height: 16),
          _buildBMICategory(),
        ],
      ),
    );
  }

  Widget _buildBMIValue() {
    return Column(
      children: [
        Text(
          'BMI Değerin',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          bmi.toStringAsFixed(1),
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: _getBMIColor(),
          ),
        ),
      ],
    );
  }

  Widget _buildBMIScale() {
    return Container(
      height: height,
      width: width,
      child: Stack(
        children: [
          // BMI Skalası Arka Plan
          Container(
            height: 20,
            margin: const EdgeInsets.symmetric(vertical: 30),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                colors: [
                  Colors.blue.shade300, // Zayıf (18.5'in altı)
                  Colors.green.shade400, // Normal (18.5-24.9)
                  Colors.orange.shade400, // Kilolu (25-29.9)
                  Colors.red.shade400, // Obez (30+)
                ],
                stops: const [0.185, 0.50, 0.75, 1.0],
              ),
            ),
          ),

          // BMI İndikatör Ok
          Positioned(
            left: _calculateIndicatorPosition(),
            top: 10,
            child: animated
                ? TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOutBack,
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: child,
                      );
                    },
                    child: _buildIndicator(),
                  )
                : _buildIndicator(),
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator() {
    return Column(
      children: [
        Container(
          width: 4,
          height: 60,
          decoration: BoxDecoration(
            color: _getBMIColor(),
            borderRadius: BorderRadius.circular(2),
            boxShadow: [
              BoxShadow(
                color: _getBMIColor().withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: _getBMIColor(),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: _getBMIColor().withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLabels() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildLabel('Zayıf\n<18.5', Colors.blue.shade600),
        _buildLabel('Normal\n18.5-24.9', Colors.green.shade600),
        _buildLabel('Kilolu\n25-29.9', Colors.orange.shade600),
        _buildLabel('Obez\n≥30', Colors.red.shade600),
      ],
    );
  }

  Widget _buildLabel(String text, Color color) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 11,
        color: color,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildBMICategory() {
    final category = _getBMICategory();
    final message = _getBMIMessage();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getBMIColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getBMIColor().withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getBMIIcon(),
                color: _getBMIColor(),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                category,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _getBMIColor(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  double _calculateIndicatorPosition() {
    double position;

    if (bmi < 16) {
      position = 0;
    } else if (bmi < 18.5) {
      // Zayıf aralığı (16-18.5) - %18.5
      position = ((bmi - 16) / (18.5 - 16)) * 0.185 * width;
    } else if (bmi < 25) {
      // Normal aralığı (18.5-25) - %31.5
      position = 0.185 * width + ((bmi - 18.5) / (25 - 18.5)) * 0.315 * width;
    } else if (bmi < 30) {
      // Kilolu aralığı (25-30) - %25
      position = 0.50 * width + ((bmi - 25) / (30 - 25)) * 0.25 * width;
    } else {
      // Obez aralığı (30+) - %25
      if (bmi > 40) {
        position = width - 6; // Sağ kenarda bırak
      } else {
        position = 0.75 * width + ((bmi - 30) / (40 - 30)) * 0.25 * width;
      }
    }

    return position.clamp(0, width - 6);
  }

  Color _getBMIColor() {
    if (bmi < 18.5) return Colors.blue.shade600;
    if (bmi < 25) return Colors.green.shade600;
    if (bmi < 30) return Colors.orange.shade600;
    return Colors.red.shade600;
  }

  IconData _getBMIIcon() {
    if (bmi < 18.5) return Icons.trending_up;
    if (bmi < 25) return Icons.check_circle;
    if (bmi < 30) return Icons.warning;
    return Icons.priority_high;
  }

  String _getBMICategory() {
    if (bmi < 18.5) return 'Zayıf';
    if (bmi < 25) return 'Normal Kilo';
    if (bmi < 30) return 'Kilolu';
    return 'Obez';
  }

  String _getBMIMessage() {
    if (bmi < 18.5) {
      return 'Sağlıklı beslenme ve dengeli egzersiz ile ideal kilona ulaşabilirsin. Bir uzmana danışman faydalı olabilir.';
    } else if (bmi < 25) {
      return 'Tebrikler! BMI değerin sağlıklı aralıkta. Mevcut yaşam tarzını sürdürerek sağlıklı kalabilirsin.';
    } else if (bmi < 30) {
      return 'Dengeli beslenme ve düzenli egzersiz ile sağlıklı kilona ulaşabilirsin. Aşırı diyet yerine sürdürülebilir değişiklikler yap.';
    } else {
      return 'Sağlığın için uzman desteği almak önemli. Aşırı kısıtlamalar yerine sürdürülebilir yaşam değişiklikleri yap.';
    }
  }
}

// Küçük BMI Göstergesi (Dashboard için)
class BMIMiniIndicator extends StatelessWidget {
  final double bmi;
  final double size;

  const BMIMiniIndicator({
    Key? key,
    required this.bmi,
    this.size = 60,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _getBMIColor().withOpacity(0.1),
        border: Border.all(
          color: _getBMIColor(),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            bmi.toStringAsFixed(1),
            style: TextStyle(
              fontSize: size * 0.25,
              fontWeight: FontWeight.bold,
              color: _getBMIColor(),
            ),
          ),
          Text(
            'BMI',
            style: TextStyle(
              fontSize: size * 0.15,
              color: _getBMIColor(),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getBMIColor() {
    if (bmi < 18.5) return Colors.blue.shade600;
    if (bmi < 25) return Colors.green.shade600;
    if (bmi < 30) return Colors.orange.shade600;
    return Colors.red.shade600;
  }
}
