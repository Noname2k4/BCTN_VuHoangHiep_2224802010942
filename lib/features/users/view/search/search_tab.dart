import 'dart:async';
import 'package:newss/features/widgets/article_image.dart';
import 'package:flutter/material.dart';
import '../../../viewmodel/article_viewmodel.dart';
import '../../../models/article_model.dart';
import '../article/article_detail.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ArticleViewModel _articleVM = ArticleViewModel();
  final TextEditingController _searchController = TextEditingController();

  StreamSubscription<List<ArticleModel>>? _articlesSubscription;
  List<ArticleModel> _articles = [];
  List<ArticleModel> _results = [];
  bool _isLoading = true;
  bool _hasError = false;

  final List<String> _suggestions = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_searchArticles);
    _articlesSubscription = _articleVM.watchVisibleArticles().listen(
      (articles) {
        if (!mounted) return;
        setState(() {
          _articles = articles..sort((a, b) => b.date.compareTo(a.date));
          _isLoading = false;
          _hasError = false;
          _filterArticles();
        });
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      },
    );
  }

  @override
  void dispose() {
    _articlesSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _filterArticles() {
    final keyword = _searchController.text.trim().toLowerCase();
    _results = keyword.isEmpty
        ? []
        : _articles
              .where((article) => article.title.toLowerCase().contains(keyword))
              .toList();
  }

  void _searchArticles() => setState(_filterArticles);

  void _onSuggestionTap(String keyword) {
    _searchController.text = keyword;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text(
          'Search articles',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF015E53),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              style: TextStyle(color: cs.onSurface),
              decoration: InputDecoration(
                hintText: 'Search by keyword...',
                hintStyle: TextStyle(color: cs.onSurfaceVariant),
                filled: true,
                fillColor: cs.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                suffixIcon: _searchController.text.isEmpty
                    ? IconButton(
                        icon: Icon(Icons.search, color: cs.primary),
                        onPressed: _searchArticles,
                      )
                    : IconButton(
                        icon: Icon(Icons.close, color: cs.onSurfaceVariant),
                        onPressed: () {
                          _searchController.clear();
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: cs.outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: cs.outline),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: cs.primary, width: 1.5),
                ),
              ),
              onSubmitted: (_) => _searchArticles(),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: _searchController.text.trim().isEmpty
                  ? _buildSuggestions(theme, cs)
                  : _hasError
                  ? const Center(
                      child: Text(
                        'Could not load articles. Check your connection and try again.',
                      ),
                    )
                  : _isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: const Color(0xFF015E53),
                      ),
                    )
                  : _results.isEmpty
                  ? Center(
                      child: Text(
                        'No results found',
                        style: TextStyle(
                          color: cs.onSurfaceVariant,
                          fontSize: 16,
                        ),
                      ),
                    )
                  : _buildResultList(theme, cs),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestions(ThemeData theme, ColorScheme cs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recommended for you',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: cs.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.separated(
            itemCount: _suggestions.length,
            separatorBuilder: (_, __) => Divider(
              height: 12,
              color: const Color.fromARGB(255, 174, 174, 174).withOpacity(0.2),
            ),
            itemBuilder: (context, index) {
              final keyword = _suggestions[index];
              return ListTile(
                leading: Icon(Icons.search, color: cs.primary),
                title: Text(
                  keyword,
                  style: TextStyle(fontSize: 15, color: cs.onSurface),
                ),
                onTap: () => _onSuggestionTap(keyword),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResultList(ThemeData theme, ColorScheme cs) {
    return ListView.separated(
      itemCount: _results.length,
      separatorBuilder: (_, __) => Divider(
        height: 24,
        color: const Color.fromARGB(255, 197, 197, 197).withOpacity(0.2),
      ),
      itemBuilder: (context, index) {
        final article = _results[index];

        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ArticleDetail(article: article),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: ArticleImage(
                    article.image,
                    width: 90,
                    height: 70,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        article.previewText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: cs.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
