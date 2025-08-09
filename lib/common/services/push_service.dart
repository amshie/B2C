import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'api_client.dart';

class PushService {
  PushService(this._api);
  final ApiClient _api;

  static bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    if (Platform.isIOS) {
      await FirebaseMessaging.instance.requestPermission(alert: true, badge: true, sound: true);
    }

    final token = await FirebaseMessaging.instance.getToken();
    if (token != null) {
      try {
        await _api.client.post('/devices/register', data: {
          'token': token,
          'platform': Platform.isIOS ? 'ios' : 'android',
        });
      } catch (e) {
        if (kDebugMode) print('Device register failed: $e');
      }
    }

    FirebaseMessaging.instance.onTokenRefresh.listen((t) async {
      try {
        await _api.client.post('/devices/register', data: {
          'token': t,
          'platform': Platform.isIOS ? 'ios' : 'android',
        });
      } catch (_) {}
    });
  }
}
