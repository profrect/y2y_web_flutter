import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/search_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchFocused = false;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      setState(() {
        _isSearchFocused = _searchFocusNode.hasFocus;
      });
    });
    // 自动聚焦搜索框
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_searchFocusNode);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider = Provider.of<SearchProvider>(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: _buildSearchBar(searchProvider),
      ),
      body: _isSearchFocused && !searchProvider.hasSearched
          ? _buildSearchSuggestions(searchProvider)
          : searchProvider.isSearching
              ? _buildSearchingView()
              : searchProvider.hasSearched
                  ? searchProvider.hasResults
                      ? _buildSearchResults(searchProvider)
                      : _buildNoResultsView()
                  : _buildSearchSuggestions(searchProvider),
    );
  }

  Widget _buildSearchBar(SearchProvider searchProvider) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        // ignore: deprecated_member_use
        color: Colors.grey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Icon(Icons.search, color: Colors.grey),
          ),
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              decoration: const InputDecoration(
                hintText: '搜索商品',
                border: InputBorder.none,
                isDense: true,
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: (query) {
                if (query.trim().isNotEmpty) {
                  searchProvider.searchProducts(query);
                  _searchFocusNode.unfocus();
                }
              },
              onChanged: (query) {
                // 可以在这里添加实时搜索建议
              },
            ),
          ),
          if (_searchController.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchController.clear();
                searchProvider.clearSearch();
                _searchFocusNode.requestFocus();
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 15),
                child: Icon(Icons.clear, color: Colors.grey, size: 20),
              ),
            ),
          GestureDetector(
            onTap: () {
              Navigator.of(context).pop();
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Text('取消'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSuggestions(SearchProvider searchProvider) {
    final suggestions = searchProvider.getSearchSuggestions(_searchController.text);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 搜索历史
          if (searchProvider.searchHistory.isNotEmpty) ...[
            _buildSearchHistorySection(searchProvider),
            const SizedBox(height: 20),
          ],
          // 热门搜索
          _buildHotSearchesSection(searchProvider),
          // 搜索建议
          if (suggestions.isNotEmpty && _searchController.text.isNotEmpty) ...[
            const SizedBox(height: 20),
            _buildSuggestionsSection(searchProvider, suggestions),
          ],
        ],
      ),
    );
  }

  Widget _buildSearchHistorySection(SearchProvider searchProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('搜索历史', style: TextStyle(fontWeight: FontWeight.bold)),
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('清除搜索历史'),
                    content: const Text('确定要清除所有搜索历史吗？'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('取消'),
                      ),
                      TextButton(
                        onPressed: () {
                          searchProvider.clearSearchHistory();
                          Navigator.of(context).pop();
                        },
                        child: const Text('确定'),
                      ),
                    ],
                  ),
                );
              },
              child: const Icon(Icons.delete_outline, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: searchProvider.searchHistory.map((history) {
            return _buildSearchTag(history, () {
              _searchController.text = history;
              searchProvider.searchProducts(history);
              _searchFocusNode.unfocus();
            }, () {
              searchProvider.removeFromHistory(history);
            });
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildHotSearchesSection(SearchProvider searchProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('热门搜索', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: searchProvider.hotSearches.map((hotSearch) {
            return _buildSearchTag(hotSearch, () {
              _searchController.text = hotSearch;
              searchProvider.searchProducts(hotSearch);
              _searchFocusNode.unfocus();
            });
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSuggestionsSection(SearchProvider searchProvider, List<String> suggestions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('搜索建议', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: suggestions.length,
          itemBuilder: (context, index) {
            final suggestion = suggestions[index];
            return GestureDetector(
              onTap: () {
                _searchController.text = suggestion;
                searchProvider.searchProducts(suggestion);
                _searchFocusNode.unfocus();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Colors.grey, size: 20),
                    const SizedBox(width: 15),
                    Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(color: Colors.black),
                            children: searchProvider.getHighlightedText(suggestion),
                          ),
                        ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSearchTag(String text, VoidCallback onTap, [VoidCallback? onDelete]) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        // ignore: deprecated_member_use
        color: Colors.grey.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onTap,
            child: Text(text, style: const TextStyle(fontSize: 14)),
          ),
          if (onDelete != null)
            Row(
              children: [
                const SizedBox(width: 5),
                GestureDetector(
                  onTap: onDelete,
                  child: const Icon(Icons.close, size: 16, color: Colors.grey),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSearchingView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 20),
          Text('正在搜索...'),
        ],
      ),
    );
  }

  Widget _buildSearchResults(SearchProvider searchProvider) {
    return Column(
      children: [
        _buildFilterBar(searchProvider),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.7,
            ),
            itemCount: searchProvider.searchResults.length,
            itemBuilder: (context, index) {
              final product = searchProvider.searchResults[index];
              return _buildProductItem(product);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar(SearchProvider searchProvider) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            // ignore: deprecated_member_use
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 2,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterItem('综合', () {}),
          _buildFilterItem('销量', () {
            searchProvider.sortResultsBySales();
          }),
          _buildFilterItem('价格↑', () {
            searchProvider.sortResultsByPrice(true);
          }),
          _buildFilterItem('价格↓', () {
            searchProvider.sortResultsByPrice(false);
          }),
          _buildFilterItem('评价', () {
            searchProvider.sortResultsByRating();
          }),
          // 类别筛选
          if (searchProvider.getResultCategories().isNotEmpty)
            _buildCategoryFilter(searchProvider),
        ],
      ),
    );
  }

  Widget _buildFilterItem(String title, Function() onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        height: 50,
        alignment: Alignment.center,
        child: Text(title),
      ),
    );
  }

  Widget _buildCategoryFilter(SearchProvider searchProvider) {
    final categories = searchProvider.getResultCategories();

    return PopupMenuButton<String>(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        height: 50,
        alignment: Alignment.center,
        child: const Text('类别筛选'),
      ),
      itemBuilder: (context) => categories.map((category) {
        return PopupMenuItem(
          value: category,
          child: Text(category),
        );
      }).toList(),
      onSelected: (category) {
        // 可以实现按类别筛选
      },
    );
  }

  Widget _buildProductItem(dynamic product) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed('/product_detail', arguments: {
          'productId': product.id,
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 2,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: CachedNetworkImage(
                imageUrl: product.images.isNotEmpty
                    ? product.images[0]
                    : 'https://picsum.photos/200',
                fit: BoxFit.cover,
                placeholder: (context, url) => const CircularProgressIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.image),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '￥${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '销量 ${product.sales ?? 0}',
                        style: const TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      if (product.rating != null && product.rating > 0)
                        Text(
                          '${product.rating}',
                          style: const TextStyle(color: Colors.orange, fontSize: 12),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text('没有找到相关商品'),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              _searchController.clear();
              Provider.of<SearchProvider>(context, listen: false).clearSearch();
              _searchFocusNode.requestFocus();
            },
            child: const Text('重新搜索'),
          ),
        ],
      ),
    );
  }
}
