import 'package:equatable/equatable.dart';

/// Продуктовый магазин рядом с пользователем.
class Store extends Equatable {
  const Store({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.type,
    this.distanceMeters,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;

  /// supermarket, convenience и т.п.
  final String? type;
  final double? distanceMeters;

  Store copyWith({double? distanceMeters}) => Store(
        id: id,
        name: name,
        latitude: latitude,
        longitude: longitude,
        type: type,
        distanceMeters: distanceMeters ?? this.distanceMeters,
      );

  @override
  List<Object?> get props => [id, name, latitude, longitude, type, distanceMeters];
}

/// Точка на карте.
class GeoPoint extends Equatable {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}
