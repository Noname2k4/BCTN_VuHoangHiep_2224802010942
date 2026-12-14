import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

class PushService extends ChangeNotifier with WidgetsBindingObserver {
  static final instance = PushService();
  final messengerKey = GlobalKey<ScaffoldMessengerState>();
  bool enabled = false;
  bool busy = false;
  SharedPreferences? _prefs;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    WidgetsBinding.instance.addObserver(this);
    _prefs = await SharedPreferences.getInstance();
    FirebaseMessaging.instance.onTokenRefresh.listen((_) => refresh());
    FirebaseMessaging.onMessage.listen((message) {
      if (enabled && message.notification != null) {
        messengerKey.currentState?.showSnackBar(SnackBar(
          content: Text(message.notification!.title ?? 'Có bài viết mới'),
        ));
      }
    });
    if (!_prefs!.containsKey('pushEnabled')) {
      await setEnabled(true, openSettings: false);
    } else {
      await refresh();
    }
  }

  Future<void> refresh() async {
    try {
      final settings = await FirebaseMessaging.instance.getNotificationSettings();
      enabled = (_prefs?.getBool('pushEnabled') ?? false) &&
          settings.authorizationStatus == AuthorizationStatus.authorized;
      if (enabled) {
        await FirebaseMessaging.instance.subscribeToTopic('new_articles');
      } else {
        await FirebaseMessaging.instance.unsubscribeFromTopic('new_articles');
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Push synchronization failed: $e');
    }
  }

  Future<void> setEnabled(bool value, {bool openSettings = true}) async {
    if (busy) return;
    busy = true;
    notifyListeners();
    try {
      await _prefs!.setBool('pushEnabled', value);
      if (value) {
        final settings = await FirebaseMessaging.instance.requestPermission();
        if (settings.authorizationStatus != AuthorizationStatus.authorized && openSettings) {
          await openAppSettings();
        }
      }
      await refresh();
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(refresh());
  }
}
