import 'package:equatable/equatable.dart';

/// Пользователь приложения.
/// [id] — uid из Firebase Authentication (в локальном режиме — email).
class AppUser extends Equatable {
  const AppUser({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;

  @override
  List<Object?> get props => [id, name, email];
}
