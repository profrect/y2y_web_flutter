import 'dart:async';
import 'package:flutter/material.dart' hide Banner;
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
    // 初始页设为一个中间值，避免溢出
    _pageController = PageController(
      initialPage: widget.bannerImages.length * 1000,
    );
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _timer = Timer.periodic(widget.autoPlayInterval, (timer) {
      if (_pageController.hasClients) {
        _pageController.nextPage(
          duration: Duration(milliseconds: 350),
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
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index % widget.bannerImages.length;
              });
            },
            itemBuilder: (context, index) {
              final imageIndex = index % widget.bannerImages.length;
              return Image.network(
                widget.bannerImages[imageIndex].thumbImage,
                fit: BoxFit.cover,
                width: double.infinity,
              );
            },
          ),
          Positioned(
            bottom: 8,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.bannerImages.length, (index) {
                return AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  margin: EdgeInsets.symmetric(horizontal: 3),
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
