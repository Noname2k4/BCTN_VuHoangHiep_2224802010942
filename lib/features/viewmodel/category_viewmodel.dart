import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category_model.dart';
import '../models/article_model.dart';

class CategoryViewModel {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Map<String, String> _categoryTitleCache = {};

  Stream<List<CategoryModel>> watchVisibleCategories() {
    late StreamController<List<CategoryModel>> controller;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
    categorySubscription;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
    articleSubscription;
    List<CategoryModel>? categories;
    Set<String>? occupiedCategories;

    void emit() {
      if (categories == null || occupiedCategories == null) return;
      controller.add(
        categories!
            .where(
              (category) =>
                  category.isVisible &&
                  (category.title.trim() != 'Khác' ||
                      occupiedCategories!.contains(category.id)),
            )
            .toList(),
      );
    }

    controller = StreamController<List<CategoryModel>>(
      onListen: () {
        categorySubscription = _firestore
            .collection('categories')
            .snapshots()
            .listen((snapshot) {
              categories = snapshot.docs
                  .map(CategoryModel.fromFirestore)
                  .toList();
              emit();
            }, onError: controller.addError);
        articleSubscription = _firestore
            .collection('articles')
            .snapshots()
            .listen((snapshot) {
              occupiedCategories = snapshot.docs
                  .where((doc) => doc.data()['isVisible'] != false)
                  .map((doc) => doc.data()['categoryId'])
                  .whereType<String>()
                  .toSet();
              emit();
            }, onError: controller.addError);
      },
      onCancel: () async {
        await categorySubscription?.cancel();
        await articleSubscription?.cancel();
      },
    );
    return controller.stream;
  }

  Future<String> ensureOtherCategory({String? excludingId}) async {
    final matches = await _firestore
        .collection('categories')
        .where('title', isEqualTo: 'Khác')
        .get();
    for (final doc in matches.docs) {
      if (doc.id != excludingId && doc.data()['isVisible'] != false) {
        return doc.id;
      }
    }
    final ref = _firestore.collection('categories').doc('other');
    final target = ref.id == excludingId
        ? _firestore.collection('categories').doc()
        : ref;
    await target.set({
      'id': target.id,
      'title': 'Khác',
      'description': '',
      'isVisible': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return target.id;
  }

  Future<void> _moveArticles(String categoryId) async {
    final articles = await _firestore
        .collection('articles')
        .where('categoryId', isEqualTo: categoryId)
        .get();
    if (articles.docs.isEmpty) return;
    final otherId = await ensureOtherCategory(excludingId: categoryId);
    for (var start = 0; start < articles.docs.length; start += 400) {
      final batch = _firestore.batch();
      for (final doc in articles.docs.skip(start).take(400)) {
        batch.update(doc.reference, {
          'categoryId': otherId,
          'originalCategoryId': doc.data()['originalCategoryId'] ?? categoryId,
        });
      }
      await batch.commit();
    }
  }

  Future<void> preloadCategories() async {
    if (_categoryTitleCache.isNotEmpty) return;

    try {
      final snapshot = await _firestore.collection('categories').get();
      for (var doc in snapshot.docs) {
        _categoryTitleCache[doc.id] = doc['title'] ?? '';
      }
    } catch (e) {
      print('Lỗi preload category: $e');
    }
  }

  String getCategoryTitle(String categoryId) {
    return _categoryTitleCache[categoryId] ?? '';
  }

  /// get all category
  Future<List<CategoryModel>> fetchCategories({
    bool includeHidden = false,
  }) async {
    try {
      final snapshot = await _firestore.collection('categories').get();
      final docs = snapshot.docs.toList()
        ..sort((a, b) {
          final first =
              (a.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ??
              0;
          final second =
              (b.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ??
              0;
          return second.compareTo(first);
        });
      return docs
          .map((doc) => CategoryModel.fromFirestore(doc))
          .where((category) => includeHidden || category.isVisible)
          .toList();
    } catch (e) {
      print('Lỗi khi lấy danh mục: $e');
      return [];
    }
  }

  /// get articles by cateogry
  Future<List<ArticleModel>> fetchArticlesByCategory(String categoryId) async {
    try {
      final snapshot = await _firestore
          .collection('articles')
          .where('categoryId', isEqualTo: categoryId)
          .get();

      return snapshot.docs
          .map((doc) => ArticleModel.fromFirestore(doc))
          .where((article) => article.isVisible)
          .toList();
    } catch (e) {
      print('Lỗi khi lấy bài viết theo danh mục: $e');
      return [];
    }
  }

  /// add cate
  Future<void> addCategory(String title, {String? description}) async {
    try {
      final newDoc = _firestore.collection('categories').doc();

      await newDoc.set({
        'id': newDoc.id,
        'title': title,
        'description': description,
        'isVisible': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      /// update
      _categoryTitleCache[newDoc.id] = title;
    } catch (e) {
      print("Lỗi khi thêm danh mục: $e");
      rethrow;
    }
  }

  /// update cate
  Future<void> updateCategory(
    String categoryId,
    String newTitle, {
    String? newDescription,
  }) async {
    try {
      await _firestore.collection('categories').doc(categoryId).update({
        'title': newTitle,
        'description': newDescription ?? "",
      });

      /// update
      _categoryTitleCache[categoryId] = newTitle;
    } catch (e) {
      print('Lỗi khi cập nhật danh mục: $e');
      rethrow;
    }
  }

  /// delete cate
  Future<void> deleteCategory(String categoryId) async {
    try {
      await _moveArticles(categoryId);
      await _firestore.collection('categories').doc(categoryId).update({
        'isVisible': false,
      });

      _categoryTitleCache.remove(categoryId);
    } catch (e) {
      print("Lỗi khi xoá danh mục: $e");
      rethrow;
    }
  }

  /// update visibility
  Future<void> updateVisibility(String categoryId, bool isVisible) async {
    try {
      if (!isVisible) {
        await _moveArticles(categoryId);
      } else {
        final articles = await _firestore
            .collection('articles')
            .where('originalCategoryId', isEqualTo: categoryId)
            .get();
        for (var start = 0; start < articles.docs.length; start += 400) {
          final batch = _firestore.batch();
          for (final doc in articles.docs.skip(start).take(400)) {
            batch.update(doc.reference, {
              'categoryId': categoryId,
              'originalCategoryId': FieldValue.delete(),
            });
          }
          await batch.commit();
        }
      }
      await _firestore.collection('categories').doc(categoryId).update({
        'isVisible': isVisible,
      });
    } catch (e) {
      print('Lỗi cập nhật hiển thị category: $e');
      rethrow;
    }
  }
}
