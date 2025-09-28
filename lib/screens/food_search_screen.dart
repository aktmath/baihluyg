import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/ai_service.dart';
import '../services/nutrition_service.dart';
import '../models/food_model.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../widgets/food_item_card.dart';

class FoodSearchScreen extends StatefulWidget {
  final String mealType;
  final String mealTitle;

  const FoodSearchScreen({
    Key? key,
    required this.mealType,
    required this.mealTitle,
  }) : super(key: key);

  @override
  _FoodSearchScreenState createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends State<FoodSearchScreen>
    with TickerProviderStateMixin {
  final _searchController = TextEditingController();
  final _amountController = TextEditingController();
  final _scrollController = ScrollController();

  late TabController _tabController;

  List<FoodModel> _searchResults = [];
  List<FoodModel> _recentFoods = [];
  List<FoodModel> _favoriteFoods = [];
  List<String> _aiSuggestions = [];
  FoodModel? _selectedFood;

  bool _isSearching = false;
  bool _isLoadingAI = false;
  bool _showNutritionDetails = false;
  String _selectedUnit = 'gram';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadInitialData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _amountController.dispose();
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    await _loadRecentFoods();
    await _loadFavoriteFoods();
    await _loadDefaultFoods();
    _generateAISuggestions();
  }

  Future<void> _loadRecentFoods() async {
    // TODO: Load from local storage or Firestore
    // For now, using sample data
    setState(() {
      _recentFoods = [
        FoodModel(
          id: '1',
          name: 'Tavuk Göğsü',
          caloriesPer100g: 165,
          proteinPer100g: 31.0,
          carbsPer100g: 0.0,
          fatPer100g: 3.6,
          unit: 'gram',
          category: 'Et ve Alternatifi',
        ),
        FoodModel(
          id: '2',
          name: 'Yumurta',
          caloriesPer100g: 155,
          proteinPer100g: 13.0,
          carbsPer100g: 1.1,
          fatPer100g: 11.0,
          unit: 'adet',
          category: 'Et ve Alternatifi',
          servingSize: 60,
        ),
      ];
    });
  }

  Future<void> _loadFavoriteFoods() async {
    // TODO: Load user favorites from Firestore
    setState(() {
      _favoriteFoods = [
        FoodModel(
          id: '3',
          name: 'Yulaf Ezmesi',
          caloriesPer100g: 389,
          proteinPer100g: 16.9,
          carbsPer100g: 66.3,
          fatPer100g: 6.9,
          unit: 'gram',
          category: 'Tahıllar',
        ),
      ];
    });
  }

  Future<void> _loadDefaultFoods() async {
    // Load from constants.dart default foods
    List<FoodModel> defaultFoods = [];
    AppConstants.defaultFoods.forEach((name, data) {
      defaultFoods.add(FoodModel(
        id: name.replaceAll(' ', '_').toLowerCase(),
        name: name,
        caloriesPer100g: data['calories'],
        proteinPer100g: data['protein'].toDouble(),
        carbsPer100g: data['carbs'].toDouble(),
        fatPer100g: data['fat'].toDouble(),
        unit: data['unit'],
        category: _getCategoryForFood(name),
        servingSize: data['serving_size']?.toDouble(),
      ));
    });

    setState(() {
      _searchResults = defaultFoods;
    });
  }

  String _getCategoryForFood(String foodName) {
    String lowerName = foodName.toLowerCase();
    if (lowerName.contains('tavuk') ||
        lowerName.contains('et') ||
        lowerName.contains('yumurta')) {
      return 'Et ve Alternatifi';
    } else if (lowerName.contains('süt') ||
        lowerName.contains('peynir') ||
        lowerName.contains('yoğurt')) {
      return 'Süt ve Ürünleri';
    } else if (lowerName.contains('ekmek') ||
        lowerName.contains('pilav') ||
        lowerName.contains('makarna')) {
      return 'Tahıllar';
    } else if (lowerName.contains('elma') ||
        lowerName.contains('muz') ||
        lowerName.contains('meyve')) {
      return 'Meyveler';
    } else if (lowerName.contains('domates') ||
        lowerName.contains('salatalık') ||
        lowerName.contains('sebze')) {
      return 'Sebzeler';
    } else if (lowerName.contains('yağ') || lowerName.contains('tereyağ')) {
      return 'Yağlar';
    }
    return 'Diğer';
  }

