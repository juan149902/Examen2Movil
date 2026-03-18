import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  StreamSubscription<User?>? _authSubscription;

  User? _user;
  bool _isLoading = false;
  bool _isInitializing = true;

  AuthProvider() {
    _user = _firebaseAuth.currentUser;
    _authSubscription = _firebaseAuth.authStateChanges().listen((user) {
      _user = user;
      _isInitializing = false;
      notifyListeners();
    });
  }

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;

  Future<bool> signIn({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    _setLoading(true);
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return true;
    } on FirebaseAuthException catch (e) {
      _showError(context, _mapFirebaseAuthError(e));
      return false;
    } catch (_) {
      _showError(context, 'Ocurrio un error inesperado. Intenta nuevamente.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    _setLoading(true);
    try {
      await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return true;
    } on FirebaseAuthException catch (e) {
      _showError(context, _mapFirebaseAuthError(e));
      return false;
    } catch (_) {
      _showError(context, 'Ocurrio un error inesperado. Intenta nuevamente.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut(BuildContext context) async {
    _setLoading(true);
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      _showError(context, _mapFirebaseAuthError(e));
    } catch (_) {
      _showError(context, 'No se pudo cerrar sesion. Intenta nuevamente.');
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _mapFirebaseAuthError(FirebaseAuthException exception) {
    switch (exception.code) {
      case 'invalid-email':
        return 'El correo electronico no es valido.';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada.';
      case 'user-not-found':
        return 'No existe una cuenta con ese correo.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contrasena incorrectos.';
      case 'email-already-in-use':
        return 'Este correo ya esta registrado.';
      case 'weak-password':
        return 'La contrasena debe tener al menos 6 caracteres.';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta de nuevo mas tarde.';
      default:
        return exception.message ?? 'Error de autenticacion.';
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
