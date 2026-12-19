import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/article_model.dart';

class NotificationViewModel {
  final Map<String, Stream<Set<String>>> _readStreams = {};
  late final Stream<Set<String>> _guestReads = Stream.value(<String>{});

  static bool isNewUnread(
    ArticleModel article,
    Set<String> readIds,
    DateTime now,
  ) {
    return article.isVisible &&
        daysAgo(article.date, now) == 0 &&
        !readIds.contains(article.id);
  }

  static int unreadCount(
    List<ArticleModel> articles,
    Set<String> readIds,
    DateTime now,
  ) => articles.where((article) => isNewUnread(article, readIds, now)).length;

  Stream<Set<String>> readArticleIds(String? userId) {
    if (userId == null) return _guestReads;
    return _readStreams.putIfAbsent(
      userId,
      () => FirebaseFirestore.instance
          .collection('reading_history')
          .where('userId', isEqualTo: userId)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => doc.data()['articleId'])
                .whereType<String>()
                .toSet(),
          ),
    );
  }

  /// Calendar days, so yesterday at 23:59 is already one day ago at 00:01.
  static int daysAgo(DateTime published, DateTime now) {
    final date = published.toLocal();
    final localNow = now.toLocal();
    final days = DateTime.utc(
      localNow.year,
      localNow.month,
      localNow.day,
    ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
    return days < 0 ? 0 : days;
  }

  // Read existing articles directly; no per-user notification writes or backend.
  late final Stream<List<ArticleModel>> articlesStream = FirebaseFirestore
      .instance
      .collection('articles')
      .orderBy('date', descending: true)
      .limit(100)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map(ArticleModel.fromFirestore)
            .where((article) => article.isVisible)
            .toList(),
      );
}
