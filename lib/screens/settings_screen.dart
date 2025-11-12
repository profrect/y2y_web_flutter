import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/app_settings_provider.dart';
import '../services/performance_service.dart';
import '../providers/auth_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final PerformanceService _performanceService = PerformanceService();
  bool _isLoading = false;
  bool _networkQuality = true;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _performanceService.initialize();
    _checkNetworkQuality();
  }

  Future<void> _checkNetworkQuality() async {
    _networkQuality = await _performanceService.checkNetworkQuality();
    setState(() {});
  }

  Future<void> _clearCache() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _performanceService.clearCache();
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('缓存清理成功')),
      );
    } catch (error) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('缓存清理失败: $error')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确定要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              final authProvider = Provider.of<AuthProvider>(ctx, listen: false);
              authProvider.logout();
              Navigator.of(ctx).pop();
              // ignore: use_build_context_synchronously
              Future.microtask(() => Navigator.of(context).pushReplacementNamed('/login'));
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: _buildSettingsList(context),
    );
  }

  Widget _buildSettingsList(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isLoggedIn = authProvider.isLoggedIn;
    return ListView(
      children: [
        _buildThemeSection(context),
        _buildNotificationSection(context),
        _buildGeneralSettingsSection(context),
          _buildSectionTitle('性能优化'),
          _buildSettingItem(
            '清理缓存',
            '移除已缓存的图片和数据',
            _isLoading ? const CircularProgressIndicator() : const Icon(Icons.clear_all),
            onTap: _clearCache,
          ),
          _buildSettingItem(
            '网络状态',
            _networkQuality ? '网络连接良好' : '网络连接较差',
            Icon(
              _networkQuality ? Icons.signal_wifi_4_bar : Icons.signal_wifi_connected_no_internet_4,
              color: _networkQuality ? Colors.green : Colors.red,
            ),
            onTap: _checkNetworkQuality,
          ),
          
          _buildSectionTitle('账户设置'),
          if (isLoggedIn) ...[
            _buildSettingItem(
              '个人资料',
              '查看和编辑个人信息',
              const Icon(Icons.person),
              onTap: () {
                // 跳转到个人资料页面
              },
            ),
            _buildSettingItem(
              '地址管理',
              '管理收货地址',
              const Icon(Icons.location_on),
              onTap: () {
                // 跳转到地址管理页面
              },
            ),
          ] else
            _buildSettingItem(
              '登录/注册',
              '登录以使用更多功能',
              const Icon(Icons.login),
              onTap: () {
                Navigator.of(context).pushNamed('/login');
              },
            ),
          
          _buildSectionTitle('通用设置'),
          _buildSettingItem(
            '通知设置',
            '管理应用通知',
            const Icon(Icons.notifications),
            onTap: () {
              // 跳转到通知设置页面
            },
          ),
          _buildSettingItem(
            '隐私政策',
            '查看隐私政策',
            const Icon(Icons.privacy_tip),
            onTap: () {
              // 跳转到隐私政策页面
            },
          ),
          _buildSettingItem(
            '用户协议',
            '查看用户协议',
            const Icon(Icons.description),
            onTap: () {
              // 跳转到用户协议页面
            },
          ),
          _buildSettingItem(
            '关于我们',
            'Y2Y商城 v1.0.0',
            const Icon(Icons.info),
            onTap: () {
              // 显示关于信息
            },
          ),
          
          if (isLoggedIn)
            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: _logout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('退出登录', style: TextStyle(fontSize: 16)),
              ),
            ),
        ]
      );
  }

  Widget _buildThemeSection(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final currentMode = themeProvider.themeModePreference;
    
    return Card(
      margin: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              '外观设置',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Divider(),
          ListTile(
            title: Text('主题模式'),
            subtitle: Text(
              currentMode == ThemeModePreference.light
                  ? '浅色模式'
                  : currentMode == ThemeModePreference.dark
                      ? '深色模式'
                      : '跟随系统',
            ),
            leading: Icon(
              currentMode == ThemeModePreference.light
                  ? Icons.wb_sunny
                  : currentMode == ThemeModePreference.dark
                      ? Icons.nightlight_round
                      : Icons.settings_system_daydream,
            ),
            trailing: Icon(Icons.chevron_right),
            onTap: () => _showThemeOptions(context),
          ),
        ],
      ),
    );
  }

  void _showThemeOptions(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  '选择主题模式',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.wb_sunny),
                title: Text('浅色模式'),
                trailing: themeProvider.themeModePreference == ThemeModePreference.light
                    ? Icon(Icons.check, color: Colors.blue)
                    : null,
                onTap: () async {
                  await themeProvider.setThemeMode(ThemeModePreference.light);
                  // ignore: use_build_context_synchronously
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.nightlight_round),
                title: Text('深色模式'),
                trailing: themeProvider.themeModePreference == ThemeModePreference.dark
                    ? Icon(Icons.check, color: Colors.blue)
                    : null,
                onTap: () async {
                  await themeProvider.setThemeMode(ThemeModePreference.dark);
                  // ignore: use_build_context_synchronously
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: Icon(Icons.settings_system_daydream),
                title: Text('跟随系统'),
                trailing: themeProvider.themeModePreference == ThemeModePreference.system
                    ? Icon(Icons.check, color: Colors.blue)
                    : null,
                onTap: () async {
                  await themeProvider.setThemeMode(ThemeModePreference.system);
                  // ignore: use_build_context_synchronously
                  Navigator.pop(context);
                },
              ),
              SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildSettingItem(String title, String subtitle, Widget rightWidget, {Function()? onTap}) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: rightWidget,
      onTap: onTap,
    );
  }

  Widget _buildNotificationSection(BuildContext context) {
    final settingsProvider = Provider.of<AppSettingsProvider>(context);
    
    return Card(
      margin: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              '通知设置',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Divider(),
          SwitchListTile(
            title: Text('推送通知'),
            subtitle: Text('接收新消息和订单状态更新'),
            value: settingsProvider.pushNotifications,
            onChanged: (bool value) async {
              await settingsProvider.setPushNotifications(value);
            },
          ),
          SwitchListTile(
            title: Text('邮件通知'),
            subtitle: Text('接收订单确认和促销信息'),
            value: settingsProvider.emailNotifications,
            onChanged: (bool value) async {
              await settingsProvider.setEmailNotifications(value);
            },
          ),
          SwitchListTile(
            title: Text('促销通知'),
            subtitle: Text('接收特价优惠和新品信息'),
            value: settingsProvider.promotionalNotifications,
            onChanged: (bool value) async {
              await settingsProvider.setPromotionalNotifications(value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGeneralSettingsSection(BuildContext context) {
    final settingsProvider = Provider.of<AppSettingsProvider>(context);
    
    return Card(
      margin: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              '通用设置',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Divider(),
          ListTile(
            title: Text('语言'),
            subtitle: Text(settingsProvider.getCurrentLanguageName()),
            leading: Icon(Icons.language),
            trailing: Icon(Icons.chevron_right),
            onTap: () => _showLanguageOptions(context),
          ),
          SwitchListTile(
            title: Text('生物识别登录'),
            subtitle: Text('使用指纹或面容ID快速登录'),
            value: settingsProvider.biometricAuth,
            onChanged: (bool value) async {
              await settingsProvider.setBiometricAuth(value);
            },
          ),
          SwitchListTile(
            title: Text('自动播放视频'),
            subtitle: Text('在产品详情页自动播放视频'),
            value: settingsProvider.autoPlayVideos,
            onChanged: (bool value) async {
              await settingsProvider.setAutoPlayVideos(value);
            },
          ),
          SwitchListTile(
            title: Text('高质量图片'),
            subtitle: Text('加载更高分辨率的商品图片'),
            value: settingsProvider.highQualityImages,
            onChanged: (bool value) async {
              await settingsProvider.setHighQualityImages(value);
            },
          ),
          ListTile(
            title: Text('重置所有设置'),
            subtitle: Text('将所有设置恢复为默认值'),
            leading: Icon(Icons.restart_alt),
            textColor: Colors.red,
            onTap: _showResetConfirmation,
          ),
        ],
      ),
    );
  }

  void _showLanguageOptions(BuildContext context) {
    final settingsProvider = Provider.of<AppSettingsProvider>(context, listen: false);
    final languages = settingsProvider.getAvailableLanguages();
    
    showModalBottomSheet(
      context: context,
      builder: (BuildContext bc) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  '选择语言',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Divider(),
              ...languages.map((language) {
                return ListTile(
                  title: Text(language['name']!),
                  trailing: settingsProvider.languageCode == language['code']
                      ? Icon(Icons.check, color: Colors.blue)
                      : null,
                  onTap: () async {
                    await settingsProvider.setLanguage(language['code']!);
                    // ignore: use_build_context_synchronously
                    Navigator.pop(context);
                    // 显示语言切换提示
                    // ignore: use_build_context_synchronously
                    _showSnackBar(context, '语言设置已更新');
                  },
                );
              }),
              SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _showResetConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('重置所有设置'),
          content: Text(
            '此操作将把所有设置恢复为默认值。此操作无法撤销，确定要继续吗？',
          ),
          actions: <Widget>[
            TextButton(
              child: Text('取消'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                // 执行重置操作
                final settingsProvider = Provider.of<AppSettingsProvider>(context, listen: false);
                settingsProvider.resetToDefaults();
                
                // 重置主题为默认（系统）模式
                final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
                themeProvider.setThemeMode(ThemeModePreference.system);
                
                // 显示成功提示
                _showSnackBar(context, '所有设置已重置为默认值');
              },
              child: Text('确定'),
            ),
          ],
        );
      },
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 初始化主题和设置提供者
    Provider.of<ThemeProvider>(context, listen: false).initialize();
    Provider.of<AppSettingsProvider>(context, listen: false).initialize();
  }
}
