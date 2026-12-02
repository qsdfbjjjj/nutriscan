import 'package:equatable/equatable.dart';

/// Данные об устройстве, полученные через собственный Platform Channel (Kotlin).
class DeviceInfo extends Equatable {
  const DeviceInfo({
    required this.manufacturer,
    required this.model,
    required this.androidVersion,
    required this.batteryLevel,
  });

  final String manufacturer;
  final String model;
  final String androidVersion;

  /// Заряд батареи в процентах, -1 если неизвестно.
  final int batteryLevel;

  @override
  List<Object?> get props => [manufacturer, model, androidVersion, batteryLevel];
}
