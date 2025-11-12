import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PerformanceService {
  static final PerformanceService _instance = PerformanceService._internal();
  late SharedPreferences _prefs;
  final Map<String, Timer> _debounceTimers = {};
  final Set<String> _activeRequests = {};
  bool _isInitialized = false;

  factory PerformanceService() => _instance;

  PerformanceService._internal();

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      _prefs = await SharedPreferences.getInstance();
      _isInitialized = true;
    } catch (e) {
      if (kDebugMode) {
        print('性能服务初始化失败: $e');
      }
    }
  }

  // 图片缓存管理
  Widget getCachedImageWidget(
    String url,
    String fallbackUrl,
    {double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder}
  ) {
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => placeholder ?? _buildImagePlaceholder(),
      errorWidget: (context, url, error) {
        // 如果有fallbackUrl，尝试加载备用图片
        if (fallbackUrl.isNotEmpty) {
          return CachedNetworkImage(
            imageUrl: fallbackUrl,
            width: width,
            height: height,
            fit: fit,
            errorWidget: (context, url, error) => _buildErrorImage(),
          );
        }
        return _buildErrorImage();
      },
      cacheKey: url,
      memCacheWidth: width != null ? (width * 1.5).toInt() : null,
      memCacheHeight: height != null ? (height * 1.5).toInt() : null,
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const Icon(Icons.image, color: Colors.grey, size: 32),
    );
  }

  Widget _buildErrorImage() {
    return Container(
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const Icon(Icons.error_outline, color: Colors.red, size: 32),
    );
  }

  // 防抖功能
  void debounce(String key, Duration delay, Function() action) {
    if (_debounceTimers.containsKey(key)) {
      _debounceTimers[key]?.cancel();
    }

    _debounceTimers[key] = Timer(delay, () {
      _debounceTimers.remove(key);
      action();
    });
  }

  // 节流功能
  bool throttle(String key, Duration duration) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final lastCallKey = 'throttle_$key';
    
    if (!_isInitialized) return true; // 如果未初始化，允许所有调用
    
    if (_prefs.containsKey(lastCallKey)) {
      final lastCall = _prefs.getInt(lastCallKey) ?? 0;
      if (now - lastCall < duration.inMilliseconds) {
        return false; // 节流生效，不允许调用
      }
    }
    
    _prefs.setInt(lastCallKey, now);
    return true; // 允许调用
  }

  // 请求去重
  bool shouldRequest(String requestId) {
    if (_activeRequests.contains(requestId)) {
      return false; // 请求正在进行中，不重复请求
    }
    _activeRequests.add(requestId);
    return true;
  }

  void completeRequest(String requestId) {
    _activeRequests.remove(requestId);
  }

  // 优化列表项构建
  Widget buildOptimizedListItem<T>(
    BuildContext context,
    T item,
    Widget Function(BuildContext, T) builder,
    {Key? key}
  ) {
    return RepaintBoundary(
      key: key,
      child: builder(context, item),
    );
  }

  // 预加载图片
  Future<void> preloadImages(BuildContext context, List<String> imageUrls) async {
    
    for (final url in imageUrls) {
      try {
        await precacheImage(NetworkImage(url), context);
      } catch (e) {
        if (kDebugMode) {
          print('预加载图片失败: $url, 错误: $e');
        }
      }
    }
  }

  // 性能监控
  void recordPerformance(String operation, int startTime, {String? tag}) {
    final duration = DateTime.now().millisecondsSinceEpoch - startTime;
    final log = '性能监控 - ${tag ?? '操作'}: $operation, 耗时: ${duration}ms';
    
    // 只在调试模式下打印详细日志
    if (kDebugMode) {
      print(log);
    }
    
    // 可以根据需要将性能数据保存到本地存储
    if (duration > 200) { // 记录耗时超过200ms的操作
      final performanceKey = 'performance_${DateTime.now().millisecondsSinceEpoch}';
      if (_isInitialized) {
        _prefs.setString(performanceKey, log);
      }
    }
  }

  // 清理缓存
  Future<void> clearCache() async {
    try {
      // 清理图片缓存
      await CachedNetworkImage.evictFromCache('');
      
      // 清理防抖定时器
      _debounceTimers.forEach((key, timer) {
        timer.cancel();
      });
      _debounceTimers.clear();
      
      // 清理活跃请求记录
      _activeRequests.clear();
      
      // 清理性能监控数据
      if (_isInitialized) {
        final keys = _prefs.getKeys();
        for (final key in keys) {
          if (key.startsWith('performance_')) {
            _prefs.remove(key);
          }
          if (key.startsWith('throttle_')) {
            _prefs.remove(key);
          }
        }
      }
      
      if (kDebugMode) {
        print('缓存清理完成');
      }
    } catch (e) {
      if (kDebugMode) {
        print('缓存清理失败: $e');
      }
    }
  }

  // 获取内存使用情况（仅支持Android和iOS）
  Future<double?> getMemoryUsage() async {
    if (kIsWeb) return null;
    
    try {
      // 这里可以添加平台特定的内存使用情况检测
      // 实际项目中可以使用flutter_device_info或其他相关插件
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('获取内存使用情况失败: $e');
      }
      return null;
    }
  }

  // 检查网络连接质量
  Future<bool> checkNetworkQuality() async {
    try {
      final response = await InternetAddress.lookup('google.com');
      return response.isNotEmpty && response[0].rawAddress.isNotEmpty;
    } catch (e) {
      if (kDebugMode) {
        print('网络连接质量检查失败: $e');
      }
      return false;
    }
  }

  // 页面性能分析
  void startPageAnalytics(String pageName) {
    final key = 'analytics_$pageName';
    if (_isInitialized) {
      _prefs.setInt(key, DateTime.now().millisecondsSinceEpoch);
    }
  }

  void endPageAnalytics(String pageName) {
    final key = 'analytics_$pageName';
    if (_isInitialized && _prefs.containsKey(key)) {
      final startTime = _prefs.getInt(key)!;
      final duration = DateTime.now().millisecondsSinceEpoch - startTime;
      if (kDebugMode) {
        print('页面停留时间 - $pageName: ${duration}ms');
      }
      _prefs.remove(key);
    }
  }
}
