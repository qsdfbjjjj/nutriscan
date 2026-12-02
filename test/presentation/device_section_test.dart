import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nutriscan/core/services/app_config.dart';
import 'package:nutriscan/core/services/crash_reporter.dart';
import 'package:nutriscan/data/datasources/local/settings_local_data_source.dart';
import 'package:nutriscan/data/datasources/native/device_info_channel.dart';
import 'package:nutriscan/domain/entities/device_info.dart';
import 'package:nutriscan/presentation/settings/device_section.dart';
import 'package:nutriscan/presentation/settings/settings_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockChannel extends Mock implements DeviceInfoChannel {}

void main() {
  late SettingsProvider settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = SettingsProvider(SettingsLocalDataSource(await SharedPreferences.getInstance()));
  });

  Widget wrap(DeviceInfoChannel channel) => ChangeNotifierProvider.value(
        value: settings,
        child: MaterialApp(
          home: Scaffold(
            body: DeviceSection(
              channel: channel,
              crashReporter: const CrashReporter(enabled: false),
              config: const AppConfig(firebaseReady: false),
            ),
          ),
        ),
      );

  testWidgets('показывает модель и заряд из Platform Channel', (tester) async {
    final channel = MockChannel();
    when(() => channel.getDeviceInfo()).thenAnswer((_) async => const DeviceInfo(
          manufacturer: 'Xiaomi',
          model: 'Redmi Note 12',
          androidVersion: '13 (API 33)',
          batteryLevel: 76,
        ));

    await tester.pumpWidget(wrap(channel));
    await tester.pumpAndSettle();

    expect(find.text('Xiaomi Redmi Note 12'), findsOneWidget);
    expect(find.textContaining('76%'), findsOneWidget);
    expect(find.textContaining('локальный режим'), findsOneWidget);
  });

  testWidgets('на платформе без канала — пояснение', (tester) async {
    final channel = MockChannel();
    when(() => channel.getDeviceInfo()).thenAnswer((_) async => null);

    await tester.pumpWidget(wrap(channel));
    await tester.pumpAndSettle();

    expect(find.textContaining('Доступно только на Android'), findsOneWidget);
    expect(find.text('Отправить тестовый отчёт'), findsNothing);
  });
}
