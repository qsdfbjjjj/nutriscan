import 'package:flutter_test/flutter_test.dart';
import 'package:nutriscan/core/error/failures.dart';
import 'package:nutriscan/data/datasources/local/auth_local_data_source.dart';
import 'package:nutriscan/data/repositories/local_auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late LocalAuthRepository repository;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repository = LocalAuthRepository(AuthLocalDataSource(await SharedPreferences.getInstance()));
  });

  test('register сохраняет пользователя, email в нижнем регистре', () async {
    final user = await repository.register(
      name: ' Даниял ',
      email: 'D@Mail.com',
      password: '123456',
    );
    expect(user.name, 'Даниял');
    expect(user.email, 'd@mail.com');
    expect(repository.currentUser, user);
  });

  test('signOut удаляет пользователя и сообщает в поток', () async {
    await repository.signInWithEmail(email: 'a@b.kz', password: '123456');
    final next = repository.authStateChanges().first;
    await repository.signOut();
    expect(await next, isNull);
    expect(repository.currentUser, isNull);
  });

  test('Google без Firebase недоступен', () {
    expect(repository.signInWithGoogle(), throwsA(isA<AuthFailure>()));
  });
}
