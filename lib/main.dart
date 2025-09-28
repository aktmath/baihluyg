import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

// Import screens
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/user_info_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/weight_tracking_screen.dart';
import 'screens/goal_setting_screen.dart';
import 'screens/food_search_screen.dart';
import 'screens/day_summary_screen.dart';
import 'screens/meal_detail_screen.dart';
import 'screens/exercise_screen.dart';

// Import services
import 'services/auth_service.dart';
import 'services/user_service.dart';
import 'services/daily_log_service.dart';
import 'services/ai_service.dart';

// Import theme and constants
import 'theme/app_theme.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Load environment variables (optional - eğer .env dosyası yoksa skip et)
    try {
      await dotenv.load(fileName: ".env");
    } catch (e) {
      print('Warning: .env file not found, continuing without it: $e');
    }

    // Initialize Firebase
    await Firebase.initializeApp();

    // Initialize AI Service
    try {
      await AIService.initialize();
    } catch (e) {
      print('Warning: AI Service initialization failed, continuing: $e');
    }

    runApp(MyApp());
  } catch (e) {
    print('Initialization error: $e');
    // Fallback olarak uygulamayı yine de başlat
    runApp(MyApp());
  }
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ✅ Servisler normal class'lar olduğu için Provider kullan (ChangeNotifier değil)
        Provider<AuthService>(
          create: (_) => AuthService(),
        ),
        Provider<UserService>(
          create: (_) => UserService(),
        ),
        Provider<DailyLogService>(
          create: (_) => DailyLogService(),
        ),
        // AIService singleton
        Provider<AIService>(
          create: (_) => AIService(),
        ),
      ],
      child: MaterialApp(
        title: 'Baihl Sağlıklı Yaşam',
        theme: ThemeData(
          primarySwatch: Colors.green,
          primaryColor: AppTheme
              .primaryColor, // ✅ AppColors.primary yerine AppTheme.primaryColor
          scaffoldBackgroundColor: Colors.grey.shade50,
          fontFamily: 'GoogleSans',
          appBarTheme: AppBarTheme(
            backgroundColor: AppTheme.primaryColor, // ✅ Düzeltildi
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor, // ✅ Düzeltildi
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          cardTheme: CardTheme(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        debugShowCheckedModeBanner: false,

        // Routes
        initialRoute: '/',
        routes: {
          '/': (context) => SplashScreen(),
          '/welcome': (context) => WelcomeScreen(),
          '/login': (context) => LoginScreen(),
          '/register': (context) => RegisterScreen(),
          '/user_info': (context) => UserInfoScreen(),
          '/home': (context) => HomeScreen(),
          '/profile': (context) => ProfileScreen(),
          '/settings': (context) => SettingsScreen(),
          '/weight_tracking': (context) => WeightTrackingScreen(),
          '/goal_setting': (context) => GoalSettingScreen(),
        },

        // Dynamic routes için
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/food_search':
              final args = settings.arguments as Map<String, dynamic>?;
              return MaterialPageRoute(
                builder: (context) => FoodSearchScreen(
                  mealType: args?['mealType'] ?? 'breakfast',
                  mealTitle: args?['mealTitle'], // Backward compatibility
                  selectedDate:
                      args?['selectedDate'] ?? args?['date'] ?? DateTime.now(),
                ),
              );

            case '/meal_detail':
              final args = settings.arguments as Map<String, dynamic>?;
              return MaterialPageRoute(
                builder: (context) => MealDetailScreen(
                  mealType: args?['mealType'] ?? 'breakfast',
                  foods: List<Map<String, dynamic>>.from(args?['foods'] ?? []),
                  date: args?['date'] ?? DateTime.now(),
                ),
              );

            case '/exercise':
              final args = settings.arguments as Map<String, dynamic>?;
              return MaterialPageRoute(
                builder: (context) => ExerciseScreen(
                  selectedDate: args?['selectedDate'] ?? DateTime.now(),
                  onExerciseAdded: args?['onExerciseAdded'] ?? (exercise) {},
                ),
              );

            case '/day_summary':
              final args = settings.arguments as Map<String, dynamic>?;
              return MaterialPageRoute(
                builder: (context) => DaySummaryScreen(
                  date: args?['date'] ?? DateTime.now(),
                  dailyLog: args?['dailyLog'],
                  consumedCalories: args?['consumedCalories'],
                  exerciseCalories: args?['exerciseCalories'],
                  consumedProtein: args?['consumedProtein'],
                  consumedCarbs: args?['consumedCarbs'],
                  consumedFat: args?['consumedFat'],
                ),
              );

            default:
              // 404 sayfası
              return MaterialPageRoute(
                builder: (context) => Scaffold(
                  appBar: AppBar(title: Text('Sayfa Bulunamadı')),
                  body: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Aradığınız sayfa bulunamadı',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () =>
                              Navigator.pushReplacementNamed(context, '/'),
                          child: Text('Ana Sayfaya Dön'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
          }
        },

        // Global error handling
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
            child: child!,
          );
        },

        // Error widget
        home: ErrorBoundary(
          child: SplashScreen(),
        ),
      ),
    );
  }
}

/// Global hata yönetimi widget'ı
class ErrorBoundary extends StatefulWidget {
  final Widget child;

  const ErrorBoundary({Key? key, required this.child}) : super(key: key);

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  bool hasError = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();

    // Global hata yakalayıcı
    FlutterError.onError = (FlutterErrorDetails details) {
      setState(() {
        hasError = true;
        errorMessage = details.exception.toString();
      });

      // Debug modunda hata detaylarını yazdır
      if (kDebugMode) {
        print('Flutter Error: ${details.exception}');
        print('Stack trace: ${details.stack}');
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    if (hasError) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 80,
                  color: Colors.red.shade400,
                ),
                SizedBox(height: 24),
                Text(
                  'Bir Hata Oluştu',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Uygulama beklenmedik bir hatayla karşılaştı. Lütfen uygulamayı yeniden başlatın.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
                if (kDebugMode) ...[
                  SizedBox(height: 24),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      errorMessage,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: Colors.red.shade700,
                      ),
                    ),
                  ),
                ],
                SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            hasError = false;
                            errorMessage = '';
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              AppTheme.primaryColor, // ✅ Düzeltildi
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text('Tekrar Dene'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    return widget.child;
  }
}
