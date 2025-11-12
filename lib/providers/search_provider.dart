import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class SearchProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();
  List<Product> _searchResults = [];
  List<String> _searchHistory = [];
  // ignore: prefer_final_fields
  List<String> _hotSearches = [
    '新品上市', '热销爆款', '限时优惠', '促销活动',
    '电子产品', '时尚服饰', '家居用品', '美妆护肤'
  ];
  String _searchQuery = '';
  bool _isSearching = false;
  bool _hasSearched = false;
  static const int _maxHistoryItems = 10;

  List<Product> get searchResults => _searchResults;
  List<String> get searchHistory => _searchHistory;
  List<String> get hotSearches => _hotSearches;
  String get searchQuery => _searchQuery;
  bool get isSearching => _isSearching;
  bool get hasSearched => _hasSearched;
  bool get hasResults => _searchResults.isNotEmpty;

  // 搜索商品
  Future<void> searchProducts(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      _hasSearched = true;
      notifyListeners();
      return;
    }

    try {
      _isSearching = true;
      _searchQuery = query.trim();
      _hasSearched = true;
      notifyListeners();

      // 获取所有商品并进行本地搜索
      final allProducts = await _productService.getProducts();
      
      // 模拟搜索延迟
      await Future.delayed(const Duration(milliseconds: 500));

      // 在本地进行搜索过滤
      _searchResults = allProducts.where((product) {
        final lowerQuery = query.toLowerCase();
        return product.name.toLowerCase().contains(lowerQuery) ||
               product.description.toLowerCase().contains(lowerQuery) ||
               product.category.toLowerCase().contains(lowerQuery);
      }).toList();

      // 添加到搜索历史
      _addToSearchHistory(query.trim());
    } catch (e) {
      if (kDebugMode) {
        print('Search failed: $e');
      }
      _searchResults = [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  // 添加到搜索历史
  void _addToSearchHistory(String query) {
    if (query.trim().isEmpty) return;

    // 移除重复项
    _searchHistory.removeWhere((item) => item == query);
    
    // 添加到开头
    _searchHistory.insert(0, query);
    
    // 限制历史记录数量
    if (_searchHistory.length > _maxHistoryItems) {
      _searchHistory = _searchHistory.sublist(0, _maxHistoryItems);
    }
    
    notifyListeners();
  }

  // 清除搜索历史
  void clearSearchHistory() {
    _searchHistory.clear();
    notifyListeners();
  }

  // 从搜索历史中移除单个条目
  void removeFromHistory(String query) {
    _searchHistory.remove(query);
    notifyListeners();
  }

  // 清空搜索
  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    _hasSearched = false;
    notifyListeners();
  }

  // 搜索建议
  List<String> getSearchSuggestions(String query) {
    if (query.isEmpty) return [];

    final suggestions = <String>[];
    final lowerQuery = query.toLowerCase();

    // 从搜索历史中获取建议
    suggestions.addAll(
      _searchHistory
          .where((item) => item.toLowerCase().contains(lowerQuery))
          .take(3)
    );

    // 从热门搜索中获取建议
    suggestions.addAll(
      _hotSearches
          .where((item) => item.toLowerCase().contains(lowerQuery) && 
                         !suggestions.contains(item))
          .take(3)
    );

    return suggestions;
  }

  // 按类别过滤搜索结果
  List<Product> filterResultsByCategory(String category) {
    if (category.isEmpty) return _searchResults;
    return _searchResults
        .where((product) => product.category.toLowerCase() == category.toLowerCase())
        .toList();
  }

  // 按价格排序
  void sortResultsByPrice(bool ascending) {
    _searchResults.sort((a, b) {
      if (ascending) {
        return a.price.compareTo(b.price);
      } else {
        return b.price.compareTo(a.price);
      }
    });
    notifyListeners();
  }

  // 按销量排序
  void sortResultsBySales() {
    _searchResults.sort((a, b) => (b.sales).compareTo(a.sales));
    notifyListeners();
  }

  // 按评价排序
  void sortResultsByRating() {
    _searchResults.sort((a, b) => (b.rating).compareTo(a.rating));
    notifyListeners();
  }

  // 获取搜索结果中的所有类别
  List<String> getResultCategories() {
    final categories = <String>{};
    for (final product in _searchResults) {
      categories.add(product.category);
    }
    return categories.toList();
  }

  // 检查是否有关键字高亮
  bool shouldHighlight(String text) {
    if (_searchQuery.isEmpty) return false;
    return text.toLowerCase().contains(_searchQuery.toLowerCase());
  }

  // 生成高亮文本的富文本
  List<TextSpan> getHighlightedText(String text) {
    if (_searchQuery.isEmpty || !shouldHighlight(text)) {
      return [TextSpan(text: text)];
    }

    final spans = <TextSpan>[];
    final lowerText = text.toLowerCase();
    final lowerQuery = _searchQuery.toLowerCase();
    int start = 0;

    while (start < text.length) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index == -1) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }

      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }

      spans.add(TextSpan(
        text: text.substring(index, index + _searchQuery.length),
        style: const TextStyle(
          color: Colors.red,
          fontWeight: FontWeight.bold,
        ),
      ));

      start = index + _searchQuery.length;
    }

    return spans;
  }
}
