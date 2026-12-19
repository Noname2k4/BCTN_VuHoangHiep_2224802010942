import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../users/view/notification/notification_screen.dart';

/// In-app article alerts. Does not require FCM or a deployed Cloud Function.
class PushService extends ChangeNotifier with WidgetsBindingObserver {
  static final instance = PushService();
  final messengerKey = GlobalKey<ScaffoldMessengerState>();
  final navigatorKey = GlobalKey<NavigatorState>();
  bool enabled = false;
  bool _permissionGranted = false;
  bool busy = false;
  SharedPreferences? _prefs;
  Future<void>? _initializing;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _articles;
  final Set<String> _seen = {};
  bool _hasBaseline = false;
  bool _foreground = true;

  Future<void> initialize() => _initializing ??= _initialize();

  Future<void> _initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await refreshPermission(requestIfUndetermined: true);
      WidgetsBinding.instance.addObserver(this);
      _foreground =
          WidgetsBinding.instance.lifecycleState == null ||
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
      _listenForArticles();
      notifyListeners();
    } catch (_) {
      _initializing = null;
      rethrow;
    }
  }

  void _listenForArticles() {
    _articles ??= FirebaseFirestore.instance
        .collection('articles')
        .orderBy('date', descending: true)
        .limit(50)
        .snapshots(includeMetadataChanges: true)
        .listen(
          (snapshot) {
            if (snapshot.metadata.isFromCache) return;
            final published = snapshot.docs.where(
              (doc) =>
                  !doc.metadata.hasPendingWrites &&
                  doc.data()['date'] is Timestamp,
            );
            final fresh = published
                .where(
                  (doc) =>
                      !_seen.contains(doc.id) &&
                      doc.data()['isVisible'] != false,
                )
                .toList();
            final shouldAlert = _hasBaseline && enabled && _foreground;
            _seen.addAll(published.map((doc) => doc.id));
            _hasBaseline = true;
            if (!shouldAlert || fresh.isEmpty) return;
            final title = fresh.first.data()['title'] ?? 'Newss';
            messengerKey.currentState?.hideCurrentSnackBar();
            messengerKey.currentState?.showSnackBar(
              SnackBar(
                duration: const Duration(seconds: 3),
                persist: false,
                content: Text(
                  fresh.length == 1
                      ? 'Có bài viết mới: $title'
                      : 'Có ${fresh.length} bài viết mới',
                ),
                action: SnackBarAction(
                  label: 'Xem',
                  onPressed: () => navigatorKey.currentState?.push(
                    MaterialPageRoute(builder: (_) => NotificationScreen()),
                  ),
                ),
              ),
            );
          },
          onError: (Object error) {
            debugPrint('Article notifications failed: $error');
          },
        );
  }

  Future<void> refreshPermission({bool requestIfUndetermined = false}) async {
    try {
      var settings = await FirebaseMessaging.instance.getNotificationSettings();
      if (requestIfUndetermined &&
          settings.authorizationStatus == AuthorizationStatus.notDetermined) {
        settings = await FirebaseMessaging.instance.requestPermission();
      }
      _permissionGranted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
      enabled = (_prefs?.getBool('pushEnabled') ?? true) && _permissionGranted;
      if (!enabled) messengerKey.currentState?.hideCurrentSnackBar();
      notifyListeners();
    } catch (error) {
      enabled = false;
      notifyListeners();
      debugPrint('Notification permission check failed: $error');
    }
  }

  Future<void> setEnabled(bool value) async {
    await initialize();
    if (busy) return;
    busy = true;
    notifyListeners();
    try {
      if (value) {
        await FirebaseMessaging.instance.requestPermission();
      }
      final saved = await _prefs!.setBool('pushEnabled', value);
      if (!saved) throw StateError('Could not save notification preference');
      await refreshPermission();
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) unawaited(refreshPermission());
  }
}
