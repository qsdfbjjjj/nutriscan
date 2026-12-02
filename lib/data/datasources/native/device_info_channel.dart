import 'package:flutter/services.dart';

import '../../../domain/entities/device_info.dart';

/// Собственный Platform Channel (MethodChannel).
/// Нативная сторона — android/app/src/main/kotlin/.../MainActivity.kt.
/// На платформах без реализации (web, Windows) возвращает null.
class DeviceInfoChannel {
  const DeviceInfoChannel([this._channel = channel]);

  static const channel = MethodChannel('com.nutriscan/device');

  final MethodChannel _channel;

  Future<DeviceInfo?> getDeviceInfo() async {
    try {
      final map = await _channel.invokeMapMethod<String, Object?>('getDeviceInfo');
      if (map == null) return null;
      return DeviceInfo(
        manufacturer: map['manufacturer'] as String? ?? '',
        model: map['model'] as String? ?? '',
        androidVersion: map['androidVersion'] as String? ?? '',
        batteryLevel: (map['batteryLevel'] as int?) ?? -1,
      );
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<int?> getBatteryLevel() async {
    try {
      return await _channel.invokeMethod<int>('getBatteryLevel');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
