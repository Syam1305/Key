import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'device_id.dart';
import 'token_store.dart';

class GuestAuthService {
  GuestAuthService._();

  static Future<String> ensureToken() async {
    final existing = await TokenStore.accessToken();

    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    return _registerGuest();
  }

  static Future<String> refreshToken() async {
    final refresh = await TokenStore.refreshToken();

    if (refresh == null || refresh.isEmpty) {
      return _registerGuest();
    }

    final response = await http.post(
      Uri.parse('${AppConfig.dev.apiBaseUrl}/auth/refresh'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'refresh_token': refresh,
      }),
    );

    if (response.statusCode != 200) {
      return _registerGuest();
    }

    final json = jsonDecode(response.body);

    final accessToken = json['access_token'] as String;
    final refreshToken = json['refresh_token'] as String?;

    await TokenStore.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    return accessToken;
  }

  static Future<String> _registerGuest() async {
    final deviceId = await DeviceId.get();

    final response = await http.post(
      Uri.parse('${AppConfig.dev.apiBaseUrl}/auth/guest'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'device_id': deviceId,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Unable to obtain guest token.');
    }

    final json = jsonDecode(response.body);

    final accessToken = json['access_token'] as String;
    final refreshToken = json['refresh_token'] as String?;

    await TokenStore.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    return accessToken;
  }

  static Future<void> logout() async {
    await TokenStore.clear();
  }
}
