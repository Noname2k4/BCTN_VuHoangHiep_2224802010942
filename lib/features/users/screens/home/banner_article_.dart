import 'dart:async';
import 'package:flutter/material.dart';

import '../../../models/article_model.dart';
import '../../../viewmodel/article_viewmodel.dart';

class FeaturedArticleCarousel extends StatefulWidget {
  final List<ArticleModel> articles;
  final Function(ArticleModel) onTap;

  const FeaturedArticleCarousel({
    super.key,
    required this.articles,
    required this.onTap,
  });

  @override
  State<FeaturedArticleCarousel> createState() =>
      _FeaturedArticleCarouselState();
}

class _FeaturedArticleCarouselState extends State<FeaturedArticleCarousel> {
  final PageController _pageController = PageController();
  final ArticleViewModel _viewModel = ArticleViewModel();

  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  bool _manualScroll = false;

  void _startAutoSlide({Duration delay = const Duration(seconds: 3)}) {
    _timer?.cancel();
    if (widget.articles.length <= 1) return;
    _timer = Timer(delay, () {
      if (!mounted || _manualScroll) return;
      if (_pageController.hasClients && widget.articles.length > 1) {
        final next = (_currentPage + 1) % widget.articles.length;
        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
      _startAutoSlide();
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
      _startAutoSlide(delay: const Duration(seconds: 10));
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: Column(
        children: [
          SizedBox(
            height: 350,
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.articles.length,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
              itemBuilder: (context, index) {
                final article = widget.articles[index];

                return InkWell(
                  onTap: () => widget.onTap(article),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          article.image,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        article.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        article.previewText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            article.date.toLocal().toString().split(' ')[0],
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurface.withOpacity(
                                0.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          FutureBuilder<int>(
                            future: _viewModel.getCommentCount(article.id),
                            builder: (context, snapshot) {
                              final count = snapshot.data ?? 0;
                              return Row(
                                children: [
                                  Icon(
                                    Icons.comment_outlined,
                                    size: 14,
                                    color: theme.colorScheme.onSurface
                                        .withOpacity(0.5),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$count',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.colorScheme.onSurface
                                          .withOpacity(0.5),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.articles.length,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentPage == index ? 10 : 6,
                height: 6,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: _currentPage == index
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface.withOpacity(0.3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
