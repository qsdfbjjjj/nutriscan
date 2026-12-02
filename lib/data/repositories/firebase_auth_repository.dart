import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/error/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Firebase Authentication: email/пароль и вход через Google.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, [GoogleSignIn? googleSignIn])
      : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  bool _googleInitialized = false;

  @override
  AppUser? get currentUser => _map(_auth.currentUser);

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(_map);

  @override
  Future<AppUser> signInWithEmail({required String email, required String password}) =>
      _guard(() async {
        final credential = await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        return _map(credential.user)!;
      });

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) =>
      _guard(() async {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        final user = credential.user!;
        await user.updateDisplayName(name.trim());
        await user.reload();
        return _map(_auth.currentUser ?? user)!;
      });

  @override
  Future<AppUser> signInWithGoogle() => _guard(() async {
        if (kIsWeb) {
          // В браузере — всплывающее окно Google.
          final credential = await _auth.signInWithPopup(GoogleAuthProvider());
          return _map(credential.user)!;
        }
        if (!_googleInitialized) {
          await _googleSignIn.initialize();
          _googleInitialized = true;
        }
        final account = await _googleSignIn.authenticate();
        final idToken = account.authentication.idToken;
        final credential = GoogleAuthProvider.credential(idToken: idToken);
        final result = await _auth.signInWithCredential(credential);
        return _map(result.user)!;
      });

  @override
  Future<void> signOut() async {
    if (!kIsWeb && _googleInitialized) await _googleSignIn.signOut();
    await _auth.signOut();
  }

  /// Ошибки Firebase и Google → AuthFailure с кодом, понятным экрану.
  Future<AppUser> _guard(Future<AppUser> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.code, e.message);
    } on GoogleSignInException catch (e) {
      throw AuthFailure(
        e.code == GoogleSignInExceptionCode.canceled ? 'cancelled' : 'google-failed',
        e.description,
      );
    }
  }

  static AppUser? _map(User? user) {
    if (user == null) return null;
    final email = user.email ?? '';
    final name = (user.displayName?.isNotEmpty ?? false)
        ? user.displayName!
        : email.split('@').first;
    return AppUser(id: user.uid, name: name, email: email);
  }
}
