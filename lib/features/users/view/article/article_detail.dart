import 'translatable_text.dart';
import 'dart:async';
import '../../../viewmodel/reading_history_viewmodel.dart';
import 'package:newss/features/widgets/article_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'article_share_text.dart';
import 'article_content.dart';
import 'package:flutter/material.dart';
import '../../../models/article_model.dart';
import '../../../viewmodel/favorite_viewmodel.dart';
import '../../../viewmodel/ai_viewmodel.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../comment/article_comments_widget.dart';
import 'related_articles_widget.dart';
import 'ramdom_article.dart';
import 'article_detail_bottom_menu.dart';
import 'package:share_plus/share_plus.dart';

class ArticleDetail extends StatefulWidget {
  final ArticleModel article;
  const ArticleDetail({super.key, required this.article});

  @override
  State<ArticleDetail> createState() => _ArticleDetailState();
}

class _ArticleDetailState extends State<ArticleDetail> {
  final FavoriteViewModel _favoriteVM = FavoriteViewModel();
  final AiViewModel _aiVM = AiViewModel();

  bool _readRecorded = false;

  void _recordRead() {
    if (_readRecorded) return;
    _readRecorded = true;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final article = widget.article;
      unawaited(
        ReadingHistoryViewModel().addOrUpdateHistory(
          userId: uid,
          articleId: article.id,
          title: article.title,
          description: article.description,
          image: article.image,
        ),
      );
    }
  }

  String? _summary;
  String _summaryLanguage = 'vi';
  bool _isSummarizing = false;

  Future<void> _shareArticle() async {
    final article = widget.article;
    final sections = [
      article.title,
      article.description,
      article.content,
    ].map(articleShareText).where((text) => text.isNotEmpty).toList();
    // Description may already be repeated verbatim as the full content.
    final content = [...sections.toSet(), 'Source: Newss'].join('\n\n');
    final box = context.findRenderObject() as RenderBox?;
    try {
      await Share.share(
        content,
        subject: articleShareText(article.title),
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not share this article. Try again.',
            style: TextStyle(color: Colors.red),
          ),
        ),
      );
    }
  }

  Future<void> _summarizeArticle() async {
    if (_isSummarizing) return;
    final language = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Summary language'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'en'),
            child: const Text('English'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'vi'),
            child: const Text('Vietnamese'),
          ),
        ],
      ),
    );
    if (!mounted || language == null || _isSummarizing) return;
    setState(() => _isSummarizing = true);

    final content = widget.article.content.isNotEmpty
        ? widget.article.content
        : widget.article.description;

    try {
      final result = await _aiVM.summarizeContent(
        "${widget.article.title}\n${widget.article.description}\n$content",
        language: language,
      );

      if (!mounted) return;
      setState(() {
        _summary = result;
        _summaryLanguage = language;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Summary ready")));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Could not summarize: $e")));
    } finally {
      if (mounted) setState(() => _isSummarizing = false);
    }
  }

  Future<void> _saveArticle() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sign in to save articles.")),
      );
      return;
    }

    await _favoriteVM.saveFavorite(user.uid, widget.article.id);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Article saved")));
  }

  void _showBottomMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => ArticleDetailBottomMenu(
        onSummary: () {
          Navigator.pop(ctx);
          _summarizeArticle();
        },
        onShare: () {
          Navigator.pop(ctx);
          _shareArticle();
        },
        onSave: () {
          Navigator.pop(ctx);
          _saveArticle();
        },
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) => StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance
        .collection('articles')
        .doc(widget.article.id)
        .snapshots(),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Không thể tải bài viết.')),
        );
      }
      if (!snapshot.hasData) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (!snapshot.data!.exists ||
          snapshot.data!.data()?['isVisible'] == false) {
        return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Bài viết không còn được hiển thị.')),
        );
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _recordRead();
      });
      return _buildArticle(context);
    },
  );

  Widget _buildArticle(BuildContext context) {
    final article = widget.article;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: const Color(0xFF015E53),
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Newss",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: _showBottomMenu,
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (article.contentImage.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ArticleImage(
                      article.contentImage,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(height: 20),

                TranslatableText(
                  article.title,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),

                Text(
                  "Published: ${article.date.toLocal().toString().split(' ')[0]}",
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).textTheme.bodySmall!.color,
                  ),
                ),
                const SizedBox(height: 20),

                if (_summary != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.light
                          ? const Color(0xFFFFF3F6)
                          : Colors.grey[800],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _summaryLanguage == 'en'
                              ? 'Summary (English)'
                              : 'Summary (Vietnamese)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _summary!,
                          textAlign: TextAlign.justify,
                          style: TextStyle(
                            fontSize: 15,
                            color: Theme.of(
                              context,
                            ).textTheme.bodyMedium!.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
                ArticleContent(
                  content: article.content.isNotEmpty
                      ? article.content
                      : article.description,
                ),
                const SizedBox(height: 40),

                ArticleCommentsWidget(article: article),
                RelatedArticlesWidget(
                  categoryId: article.categoryId,
                  currentArticleId: widget.article.id,
                ),

                RandomArticlesWidget(currentArticleId: article.id),
              ],
            ),
          ),

          if (_isSummarizing)
            Container(
              color: Colors.black.withOpacity(0.45),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Creating summary...",
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge!.color,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
