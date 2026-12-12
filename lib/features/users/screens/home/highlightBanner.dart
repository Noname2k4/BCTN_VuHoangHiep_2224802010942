import 'dart:async';
import 'package:flutter/material.dart';
import '../../../models/article_model.dart';
import '../../../viewmodel/reading_history_viewmodel.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../article/article_detail.dart';

class HighlightBanner extends StatefulWidget {
  final List<ArticleModel> articles;
  const HighlightBanner({super.key, required this.articles});

  @override
  State<HighlightBanner> createState() => _HighlightBannerState();
}

class _HighlightBannerState extends State<HighlightBanner> {
  late PageController _pageController;
  int _currentIndex = 0;
  String? userId;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    userId = FirebaseAuth.instance.currentUser?.uid;
    _startAutoScroll();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  bool _manualScroll = false;

  void _startAutoScroll({Duration delay = const Duration(seconds: 3)}) {
    _timer?.cancel();
    if (widget.articles.length <= 1) return;
    _timer = Timer(delay, () {
      if (!mounted || _manualScroll) return;
      if (_pageController.hasClients && widget.articles.length > 1) {
        final next = (_currentIndex + 1) % widget.articles.length;
        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
      _startAutoScroll();
    });
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    if ((notification is ScrollStartNotification &&
            notification.dragDetails != null) ||
        (notification is ScrollUpdateNotification &&
            notification.dragDetails != null)) {
      _manualScroll = true;
      _timer?.cancel();
    } else if (notification is ScrollEndNotification && _manualScroll) {
      _manualScroll = false;
      _startAutoScroll(delay: const Duration(seconds: 10));
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.articles.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: SizedBox(
        height: 180,
        child: PageView.builder(
          controller: _pageController,
          onPageChanged: (index) => _currentIndex = index,
          itemCount: widget.articles.length,
          itemBuilder: (context, index) {
            final article = widget.articles[index];
            return GestureDetector(
              onTap: () {
                if (userId != null) {
                  ReadingHistoryViewModel().addOrUpdateHistory(
                    userId: userId!,
                    articleId: article.id,
                    title: article.title,
                    description: article.description,
                    image: article.image,
                  );
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ArticleDetail(article: article),
                  ),
                );
              },
              child: Stack(
                children: [
                  if (article.image.isNotEmpty)
                    Image.network(
                      article.image,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    )
                  else
                    Container(
                      color: Colors.grey[800],
                      width: double.infinity,
                      height: double.infinity,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.image,
                        color: Colors.white54,
                        size: 48,
                      ),
                    ),

                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 255, 58, 58),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        "Latest news",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        article.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
