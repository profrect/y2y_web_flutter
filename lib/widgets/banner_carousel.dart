import 'dart:async';
import 'package:flutter/material.dart';
import '../models/banner.dart';

class BannerCarousel extends StatefulWidget {
  final List<BannerModel> bannerImages;
  final double height;
  final Duration autoPlayInterval;

  const BannerCarousel({
    super.key,
    required this.bannerImages,
    this.height = 150,
    this.autoPlayInterval = const Duration(seconds: 3),
  });

  @override
  // ignore: library_private_types_in_public_api
  _BannerCarouselState createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  late final PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    // ✅ 防止空列表时初始化出错
    final initialPage = widget.bannerImages.isNotEmpty
        ? widget.bannerImages.length * 1000
        : 0;

    _pageController = PageController(initialPage: initialPage);

    if (widget.bannerImages.isNotEmpty) {
      _startAutoPlay();
    }
  }

  void _startAutoPlay() {
    _timer = Timer.periodic(widget.autoPlayInterval, (timer) {
      if (_pageController.hasClients && widget.bannerImages.isNotEmpty) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ 空数据时显示占位视图
    if (widget.bannerImages.isEmpty) {
      return SizedBox(
        height: widget.height,
        width: double.infinity,
        child: const Center(
          child: Text(
            '暂无轮播图',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              if (widget.bannerImages.isEmpty) return;
              setState(() {
                _currentPage = index % widget.bannerImages.length;
              });
            },
            itemBuilder: (context, index) {
              if (widget.bannerImages.isEmpty) {
                return const SizedBox.shrink();
              }

              final imageIndex = index % widget.bannerImages.length;
              final banner = widget.bannerImages[imageIndex];

              return Image.network(
                banner.thumbImage,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (context, error, stackTrace) =>
                    const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
              );
            },
          ),
          Positioned(
            bottom: 8,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.bannerImages.length, (index) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _currentPage == index ? 10 : 6,
                  height: _currentPage == index ? 10 : 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == index
                        ? Colors.white
                        // ignore: deprecated_member_use
                        : Colors.white.withOpacity(0.5),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
