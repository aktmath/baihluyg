import 'package:flutter/material.dart';
import '../models/daily_log_model.dart';
import '../services/daily_log_service.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class ExerciseScreen extends StatefulWidget {
  final DateTime selectedDate;
  final Function(Exercise) onExerciseAdded;

  const ExerciseScreen({
    Key? key,
    required this.selectedDate,
    required this.onExerciseAdded,
  }) : super(key: key);

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _durationController = TextEditingController();
  final _caloriesController = TextEditingController();

  String _selectedType = 'Kardiyo';
  int _selectedIntensity = 1;
  bool _isCalculatingCalories = false;

  final List<String> _exerciseTypes = [
    'Kardiyo',
    'Güç',
    'Esneklik',
    'Spor',
    'Diğer'
  ];

  final List<Map<String, dynamic>> _commonExercises = [
    {'name': 'Yürüyüş (Normal)', 'calories': 4, 'type': 'Kardiyo'},
    {'name': 'Yürüyüş (Hızlı)', 'calories': 6, 'type': 'Kardiyo'},
    {'name': 'Koşu (Orta)', 'calories': 10, 'type': 'Kardiyo'},
    {'name': 'Koşu (Hızlı)', 'calories': 14, 'type': 'Kardiyo'},
    {'name': 'Bisiklet (Normal)', 'calories': 8, 'type': 'Kardiyo'},
    {'name': 'Bisiklet (Hızlı)', 'calories': 12, 'type': 'Kardiyo'},
    {'name': 'Yüzme', 'calories': 11, 'type': 'Kardiyo'},
    {'name': 'Ağırlık Antrenmanı', 'calories': 6, 'type': 'Güç'},
    {'name': 'Yoga', 'calories': 3, 'type': 'Esneklik'},
    {'name': 'Pilates', 'calories': 4, 'type': 'Esneklik'},
    {'name': 'Futbol', 'calories': 7, 'type': 'Spor'},
    {'name': 'Basketbol', 'calories': 8, 'type': 'Spor'},
    {'name': 'Tenis', 'calories': 7, 'type': 'Spor'},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  void _selectCommonExercise(Map<String, dynamic> exercise) {
    setState(() {
      _nameController.text = exercise['name'];
      _selectedType = exercise['type'];
    });
    _calculateCalories();
  }

  void _calculateCalories() {
    if (_durationController.text.isNotEmpty) {
      final duration = int.tryParse(_durationController.text) ?? 0;
      final selectedExercise = _commonExercises.firstWhere(
        (ex) => ex['name'] == _nameController.text,
        orElse: () => {'calories': 5}, // Varsayılan değer
      );

      final baseCalories = selectedExercise['calories'] as int;
      final calculatedCalories =
          (duration * baseCalories * _selectedIntensity * 0.8).round();

      setState(() {
        _caloriesController.text = calculatedCalories.toString();
      });
    }
  }

  Future<void> _addExercise() async {
    if (!_formKey.currentState!.validate()) return;

    final exercise = Exercise(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      type: _selectedType,
      duration: int.parse(_durationController.text),
      caloriesBurned: int.parse(_caloriesController.text),
      intensity: _selectedIntensity,
      date: widget.selectedDate,
    );

    try {
      await DailyLogService().addExercise(widget.selectedDate, exercise);
      widget.onExerciseAdded(exercise);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${exercise.name} egzersizi eklendi!'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Egzersiz eklenirken hata oluştu: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Egzersiz Ekle'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hızlı Seçenekler
                    Text(
                      'Popüler Egzersizler',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _commonExercises.length,
                        itemBuilder: (context, index) {
                          final exercise = _commonExercises[index];
                          final isSelected =
                              _nameController.text == exercise['name'];

                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => _selectCommonExercise(exercise),
                              child: Container(
                                width: 120,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary.withOpacity(0.1)
                                      : Colors.white,
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.lightGrey,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _getExerciseIcon(exercise['type']),
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.darkGrey,
                                      size: 28,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      exercise['name'],
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: isSelected
                                            ? AppColors.primary
                                            : AppColors.darkGrey,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '${exercise['calories']} kal/dk',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: AppColors.mediumGrey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Egzersiz Bilgileri
                    CustomTextField(
                      controller: _nameController,
                      label: 'Egzersiz Adı',
                      hintText: 'Örn: Koşu, Yüzme, Yoga',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Egzersiz adı gerekli';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Egzersiz Türü
                    Text('Egzersiz Türü',
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.lightGrey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedType,
                          isExpanded: true,
                          items: _exerciseTypes.map((type) {
                            return DropdownMenuItem(
                              value: type,
                              child: Row(
                                children: [
                                  Icon(_getExerciseIcon(type), size: 20),
                                  const SizedBox(width: 8),
                                  Text(type),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedType = value!;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Süre ve Yoğunluk
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _durationController,
                            label: 'Süre (dakika)',
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Süre gerekli';
                              }
                              final duration = int.tryParse(value);
                              if (duration == null || duration <= 0) {
                                return 'Geçerli süre girin';
                              }
                              return null;
                            },
                            onChanged: (value) => _calculateCalories(),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Yoğunluk',
                                  style:
                                      Theme.of(context).textTheme.titleSmall),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  border:
                                      Border.all(color: AppColors.lightGrey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('Düşük',
                                            style: TextStyle(fontSize: 12)),
                                        Text('Yüksek',
                                            style: TextStyle(fontSize: 12)),
                                      ],
                                    ),
                                    Slider(
                                      value: _selectedIntensity.toDouble(),
                                      min: 1,
                                      max: 3,
                                      divisions: 2,
                                      activeColor: AppColors.primary,
                                      onChanged: (value) {
                                        setState(() {
                                          _selectedIntensity = value.round();
                                        });
                                        _calculateCalories();
                                      },
                                    ),
                                    Text(
                                      _getIntensityText(_selectedIntensity),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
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

                    const SizedBox(height: 16),

                    // Yakılan Kalori
                    CustomTextField(
                      controller: _caloriesController,
                      label: 'Yakılan Kalori',
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Yakılan kalori gerekli';
                        }
                        final calories = int.tryParse(value);
                        if (calories == null || calories <= 0) {
                          return 'Geçerli kalori girin';
                        }
                        return null;
                      },
                      suffixIcon: IconButton(
                        icon: Icon(Icons.calculate, color: AppColors.primary),
                        onPressed: _calculateCalories,
                        tooltip: 'Otomatik hesapla',
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Bilgi Kartı
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.info.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border:
                            Border.all(color: AppColors.info.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline,
                              color: AppColors.info, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Kalori hesaplaması yaklaşık değerlerdir. '
                              'Kişisel faktörlere göre değişiklik gösterebilir.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.info,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Alt Buton
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: CustomButton(
                  text: 'Egzersiz Ekle',
                  onPressed: _addExercise,
                  icon: Icons.add,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getExerciseIcon(String type) {
    switch (type) {
      case 'Kardiyo':
        return Icons.directions_run;
      case 'Güç':
        return Icons.fitness_center;
      case 'Esneklik':
        return Icons.self_improvement;
      case 'Spor':
        return Icons.sports;
      default:
        return Icons.local_activity;
    }
  }

  String _getIntensityText(int intensity) {
    switch (intensity) {
      case 1:
        return 'Düşük';
      case 2:
        return 'Orta';
      case 3:
        return 'Yüksek';
      default:
        return 'Orta';
    }
  }
}
