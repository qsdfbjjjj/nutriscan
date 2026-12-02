import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriscan/data/datasources/native/device_info_channel.dart';
import 'package:nutriscan/domain/entities/device_info.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = DeviceInfoChannel.channel;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('getDeviceInfo разбирает ответ Kotlin-стороны', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'getDeviceInfo');
      return {
        'manufacturer': 'Samsung',
        'model': 'SM-A525F',
        'androidVersion': '14 (API 34)',
        'batteryLevel': 87,
      };
    });

    final info = await const DeviceInfoChannel().getDeviceInfo();

    expect(
      info,
      const DeviceInfo(
        manufacturer: 'Samsung',
        model: 'SM-A525F',
        androidVersion: '14 (API 34)',
        batteryLevel: 87,
      ),
    );
  });

  test('getBatteryLevel возвращает процент', () async {
    messenger.setMockMethodCallHandler(channel, (call) async => 42);
    expect(await const DeviceInfoChannel().getBatteryLevel(), 42);
  });

  test('нет нативной реализации (web/Windows) → null', () async {
    // Обработчик не задан → MissingPluginException.
    expect(await const DeviceInfoChannel().getDeviceInfo(), isNull);
    expect(await const DeviceInfoChannel().getBatteryLevel(), isNull);
  });

  test('ошибка на нативной стороне → null', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => throw PlatformException(code: 'UNAVAILABLE'),
    );
    expect(await const DeviceInfoChannel().getBatteryLevel(), isNull);
  });
}
