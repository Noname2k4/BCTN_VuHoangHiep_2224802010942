import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:newss/features/widgets/article_image.dart';
import '../../../viewmodel/notification_viewmodel.dart';
import '../../../models/article_model.dart';
import '../article/article_detail.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with WidgetsBindingObserver {
  final NotificationViewModel _vm = NotificationViewModel();
  late final Stream<User?> _authChanges = FirebaseAuth.instance
      .authStateChanges();
  Timer? _midnightTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnight();
  }

  void _scheduleMidnight() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final next = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(next.difference(now), () {
      if (!mounted) return;
      setState(() {});
      _scheduleMidnight();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {});
      _scheduleMidnight();
    }
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF015E53),
        title: const Text(
          'Notifications',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<User?>(
        stream: _authChanges,
        builder: (context, authSnapshot) {
          if (authSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final uid = authSnapshot.data?.uid;
          return StreamBuilder<Set<String>>(
            key: ValueKey(uid),
            stream: _vm.readArticleIds(uid),
            builder: (context, readSnapshot) {
              return StreamBuilder<List<ArticleModel>>(
                stream: _vm.articlesStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError || readSnapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Không thể tải thông báo. Vui lòng thử lại sau.',
                      ),
                    );
                  }
                  if (!snapshot.hasData || !readSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final articles = snapshot.data!;
                  if (articles.isEmpty) {
                    return const Center(child: Text('Chưa có thông báo'));
                  }
                  final now = DateTime.now();
                  final groups = <int, List<ArticleModel>>{};
                  for (final article in articles) {
                    final days = NotificationViewModel.daysAgo(
                      article.date,
                      now,
                    );
                    groups.putIfAbsent(days, () => []).add(article);
                  }
                  return ListView(
                    children: [
                      for (final group in groups.entries) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                          child: Text(
                            group.key == 0
                                ? 'Today'
                                : group.key == 1
                                ? '1 day ago'
                                : '${group.key} days ago',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        for (final article in group.value)
                          _tile(
                            article,
                            NotificationViewModel.isNewUnread(
                              article,
                              readSnapshot.data!,
                              now,
                            ),
                          ),
                      ],
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _tile(ArticleModel article, bool isNew) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: article.image.trim().isEmpty
          ? null
          : ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ArticleImage(
                article.image,
                width: 80,
                height: 72,
                fit: BoxFit.cover,
              ),
            ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isNew)
            const Text(
              'New articles',
              style: TextStyle(
                color: Colors.red,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          Text(
            article.title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      subtitle: Text(
        DateFormat('dd/MM/yyyy HH:mm').format(article.date.toLocal()),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ArticleDetail(article: article)),
      ),
    );
  }
}
