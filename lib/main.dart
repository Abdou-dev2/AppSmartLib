
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/home/home_screen.dart';

// Clés pour SharedPreferences
const String kThemePrefKey = 'app_theme_mode';
const String kLocalePrefKey = 'app_locale';
const String kIsLoggedInKey = 'is_logged_in';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialiser ApiClient
  ApiClient.instance.init();

  // Vérifier si l'utilisateur est déjà connecté
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool(kIsLoggedInKey) ?? false;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatefulWidget {
  final bool isLoggedIn;

  const MyApp({super.key, required this.isLoggedIn});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode;
  late Locale _locale;
  late bool _isLoggedIn;

  @override
  void initState() {
    super.initState();
    _isLoggedIn = widget.isLoggedIn;
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final themeStr = prefs.getString(kThemePrefKey) ?? 'system';
    final localeStr = prefs.getString(kLocalePrefKey) ?? 'fr';

    setState(() {
      _themeMode = _themeModeFromString(themeStr);
      _locale = Locale(localeStr);
    });
  }

  ThemeMode _themeModeFromString(String str) {
    switch (str) {
      case 'light': return ThemeMode.light;
      case 'dark': return ThemeMode.dark;
      default: return ThemeMode.system;
    }
  }

  void onThemeChanged(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
    });
  }

  void onLocaleChanged(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  void onLoginSuccess() {
    setState(() {
      _isLoggedIn = true;
    });
  }

  void onLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kIsLoggedInKey, false);
    setState(() {
      _isLoggedIn = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BiblioSmart',
      debugShowCheckedModeBanner: false,

      // Thème
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        fontFamily: 'Poppins',
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
          color: AppColors.white,
          foregroundColor: AppColors.textPrimary,
          titleTextStyle: TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w800,
            fontSize: 18,
            color: AppColors.textPrimary,
          ),
        ),
        scaffoldBackgroundColor: AppColors.bg,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ),
        fontFamily: 'Poppins',
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
        ),
        scaffoldBackgroundColor: Colors.black,
      ),

      // Localisation
      locale: _locale,
      supportedLocales: const [
        Locale('fr', 'FR'), // Français
        Locale('ar', 'AR'), // Arabe
        Locale('en', 'US'), // Anglais
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (locale, supportedLocales) {
        // Si la langue n'est pas supportée, utiliser le français
        for (var supportedLocale in supportedLocales) {
          if (supportedLocale.languageCode == locale?.languageCode) {
            return supportedLocale;
          }
        }
        return const Locale('fr', 'FR');
      },

      // Routes
      home: _isLoggedIn
          ? HomeScreen(
        onThemeChanged: onThemeChanged,
        onLocaleChanged: onLocaleChanged,
        onLogout: onLogout,
      )
          : LoginScreen(
        onLoginSuccess: onLoginSuccess,
        onThemeChanged: onThemeChanged,
        onLocaleChanged: onLocaleChanged,
      ),
    );
  }
}
