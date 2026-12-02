import 'package:dio/dio.dart';

import '../../../core/error/failures.dart';
import '../../../domain/entities/store.dart';

/// Магазины рядом — открытый Overpass API (данные OpenStreetMap), ключ не нужен.
/// https://wiki.openstreetmap.org/wiki/Overpass_API
class OverpassApi {
  OverpassApi([Dio? dio])
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 25),
            ));

  final Dio _dio;

  static const endpoint = 'https://overpass-api.de/api/interpreter';

  /// Продуктовые магазины: супермаркеты, магазины у дома, бакалея.
  static String buildQuery(GeoPoint p, int radius) =>
      '[out:json][timeout:20];'
      '(node["shop"~"supermarket|convenience|grocery|greengrocer"]'
      '(around:$radius,${p.latitude},${p.longitude}););'
      'out 50;';

  Future<List<Store>> fetchStores(GeoPoint point, int radius) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        endpoint,
        data: {'data': buildQuery(point, radius)},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      return parse(response.data ?? const {});
    } on DioException catch (e) {
      throw switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout =>
          NetworkFailure(e.message),
        _ => ServerFailure(e.message),
      };
    }
  }

  /// JSON Overpass → список магазинов. Без названия — подставляем тип.
  static List<Store> parse(Map<String, dynamic> json) {
    final elements = json['elements'];
    if (elements is! List) return const [];
    return [
      for (final e in elements.whereType<Map<String, dynamic>>())
        if (e['lat'] is num && e['lon'] is num)
          Store(
            id: '${e['id']}',
            name: _name(e['tags']),
            latitude: (e['lat'] as num).toDouble(),
            longitude: (e['lon'] as num).toDouble(),
            type: (e['tags'] as Map?)?['shop'] as String?,
          ),
    ];
  }

  static String _name(Object? tags) {
    if (tags is! Map) return 'Магазин';
    for (final key in ['name:ru', 'name', 'brand', 'name:kk', 'name:en']) {
      final v = tags[key];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return 'Магазин';
  }
}
