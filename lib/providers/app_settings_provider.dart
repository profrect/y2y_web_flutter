import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettingsProvider extends ChangeNotifier {
  static final AppSettingsProvider _instance = AppSettingsProvider._internal();
  late SharedPreferences _prefs;
  bool _isInitialized = false;

  // 通知设置
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _promotionalNotifications = false;
  
  // 语言设置
  String _languageCode = 'zh_CN';
  
  // 其他设置
  bool _biometricAuth = false;
  bool _autoPlayVideos = false;
  bool _highQualityImages = true;

  factory AppSettingsProvider() => _instance;

  AppSettingsProvider._internal();

  // 获取器
  bool get pushNotifications => _pushNotifications;
  bool get emailNotifications => _emailNotifications;
  bool get promotionalNotifications => _promotionalNotifications;
  String get languageCode => _languageCode;
  bool get biometricAuth => _biometricAuth;
  bool get autoPlayVideos => _autoPlayVideos;
  bool get highQualityImages => _highQualityImages;

  // 初始化设置提供者
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _prefs = await SharedPreferences.getInstance();
      
      // 加载通知设置
      _pushNotifications = _prefs.getBool('push_notifications') ?? true;
      _emailNotifications = _prefs.getBool('email_notifications') ?? true;
      _promotionalNotifications = _prefs.getBool('promotional_notifications') ?? false;
      
      // 加载语言设置
      _languageCode = _prefs.getString('language_code') ?? 'zh_CN';
      
      // 加载其他设置
      _biometricAuth = _prefs.getBool('biometric_auth') ?? false;
      _autoPlayVideos = _prefs.getBool('auto_play_videos') ?? false;
      _highQualityImages = _prefs.getBool('high_quality_images') ?? true;
      
      _isInitialized = true;
    } catch (e) {
      if (kDebugMode) {
        print('应用设置初始化失败: $e');
      }
    }
  }

  // 更新推送通知设置
  Future<void> setPushNotifications(bool enabled) async {
    _pushNotifications = enabled;
    notifyListeners();
    
    if (_isInitialized) {
      try {
        await _prefs.setBool('push_notifications', enabled);
      } catch (e) {
        if (kDebugMode) {
          print('保存推送通知设置失败: $e');
        }
      }
    }
  }

  // 更新邮件通知设置
  Future<void> setEmailNotifications(bool enabled) async {
    _emailNotifications = enabled;
    notifyListeners();
    
    if (_isInitialized) {
      try {
        await _prefs.setBool('email_notifications', enabled);
      } catch (e) {
        if (kDebugMode) {
          print('保存邮件通知设置失败: $e');
        }
      }
    }
  }

  // 更新促销通知设置
  Future<void> setPromotionalNotifications(bool enabled) async {
    _promotionalNotifications = enabled;
    notifyListeners();
    
    if (_isInitialized) {
      try {
        await _prefs.setBool('promotional_notifications', enabled);
      } catch (e) {
        if (kDebugMode) {
          print('保存促销通知设置失败: $e');
        }
      }
    }
  }

  // 更新语言设置
  Future<void> setLanguage(String languageCode) async {
    _languageCode = languageCode;
    notifyListeners();
    
    if (_isInitialized) {
      try {
        await _prefs.setString('language_code', languageCode);
      } catch (e) {
        if (kDebugMode) {
          print('保存语言设置失败: $e');
        }
      }
    }
  }

  // 更新生物识别认证设置
  Future<void> setBiometricAuth(bool enabled) async {
    _biometricAuth = enabled;
    notifyListeners();
    
    if (_isInitialized) {
      try {
        await _prefs.setBool('biometric_auth', enabled);
      } catch (e) {
        if (kDebugMode) {
          print('保存生物识别设置失败: $e');
        }
      }
    }
  }

  // 更新自动播放视频设置
  Future<void> setAutoPlayVideos(bool enabled) async {
    _autoPlayVideos = enabled;
    notifyListeners();
    
    if (_isInitialized) {
      try {
        await _prefs.setBool('auto_play_videos', enabled);
      } catch (e) {
        if (kDebugMode) {
          print('保存自动播放设置失败: $e');
        }
      }
    }
  }

  // 更新高质量图片设置
  Future<void> setHighQualityImages(bool enabled) async {
    _highQualityImages = enabled;
    notifyListeners();
    
    if (_isInitialized) {
      try {
        await _prefs.setBool('high_quality_images', enabled);
      } catch (e) {
        if (kDebugMode) {
          print('保存图片质量设置失败: $e');
        }
      }
    }
  }

  // 重置所有设置为默认值
  Future<void> resetToDefaults() async {
    _pushNotifications = true;
    _emailNotifications = true;
    _promotionalNotifications = false;
    _languageCode = 'zh_CN';
    _biometricAuth = false;
    _autoPlayVideos = false;
    _highQualityImages = true;
    
    notifyListeners();
    
    if (_isInitialized) {
      try {
        await _prefs.setBool('push_notifications', true);
        await _prefs.setBool('email_notifications', true);
        await _prefs.setBool('promotional_notifications', false);
        await _prefs.setString('language_code', 'zh_CN');
        await _prefs.setBool('biometric_auth', false);
        await _prefs.setBool('auto_play_videos', false);
        await _prefs.setBool('high_quality_images', true);
      } catch (e) {
        if (kDebugMode) {
          print('重置设置失败: $e');
        }
      }
    }
  }

  // 获取可用语言列表
  List<Map<String, String>> getAvailableLanguages() {
    return [
      {'code': 'zh_CN', 'name': '简体中文'},
      {'code': 'en_US', 'name': 'English (US)'},
    ];
  }

  // 获取当前语言名称
  String getCurrentLanguageName() {
    final languages = getAvailableLanguages();
    final language = languages.firstWhere(
      (lang) => lang['code'] == _languageCode,
      orElse: () => {'code': 'zh_CN', 'name': '简体中文'},
    );
    return language['name']!;
  }

  // 切换设置项（布尔值切换）
  Future<void> toggleSetting(String settingKey) async {
    switch (settingKey) {
      case 'push_notifications':
        await setPushNotifications(!_pushNotifications);
        break;
      case 'email_notifications':
        await setEmailNotifications(!_emailNotifications);
        break;
      case 'promotional_notifications':
        await setPromotionalNotifications(!_promotionalNotifications);
        break;
      case 'biometric_auth':
        await setBiometricAuth(!_biometricAuth);
        break;
      case 'auto_play_videos':
        await setAutoPlayVideos(!_autoPlayVideos);
        break;
      case 'high_quality_images':
        await setHighQualityImages(!_highQualityImages);
        break;
      default:
        if (kDebugMode) {
          print('未知的设置项: $settingKey');
        }
    }
  }

  // 应用设置变更
  void applySettings() {
    // 在这里可以添加需要在设置变更后应用的逻辑
    // 例如：重新加载资源、应用新的本地化等
    notifyListeners();
  }

  // 获取设置摘要信息
  Map<String, dynamic> getSettingsSummary() {
    return {
      'theme': '已配置',
      'notifications': _pushNotifications ? '已开启' : '已关闭',
      'language': getCurrentLanguageName(),
      'storage': '已优化',
    };
  }
}
