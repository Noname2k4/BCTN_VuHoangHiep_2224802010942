import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/article_model.dart';
import 'category_viewmodel.dart';

class ArticleViewModel {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<ArticleModel>> watchVisibleArticles() => _firestore
      .collection('articles')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => ArticleModel.fromFirestore(doc))
            .where((article) => article.isVisible)
            .toList(),
      );

  // Fetch all articles
  Future<List<ArticleModel>> fetchArticles({bool includeHidden = false}) async {
    try {
      final snapshot = await _firestore.collection('articles').get();
      return snapshot.docs
          .map((doc) => ArticleModel.fromFirestore(doc))
          .where((article) => includeHidden || article.isVisible)
          .toList();
    } catch (e) {
      print('Error fetching articles: $e');
      return [];
    }
  }

  // Fetch article by ID
  Future<ArticleModel?> getArticleById(String articleId) async {
    try {
      final doc = await _firestore.collection('articles').doc(articleId).get();
      if (doc.exists) {
        final article = ArticleModel.fromFirestore(doc);
        return article.isVisible ? article : null;
      } else {
        return null;
      }
    } catch (e) {
      print('Error fetching article by ID: $e');
      return null;
    }
  }

  // Search articles by title (case-insensitive)
  Future<List<ArticleModel>> searchArticlesByTitle(String keyword) async {
    try {
      final lowerKeyword = keyword.toLowerCase();
      final snapshot = await _firestore.collection('articles').get();
      final allArticles = snapshot.docs
          .map((doc) => ArticleModel.fromFirestore(doc))
          .toList();
      return allArticles
          .where(
            (article) =>
                article.isVisible &&
                article.title.toLowerCase().contains(lowerKeyword),
          )
          .toList();
    } catch (e) {
      print('Error searching articles: $e');
      return [];
    }
  }

  // Get up to 5 related posts in the same category, excluding the current post
  Future<List<ArticleModel>> fetchRelatedArticles(
    String categoryId,
    String excludeId,
  ) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('articles')
        .where('categoryId', isEqualTo: categoryId)
        .get();

    final articles =
        snapshot.docs
            .map((doc) => ArticleModel.fromFirestore(doc))
            .where((article) => article.isVisible && article.id != excludeId)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    return articles.take(5).toList();
  }

  // Get the newest visible articles, excluding the article being read.
  Future<List<ArticleModel>> fetchNewestOtherArticles({
    int limit = 3,
    required String excludeId,
  }) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('articles')
        .get();

    final allArticles = snapshot.docs
        .map((doc) => ArticleModel.fromFirestore(doc))
        .where((article) => article.isVisible && article.id != excludeId)
        .toList();

    allArticles.sort((a, b) => b.date.compareTo(a.date));
    return allArticles.take(limit).toList();
  }

  // Listen in realtime when there are new posts
  Stream<List<ArticleModel>> listenArticlesFromToday() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);

    return _firestore
        .collection('articles')
        .where('date', isGreaterThanOrEqualTo: todayStart)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ArticleModel.fromFirestore(doc))
              .where((article) => article.isVisible)
              .toList();
        });
  }

  // count the number of comments
  Future<int> getCommentCount(String articleId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('articles')
        .doc(articleId)
        .collection('comments')
        .get();

    return snapshot.docs.length;
  }

  // Fetch ALL articles, ordered by newest first
  Future<List<ArticleModel>> fetchLatestArticles() async {
    try {
      final snapshot = await _firestore
          .collection('articles')
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ArticleModel.fromFirestore(doc))
          .where((article) => article.isVisible)
          .toList();
    } catch (e) {
      print('Error fetching latest articles: $e');
      return [];
    }
  }

  // delete article
  Future<void> deleteArticle(String articleId) async {
    await _firestore.collection('articles').doc(articleId).delete();
  }

  // edit article for flow admin
  Future<void> updateArticle({
    required String articleId,
    required String title,
    required String description,
    required String content,
    required String image,
    required String contentImage,
    String? categoryId,
  }) async {
    await _firestore.collection('articles').doc(articleId).update({
      'title': title,
      'description': description,
      'content': content,
      'image': image,
      'contentImage': contentImage,
      if (categoryId != null) 'categoryId': categoryId,
      if (categoryId != null) 'originalCategoryId': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // add new article
  Future<void> addArticle({
    required String title,
    required String description,
    required String image,
    required String contentImage,
    required String content,
    String? categoryId,
  }) async {
    final resolvedCategoryId = categoryId == null || categoryId.trim().isEmpty
        ? await CategoryViewModel().ensureOtherCategory()
        : categoryId;
    await _firestore.collection('articles').add({
      'title': title,
      'description': description,
      'image': image,
      'contentImage': contentImage,
      'content': content,
      'isVisible': true,
      'authorId': FirebaseAuth.instance.currentUser!.uid,
      'comment': '',
      'categoryId': resolvedCategoryId,
      'date': FieldValue.serverTimestamp(),
    });
  }

  // update status article
  Future<void> updateVisibility(String articleId, bool isVisible) async {
    try {
      await _firestore.collection('articles').doc(articleId).update({
        'isVisible': isVisible,
      });
    } catch (e) {
      print('Lỗi cập nhật hiển thị bài viết: $e');
      rethrow;
    }
  }
}
