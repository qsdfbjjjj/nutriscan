import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/product.dart';
import '../../domain/repositories/user_data_repository.dart';
import '../models/product_model.dart';

/// Cloud Firestore. Структура:
///   users/{uid}                 — профиль и fcmToken
///   users/{uid}/favorites/{barcode} — избранные продукты
/// Доступ только владельцу — см. firestore.rules в корне проекта.
class FirestoreUserDataRepository implements UserDataRepository {
  FirestoreUserDataRepository(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  DocumentReference<Map<String, dynamic>>? get _userDoc {
    final uid = _auth.currentUser?.uid;
    return uid == null ? null : _firestore.collection('users').doc(uid);
  }

  @override
  Future<List<Product>> fetchFavorites() async {
    final doc = _userDoc;
    if (doc == null) return const [];
    final snapshot = await doc.collection('favorites').orderBy('addedAt').get();
    return snapshot.docs.map((d) => ProductModel.fromJson(d.data())).toList();
  }

  @override
  Future<void> saveFavorite(Product product) async {
    final doc = _userDoc;
    if (doc == null) return;
    await doc.collection('favorites').doc(product.barcode).set({
      ...ProductModel.toJson(product),
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> removeFavorite(String barcode) async {
    await _userDoc?.collection('favorites').doc(barcode).delete();
  }

  @override
  Future<void> saveFcmToken(String token) async {
    final user = _auth.currentUser;
    final doc = _userDoc;
    if (user == null || doc == null) return;
    await doc.set({
      'email': user.email,
      'name': user.displayName,
      'fcmToken': token,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
