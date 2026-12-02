import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nutriscan/core/error/failures.dart';
import 'package:nutriscan/data/datasources/remote/overpass_api.dart';
import 'package:nutriscan/data/repositories/stores_repository_impl.dart';
import 'package:nutriscan/domain/entities/store.dart';

class MockDio extends Mock implements Dio {}

void main() {
  const center = GeoPoint(43.2380, 76.9454);

  group('OverpassApi.parse', () {
    test('берёт русское название, пропускает элементы без координат', () {
      final stores = OverpassApi.parse({
        'elements': [
          {
            'id': 1,
            'lat': 43.24,
            'lon': 76.95,
            'tags': {'shop': 'supermarket', 'name': 'Magnum', 'name:ru': 'Магнум'},
          },
          {'id': 2, 'tags': {'name': 'Без координат'}},
          {'id': 3, 'lat': 43.23, 'lon': 76.94, 'tags': {'shop': 'convenience'}},
        ],
      });

      expect(stores, hasLength(2));
      expect(stores.first.name, 'Магнум');
      expect(stores.first.type, 'supermarket');
      expect(stores.last.name, 'Магазин');
    });

    test('некорректный ответ → пустой список', () {
      expect(OverpassApi.parse({}), isEmpty);
      expect(OverpassApi.parse({'elements': 'oops'}), isEmpty);
    });

    test('запрос содержит радиус и координаты', () {
      final q = OverpassApi.buildQuery(center, 1500);
      expect(q, contains('around:1500,43.238,76.9454'));
      expect(q, contains('supermarket'));
    });
  });

  group('StoresRepositoryImpl', () {
    test('haversine: 1 градус широты ≈ 111 км', () {
      final d = StoresRepositoryImpl.haversine(const GeoPoint(0, 0), const GeoPoint(1, 0));
      expect(d, closeTo(111195, 100));
    });

    test('сортирует магазины по расстоянию', () async {
      final dio = MockDio();
      when(() => dio.post<Map<String, dynamic>>(
            any(),
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenAnswer((_) async => Response(
            requestOptions: RequestOptions(),
            data: {
              'elements': [
                {'id': 1, 'lat': 43.26, 'lon': 76.9454, 'tags': {'name': 'Далеко'}},
                {'id': 2, 'lat': 43.239, 'lon': 76.9454, 'tags': {'name': 'Близко'}},
              ],
            },
          ));

      final stores = await StoresRepositoryImpl(OverpassApi(dio)).findNearby(center);

      expect(stores.map((s) => s.name), ['Близко', 'Далеко']);
      expect(stores.first.distanceMeters, closeTo(111, 5));
    });

    test('нет сети → NetworkFailure', () async {
      final dio = MockDio();
      when(() => dio.post<Map<String, dynamic>>(
            any(),
            data: any(named: 'data'),
            options: any(named: 'options'),
          )).thenThrow(DioException.connectionError(
        requestOptions: RequestOptions(),
        reason: 'offline',
      ));

      expect(
        StoresRepositoryImpl(OverpassApi(dio)).findNearby(center),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });
}
