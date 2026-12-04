import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutriscan/core/error/failures.dart';
import 'package:nutriscan/data/datasources/remote/open_food_facts_api.dart';

/// Подменный HTTP-адаптер: отдаёт заранее заданный ответ или ошибку.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Object Function(RequestOptions options) handler;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    final result = handler(options);
    if (result is DioExceptionType) {
      throw DioException(requestOptions: options, type: result);
    }
    final (int status, Object body) = result as (int, Object);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(OpenFoodFactsApi, _FakeAdapter) _api(Object Function(RequestOptions) handler) {
  final dio = OpenFoodFactsApi.createDio();
  final adapter = _FakeAdapter(handler);
  dio.httpClientAdapter = adapter;
  return (OpenFoodFactsApi(dio), adapter);
}

Map<String, dynamic> _p(
  String code,
  String name, {
  String? image = 'https://x/i.jpg',
}) => {'code': code, 'product_name': name, 'image_front_url': ?image};

void main() {
  group('getProduct', () {
    test('возвращает продукт по штрихкоду', () async {
      final (api, adapter) = _api(
        (_) => (
          200,
          {
            'status': 1,
            'product': {'product_name': 'Nutella'},
          },
        ),
      );
      final product = await api.getProduct('3017620422003');
      expect(product.barcode, '3017620422003');
      expect(product.name, 'Nutella');
      expect(adapter.last!.path, '/api/v2/product/3017620422003');
    });

    test('status 0 → NotFoundFailure', () async {
      final (api, _) = _api((_) => (200, {'status': 0}));
      expect(api.getProduct('1'), throwsA(isA<NotFoundFailure>()));
    });

    test('HTTP 404 → NotFoundFailure', () async {
      final (api, _) = _api((_) => (404, {'status': 0}));
      expect(api.getProduct('1'), throwsA(isA<NotFoundFailure>()));
    });

    test('нет сети → NetworkFailure', () async {
      final (api, _) = _api((_) => DioExceptionType.connectionError);
      expect(api.getProduct('1'), throwsA(isA<NetworkFailure>()));
    });

    test('прочие ошибки → ServerFailure', () async {
      final (api, _) = _api((_) => (500, {'error': 'boom'}));
      expect(api.getProduct('1'), throwsA(isA<ServerFailure>()));
    });
  });

  group('search', () {
    test('разбирает страницу и считает hasMore', () async {
      final (api, adapter) = _api(
        (_) => (
          200,
          {
            'count': 45,
            'products': [_p('111', 'Молоко'), _p('', 'Без кода'), 'мусор'],
          },
        ),
      );
      final result = await api.search('молоко', kazakhstanOnly: true);
      expect(result.products.map((p) => p.barcode), ['111']);
      expect(result.page, 1);
      expect(result.hasMore, isTrue);
      expect(adapter.last!.queryParameters['tag_0'], 'kazakhstan');
    });

    test('последняя страница → hasMore = false', () async {
      final (api, adapter) = _api(
        (_) => (
          200,
          {
            'count': 45,
            'products': [_p('111', 'Молоко')],
          },
        ),
      );
      final result = await api.search('молоко', page: 3);
      expect(result.hasMore, isFalse);
      expect(adapter.last!.queryParameters.containsKey('tag_0'), isFalse);
    });

    test('пустой ответ → пустой список', () async {
      final (api, _) = _api((_) => (200, <String, dynamic>{}));
      final result = await api.search('x');
      expect(result.products, isEmpty);
      expect(result.hasMore, isFalse);
    });

    test('таймаут → NetworkFailure', () async {
      final (api, _) = _api((_) => DioExceptionType.receiveTimeout);
      expect(api.search('x'), throwsA(isA<NetworkFailure>()));
    });
  });

  group('getPopularInKazakhstan', () {
    test(
      'оставляет только казахстанские продукты с нормальным названием и фото',
      () async {
        final (api, _) = _api(
          (_) => (
            200,
            {
              'products': [
                _p('4870001', 'Шоколад'),
                _p('4870002', 'unknown'),
                _p('4870003', '4870003'),
                _p('4870004', 'Без фото', image: null),
                _p('3000001', 'Импорт'),
              ],
            },
          ),
        );
        final result = await api.getPopularInKazakhstan();
        expect(result.products.map((p) => p.name), ['Шоколад']);
        expect(result.hasMore, isFalse);
      },
    );

    test('ошибка сервера → ServerFailure', () async {
      final (api, _) = _api((_) => DioExceptionType.badCertificate);
      expect(api.getPopularInKazakhstan(), throwsA(isA<ServerFailure>()));
    });
  });
}
