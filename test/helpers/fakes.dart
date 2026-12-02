import 'package:mocktail/mocktail.dart';
import 'package:nutriscan/domain/entities/product.dart';
import 'package:nutriscan/domain/repositories/auth_repository.dart';
import 'package:nutriscan/domain/repositories/product_repository.dart';
import 'package:nutriscan/domain/repositories/stores_repository.dart';
import 'package:nutriscan/domain/repositories/user_data_repository.dart';
import 'package:nutriscan/data/datasources/native/location_data_source.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockProductRepository extends Mock implements ProductRepository {}

class MockUserDataRepository extends Mock implements UserDataRepository {}

class MockStoresRepository extends Mock implements StoresRepository {}

class MockLocationDataSource extends Mock implements LocationDataSource {}

const milk = Product(
  barcode: '4870055002689',
  name: 'Молоко Lactel',
  brand: 'Lactel',
  nutriScore: 'b',
  nutriments: Nutriments(kcal: 52, proteins: 2.9, fat: 2.5, carbs: 4.7),
  allergens: ['молоко'],
);

const kefir = Product(barcode: '4870055000852', name: 'Кефир');
