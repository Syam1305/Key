import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DeviceId {
  DeviceId._();

  static const _storage = FlutterSecureStorage();
  static const _key = 'device_id';

  static Future<String> get() async {
    final existing = await _storage.read(key: _key);

    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    final random = Random.secure();

    final id = List.generate(
      32,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();

    await _storage.write(
      key: _key,
      value: id,
    );

    return id;
  }
}
