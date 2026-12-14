import '../models/article_model.dart';
import 'article_viewmodel.dart';

class NotificationViewModel {
  final ArticleViewModel _articleVM = ArticleViewModel();

  Stream<List<ArticleModel>> todayArticlesStream() =>
      _articleVM.listenArticlesFromToday();

  Future<List<ArticleModel>> previousArticles() async {
    final all = await _articleVM.fetchArticles();
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    return all.where((article) => article.date.isBefore(todayStart)).toList();
  }
}
