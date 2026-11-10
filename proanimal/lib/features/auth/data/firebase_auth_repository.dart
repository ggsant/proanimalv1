import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../models/auth_user.dart';
import 'auth_repository.dart';

/// Implementação do [AuthRepository] com o Firebase Authentication e a lista
/// de administradores em `admins/{uid}` (ADR 0006).
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({fb.FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? fb.FirebaseAuth.instance,
      _db = firestore ?? FirebaseFirestore.instance;

  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _db;

  AuthUser? _map(fb.User? user) =>
      user == null ? null : AuthUser(uid: user.uid, email: user.email);

  @override
  Future<AuthUser?> restoreSession() async =>
      _map(await _auth.authStateChanges().first);

  @override
  Stream<AuthUser?> userChanges() => _auth.authStateChanges().map(_map);

  @override
  Future<AuthUser> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _map(credential.user)!;
    } on fb.FirebaseAuthException catch (e) {
      throw AuthFailure(switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' ||
        'invalid-email' ||
        'user-disabled' => AuthFailureKind.invalidCredentials,
        'too-many-requests' => AuthFailureKind.tooManyRequests,
        'network-request-failed' => AuthFailureKind.network,
        _ => AuthFailureKind.unknown,
      });
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<bool> isAdmin(String uid) async {
    try {
      return (await _db.collection('admins').doc(uid).get()).exists;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return false;
      throw const AuthFailure(AuthFailureKind.network);
    }
  }
}
