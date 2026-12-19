import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/article_model.dart';
import '../viewmodel/notification_viewmodel.dart';
import '../users/view/notification/notification_screen.dart';

/// Uses the same articles and per-account read history as Notifications.
class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key, required this.color});
  final Color color;

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell>
    with WidgetsBindingObserver {
  final _vm = NotificationViewModel();
  late final _authChanges = FirebaseAuth.instance.authStateChanges();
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
    _midnightTimer = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      () {
        if (!mounted) return;
        setState(() {});
        _scheduleMidnight();
      },
    );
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
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: _authChanges,
    builder: (context, auth) {
      final uid = auth.data?.uid;
      return StreamBuilder<Set<String>>(
        key: ValueKey(uid),
        stream: _vm.readArticleIds(uid),
        builder: (context, read) => StreamBuilder<List<ArticleModel>>(
          stream: _vm.articlesStream,
          builder: (context, articles) {
            final count =
                auth.connectionState == ConnectionState.waiting ||
                    !read.hasData ||
                    read.hasError ||
                    articles.hasError
                ? 0
                : NotificationViewModel.unreadCount(
                    articles.data ?? [],
                    read.data!,
                    DateTime.now(),
                  );
            return IconButton(
              tooltip: count == 0 ? 'Notifications' : '$count unread articles',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
              ),
              icon: Badge(
                isLabelVisible: count > 0,
                backgroundColor: const Color(0xFFE53935),
                textColor: Colors.white,
                largeSize: 18,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.topRight,
                offset: const Offset(2, -3),
                textStyle: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
                label: Text(count > 99 ? '99+' : '$count'),
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: widget.color,
                  size: 26,
                ),
              ),
            );
          },
        ),
      );
    },
  );
}
