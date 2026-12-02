import 'package:flutter/material.dart';

import '../../core/di/injector.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/services/app_config.dart';
import '../../core/services/crash_reporter.dart';
import '../../data/datasources/native/device_info_channel.dart';
import '../../domain/entities/device_info.dart';

/// Настройки → «Устройство»: данные из собственного Platform Channel (неделя 11)
/// и проверка Crashlytics (неделя 14).
class DeviceSection extends StatefulWidget {
  const DeviceSection({super.key, this.channel, this.crashReporter, this.config});

  // Параметры — для подмены в тестах; по умолчанию берём из DI.
  final DeviceInfoChannel? channel;
  final CrashReporter? crashReporter;
  final AppConfig? config;

  @override
  State<DeviceSection> createState() => _DeviceSectionState();
}

class _DeviceSectionState extends State<DeviceSection> {
  late final DeviceInfoChannel _channel = widget.channel ?? sl<DeviceInfoChannel>();
  late final CrashReporter _crash = widget.crashReporter ?? sl<CrashReporter>();
  late final AppConfig _config = widget.config ?? sl<AppConfig>();
  late Future<DeviceInfo?> _info = _channel.getDeviceInfo();

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: FutureBuilder<DeviceInfo?>(
            future: _info,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const ListTile(
                  leading: Icon(Icons.phone_android),
                  title: LinearProgressIndicator(),
                );
              }
              final info = snapshot.data;
              if (info == null) {
                return ListTile(
                  leading: const Icon(Icons.phone_android),
                  title: Text(s.device),
                  subtitle: Text(s.deviceUnavailable),
                );
              }
              return ListTile(
                key: const Key('device_info'),
                leading: const Icon(Icons.phone_android),
                title: Text('${info.manufacturer} ${info.model}'),
                subtitle: Text('Android ${info.androidVersion}\n'
                    '${s.battery}: ${info.batteryLevel >= 0 ? '${info.batteryLevel}%' : '—'}'),
                isThreeLine: true,
                trailing: IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => setState(() => _info = _channel.getDeviceInfo()),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: Icon(
                  _config.firebaseReady ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
                ),
                title: const Text('Firebase'),
                subtitle: Text(_config.firebaseReady ? s.cloudSync : s.firebaseOff),
              ),
              if (_crash.enabled) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: Text(s.crashTest),
                  subtitle: Text(s.crashlytics),
                  onTap: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    await _crash.sendTestReport();
                    messenger.showSnackBar(SnackBar(content: Text(s.crashSent)));
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.warning_amber_outlined),
                  title: Text(s.crashForce),
                  onTap: _crash.crash,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
