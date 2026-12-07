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
import '../../../viewmodel/speech_viewmodel.dart';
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
  final SpeechViewModel _speechVM = SpeechViewModel();

  String? _summary;
  bool _isSummarizing = false;

  @override
  void dispose() {
    _speechVM.stopReading();
    _speechVM.dispose();
    super.dispose();
  }

  Future<void> _shareArticle() async {
    final article = widget.article;
    final sections = [
      article.title,
      article.description,
      article.content,
    ].map(articleShareText).where((text) => text.isNotEmpty).toList();
    // Description may already be repeated verbatim as the full content.
    final content = [...sections.toSet(), 'Nguồn: Newss'].join('\n\n');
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
            'Không chia sẻ được bài viết. Vui lòng thử lại.',
            style: TextStyle(color: Colors.red),
          ),
        ),
      );
    }
  }

  Future<void> _summarizeArticle() async {
    if (_isSummarizing) return;
    setState(() => _isSummarizing = true);

    final content = widget.article.content.isNotEmpty
        ? widget.article.content
        : widget.article.description;

    try {
      final result = await _aiVM.summarizeContent(
        "${widget.article.title}\n${widget.article.description}\n$content",
      );

      if (!mounted) return;
      setState(() {
        _summary = result;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Đã tóm tắt bài viết!")));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Có lỗi xảy ra khi tóm tắt: $e")));
    } finally {
      if (mounted) setState(() => _isSummarizing = false);
    }
  }

  Future<void> _saveArticle() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng đăng nhập để lưu bài.")),
      );
      return;
    }

    await _favoriteVM.saveFavorite(user.uid, widget.article.id);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Đã lưu bài viết!")));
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
          body: const Center(child: Text('Kh?ng th? t?i b?i vi?t.')),
        );
      }
      if (!snapshot.hasData) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (!snapshot.data!.exists ||
          snapshot.data!.data()?['isVisible'] == false) {
        _speechVM.stopReading();
        return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('B?i vi?t kh?ng c?n ???c hi?n th?.')),
        );
      }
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
                    child: Image.network(
                      article.contentImage,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(height: 20),

                Text(
                  article.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF015E53),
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
                        color: const Color(0xFF015E53),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Tóm tắt nội dung:",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF015E53),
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
                  categoryId: widget.article.categoryId,
                  currentArticleId: widget.article.id,
                ),

                RandomArticlesWidget(),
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
                    const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(Color(0xFF015E53)),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Đang tóm tắt nội dung...",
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