  Future<void> _searchFoods(String query) async {
    if (query.trim().isEmpty) {
      await _loadDefaultFoods();
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      // Simple text search in default foods
      List<FoodModel> results = [];
      AppConstants.defaultFoods.forEach((name, data) {
        if (name.toLowerCase().contains(query.toLowerCase())) {
          results.add(FoodModel(
            id: name.replaceAll(' ', '_').toLowerCase(),
            name: name,
            caloriesPer100g: data['calories'],
            proteinPer100g: data['protein'].toDouble(),
            carbsPer100g: data['carbs'].toDouble(),
            fatPer100g: data['fat'].toDouble(),
            unit: data['unit'],
            category: _getCategoryForFood(name),
            servingSize: data['serving_size']?.toDouble(),
          ));
        }
      });

      // TODO: Add external food API search here

      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _isSearching = false;
      });
      _showErrorMessage('Arama yapılırken hata oluştu');
    }
  }

  Future<void> _generateAISuggestions() async {
    setState(() {
      _isLoadingAI = true;
    });

    try {
      List<String> suggestions = await AIService.generateFoodSuggestions(
        missingProtein: 20.0, // TODO: Calculate from daily targets
        missingCarbs: 50.0,
        missingFat: 15.0,
        missingCalories: 300,
        mealType: widget.mealType,
      );

      setState(() {
        _aiSuggestions = suggestions;
        _isLoadingAI = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingAI = false;
      });
    }
  }

  void _selectFood(FoodModel food) {
    setState(() {
      _selectedFood = food;
      _selectedUnit = food.unit;
      _showNutritionDetails = true;

      // Set default amount based on food type
      if (food.unit == 'adet' && food.servingSize != null) {
        _amountController.text = '1';
      } else {
        _amountController.text = '100';
      }
    });

    // Scroll to bottom to show details
    Future.delayed(Duration(milliseconds: 300), () {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 500),
        curve: Curves.easeOut,
      );
    });
  }

  void _addFoodToMeal() {
    if (_selectedFood == null || _amountController.text.isEmpty) return;

    double amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) {
      _showErrorMessage('Geçerli bir miktar girin');
      return;
    }

    // Calculate nutrition based on amount
    double multiplier;
    if (_selectedFood!.unit == 'adet' && _selectedFood!.servingSize != null) {
      multiplier = (amount * _selectedFood!.servingSize!) / 100;
    } else {
      multiplier = amount / 100;
    }

    int calories = (_selectedFood!.caloriesPer100g * multiplier).round();
    double protein = _selectedFood!.proteinPer100g * multiplier;
    double carbs = _selectedFood!.carbsPer100g * multiplier;
    double fat = _selectedFood!.fatPer100g * multiplier;

    // TODO: Save to daily log

    Navigator.of(context).pop({
      'food': _selectedFood,
      'amount': amount,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
    });

    _showSuccessMessage(
        '${_selectedFood!.name} ${widget.mealTitle} öğününe eklendi');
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
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.mealTitle} Ekle'),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: Container(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Yiyecek arayın (örn: tavuk, yumurta, pilav)',
                prefixIcon: Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _loadDefaultFoods();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              ),
              onChanged: (query) {
                _searchFoods(query);
              },
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Tab Bar
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.primaryColor,
              unselectedLabelColor: AppTheme.textSecondary,
              indicatorColor: AppTheme.primaryColor,
              tabs: [
                Tab(text: 'Tümü'),
                Tab(text: 'Son Kullanılan'),
                Tab(text: 'Favoriler'),
                Tab(text: 'AI Önerileri'),
              ],
            ),
          ),

          // Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSearchResults(),
                _buildRecentFoods(),
                _buildFavoriteFoods(),
                _buildAISuggestions(),
              ],
            ),
          ),

          // Selected Food Details
          if (_showNutritionDetails && _selectedFood != null)
            _buildNutritionDetails(),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isSearching) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Yiyecekler aranıyor...'),
          ],
        ),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: AppTheme.textHint,
            ),
            SizedBox(height: 16),
            Text(
              'Yiyecek bulunamadı',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 8),
            Text(
              'Farklı bir kelime deneyin',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.all(16),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        FoodModel food = _searchResults[index];
        return FoodItemCard(
          food: food,
          onTap: () => _selectFood(food),
          isSelected: _selectedFood?.id == food.id,
        );
      },
    );
  }

  Widget _buildRecentFoods() {
    if (_recentFoods.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history,
              size: 64,
              color: AppTheme.textHint,
            ),
            SizedBox(height: 16),
            Text(
              'Henüz kayıt yok',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 8),
            Text(
              'Eklediğiniz yiyecekler burada görünecek',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: _recentFoods.length,
      itemBuilder: (context, index) {
        FoodModel food = _recentFoods[index];
        return FoodItemCard(
          food: food,
          onTap: () => _selectFood(food),
          isSelected: _selectedFood?.id == food.id,
          showLastUsed: true,
        );
      },
    );
  }

  Widget _buildFavoriteFoods() {
    if (_favoriteFoods.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 64,
              color: AppTheme.textHint,
            ),
            SizedBox(height: 16),
            Text(
              'Henüz favori yok',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 8),
            Text(
              'Sık kullandığınız yiyecekleri favorilere ekleyin',
              style: TextStyle(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: _favoriteFoods.length,
      itemBuilder: (context, index) {
        FoodModel food = _favoriteFoods[index];
        return FoodItemCard(
          food: food,
          onTap: () => _selectFood(food),
          isSelected: _selectedFood?.id == food.id,
          isFavorite: true,
        );
      },
    );
  }

  Widget _buildAISuggestions() {
    if (_isLoadingAI) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('AI önerileri hazırlanıyor...'),
          ],
        ),
      );
    }

    if (_aiSuggestions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.psychology,
              size: 64,
              color: AppTheme.textHint,
            ),
            SizedBox(height: 16),
            Text(
              'AI önerileri yok',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 8),
            Text(
              'Günlük beslenmeniz tamamlandıktan sonra öneriler görünecek',
              style: TextStyle(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: _aiSuggestions.length,
      itemBuilder: (context, index) {
        String suggestion = _aiSuggestions[index];
        return Card(
          margin: EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.psychology,
                color: AppTheme.primaryColor,
                size: 20,
              ),
            ),
            title: Text(
              suggestion,
              style: TextStyle(fontSize: 14),
            ),
            trailing: Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Parse AI suggestion and search for the food
              String foodName = suggestion.split(' ')[0];
              _searchController.text = foodName;
              _searchFoods(foodName);
              _tabController.animateTo(0); // Switch to search tab
            },
          ),
        );
      },
    );
  }

  Widget _buildNutritionDetails() {
    if (_selectedFood == null) return SizedBox.shrink();

    double amount = double.tryParse(_amountController.text) ?? 0;
    double multiplier = 0;

    if (amount > 0) {
      if (_selectedFood!.unit == 'adet' && _selectedFood!.servingSize != null) {
        multiplier = (amount * _selectedFood!.servingSize!) / 100;
      } else {
        multiplier = amount / 100;
      }
    }

    int calories = (multiplier * _selectedFood!.caloriesPer100g).round();
    double protein = multiplier * _selectedFood!.proteinPer100g;
    double carbs = multiplier * _selectedFood!.carbsPer100g;
    double fat = multiplier * _selectedFood!.fatPer100g;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedFood!.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        _selectedFood!.category,
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _showNutritionDetails = false;
                      _selectedFood = null;
                    });
                  },
                  icon: Icon(Icons.close),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Miktar',
                      suffixText: _selectedUnit,
                    ),
                    onChanged: (value) {
                      setState(() {}); // Rebuild to update nutrition values
                    },
                  ),
                ),
                SizedBox(width: 16),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$calories',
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
                ),
              ],
            ),
            if (amount > 0) ...[
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNutrientInfo(
                      'Protein', protein, 'g', Color(0xFF4CAF50)),
                  _buildNutrientInfo('Karb', carbs, 'g', Color(0xFF2196F3)),
                  _buildNutrientInfo('Yağ', fat, 'g', Color(0xFFFF9800)),
                ],
              ),
            ],
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: amount > 0 ? _addFoodToMeal : null,
                child: Text(
                  'Öğüne Ekle',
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
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientInfo(
      String name, double value, String unit, Color color) {
    return Column(
      children: [
        Text(
          value.toStringAsFixed(1),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          '$name ($unit)',
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
