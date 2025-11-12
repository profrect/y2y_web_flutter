import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 主题模式枚举
enum ThemeModePreference {
  light,
  dark,
  system,
}

class ThemeProvider extends ChangeNotifier {
  static final ThemeProvider _instance = ThemeProvider._internal();
  ThemeModePreference _themeMode = ThemeModePreference.system;
  late SharedPreferences _prefs;
  bool _isInitialized = false;

  factory ThemeProvider() => _instance;

  ThemeProvider._internal();

  // 亮色主题数据
  final ThemeData lightTheme = ThemeData(
    primarySwatch: Colors.blue,
    brightness: Brightness.light,
    scaffoldBackgroundColor: Colors.white,
    cardColor: Colors.white,
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.black87),
      bodyMedium: TextStyle(color: Colors.black54),
      titleLarge: TextStyle(color: Colors.black),
      titleMedium: TextStyle(color: Colors.black87),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      titleTextStyle: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
      iconTheme: IconThemeData(color: Colors.black),
      elevation: 1,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey,
      elevation: 8,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Colors.blue,
    ),
    buttonTheme: const ButtonThemeData(
      buttonColor: Colors.blue,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      filled: true,
      fillColor: Colors.grey.shade100,
    ),
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue).copyWith(
      brightness: Brightness.light,
      surface: Colors.white,
      error: Colors.red,
    ),
  );

  // 暗色主题数据
  final ThemeData darkTheme = ThemeData(
    primarySwatch: Colors.blue,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Colors.grey.shade900,
    cardColor: Colors.grey.shade800,
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white70),
      bodyMedium: TextStyle(color: Colors.white54),
      titleLarge: TextStyle(color: Colors.white),
      titleMedium: TextStyle(color: Colors.white70),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.grey.shade900,
      titleTextStyle: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
      iconTheme: const IconThemeData(color: Colors.white),
      elevation: 1,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: Colors.grey.shade900,
      selectedItemColor: Colors.blue,
      unselectedItemColor: Colors.grey.shade400,
      elevation: 8,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Colors.blue,
    ),
    buttonTheme: const ButtonThemeData(
      buttonColor: Colors.blue,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      filled: true,
      fillColor: Colors.grey.shade800,
      hintStyle: const TextStyle(color: Colors.white54),
      labelStyle: const TextStyle(color: Colors.white70),
    ),
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue).copyWith(
      brightness: Brightness.dark,
      surface: Colors.grey.shade800,
      error: Colors.red,
    ),
  );

  // 获取当前主题模式
  ThemeMode get themeMode {
    switch (_themeMode) {
      case ThemeModePreference.light:
        return ThemeMode.light;
      case ThemeModePreference.dark:
        return ThemeMode.dark;
      case ThemeModePreference.system:
        return ThemeMode.system;
    }
  }

  // 获取当前主题数据
  ThemeData get currentTheme => _themeMode == ThemeModePreference.light ? lightTheme : darkTheme;

  // 获取当前主题模式偏好
  ThemeModePreference get themeModePreference => _themeMode;

  // 初始化主题提供者
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _prefs = await SharedPreferences.getInstance();
      final savedTheme = _prefs.getString('theme_mode');
      
      if (savedTheme != null) {
        _themeMode = ThemeModePreference.values.firstWhere(
          (e) => e.toString() == 'ThemeModePreference.$savedTheme',
          orElse: () => ThemeModePreference.system,
        );
      }
      
      _isInitialized = true;
    } catch (e) {
      if (kDebugMode) {
        print('主题初始化失败: $e');
      }
    }
  }

  // 设置主题模式
  Future<void> setThemeMode(ThemeModePreference mode) async {
    _themeMode = mode;
    notifyListeners();
    
    if (_isInitialized) {
      try {
        await _prefs.setString('theme_mode', mode.name);
      } catch (e) {
        if (kDebugMode) {
          print('保存主题设置失败: $e');
        }
      }
    }
  }

  // 切换主题模式（亮/暗/系统）
  Future<void> toggleThemeMode() async {
    ThemeModePreference nextMode;
    
    switch (_themeMode) {
      case ThemeModePreference.light:
        nextMode = ThemeModePreference.dark;
        break;
      case ThemeModePreference.dark:
        nextMode = ThemeModePreference.system;
        break;
      case ThemeModePreference.system:
        nextMode = ThemeModePreference.light;
        break;
    }
    
    await setThemeMode(nextMode);
  }

  // 检查是否为暗色主题
  bool isDarkMode(BuildContext context) {
    switch (_themeMode) {
      case ThemeModePreference.light:
        return false;
      case ThemeModePreference.dark:
        return true;
      case ThemeModePreference.system:
        return MediaQuery.of(context).platformBrightness == Brightness.dark;
    }
  }

  // 获取主题相关的颜色
  Color getPrimaryColor() => _themeMode == ThemeModePreference.light ? Colors.blue : Colors.blue;
  Color getSecondaryColor() => _themeMode == ThemeModePreference.light ? Colors.pink : Colors.pink.shade300;
  Color getBackgroundColor() => _themeMode == ThemeModePreference.light ? Colors.white : Colors.grey.shade900;
  Color getCardColor() => _themeMode == ThemeModePreference.light ? Colors.white : Colors.grey.shade800;
  Color getTextColor() => _themeMode == ThemeModePreference.light ? Colors.black : Colors.white;
  Color getSubTextColor() => _themeMode == ThemeModePreference.light ? Colors.black54 : Colors.white54;
  Color getBorderColor() => _themeMode == ThemeModePreference.light ? Colors.grey.shade300 : Colors.grey.shade700;
}
