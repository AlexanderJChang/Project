import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:simpleprojectone/pages/chat_bot.dart';
import 'package:simpleprojectone/pages/email_verification.dart';
import 'package:simpleprojectone/pages/explore_page.dart';
import 'package:simpleprojectone/pages/home.dart';
import 'package:simpleprojectone/pages/learning/ai_courses_page.dart';
import 'package:simpleprojectone/pages/learning/learning_page.dart';
import 'package:simpleprojectone/pages/lessons/lessons_page.dart';
import 'package:simpleprojectone/pages/loading.dart';
import 'package:simpleprojectone/pages/login.dart';
import 'package:simpleprojectone/pages/onboarding_page.dart';
import 'package:simpleprojectone/pages/profile.dart';
import 'package:simpleprojectone/pages/settings.dart';
import 'package:simpleprojectone/pages/signup.dart';
import 'package:simpleprojectone/pages/welcome.dart';
import 'firebase_options.dart';
import 'package:dart_openai/dart_openai.dart';
import 'package:simpleprojectone/utilities/services/theme_options.dart';
import 'package:simpleprojectone/utilities/services/theme_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: ".env");
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Initialize OpenAI
    OpenAI.apiKey = dotenv.env['OPENAI_API_KEY'] ?? '';

    // Load saved theme before running the app
    final isDarkMode = await ThemeService.getThemeMode();
    final themeMode = ThemeService.getThemeModeFromBool(isDarkMode);

    runApp(MyApp(initialThemeMode: themeMode));
  } catch (e) {
    print("Initialization error: $e");
  }
}

class MyApp extends StatefulWidget {
  final ThemeMode initialThemeMode;

  const MyApp({super.key, required this.initialThemeMode});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialThemeMode;
    _syncThemeFromFirestore();
  }

  Future<void> _syncThemeFromFirestore() async {
    try {
      final firestoreIsDarkMode = await ThemeService.loadFromFirestore();
      if (firestoreIsDarkMode != null) {
        final firestoreThemeMode = ThemeService.getThemeModeFromBool(firestoreIsDarkMode);
        if (firestoreThemeMode != _themeMode) {
          setState(() {
            _themeMode = firestoreThemeMode;
          });
          // Update local storage to match Firestore
          await ThemeService.saveThemeMode(firestoreIsDarkMode);
        }
      }
    } catch (e) {
      print('Error syncing theme from Firestore: $e');
    }
  }

  void changeTheme(ThemeMode themeMode) {
    final isDarkMode = themeMode == ThemeMode.dark;
    setState(() {
      _themeMode = themeMode;
    });
    ThemeService.saveThemeMode(isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Learning Hub',
      debugShowCheckedModeBanner: false,
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: _themeMode,
      // Start with loading screen
      initialRoute: '/loading',
      routes: {
        '/loading': (context) => const LoadingScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const SignupPage(),
        '/home': (context) => HomePage(
          onThemeChanged: changeTheme,
          currentTheme: _themeMode,
        ),
        '/chatbot': (context) => const ChatScreen(),
        '/onboarding': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as String?;
          return OnboardingPage(email: args ?? '');
        },
        '/learning': (context) => LearningPage(),
        'explore': (context) => ExplorePage(),
        '/lessons': (context) => const LessonsPage(),
        '/profile': (context) => const ProfilePage(),
        '/settings': (context) => SettingsPage(
          onThemeChanged: changeTheme,
          currentTheme: _themeMode,
        ),
        '/verification': (context) =>  EmailVerificationScreen(),
        '/ai-basics': (context) => AICoursePage(courseId: 'basics'),
        '/chatbots': (context) => AICoursePage(courseId: 'chatbots'),
      },
    );
  }
}