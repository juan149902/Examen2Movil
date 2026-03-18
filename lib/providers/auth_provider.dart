import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    _session = _supabase.auth.currentSession;
    _authSubscription = _supabase.auth.onAuthStateChange.listen((event) {
      _session = event.session;
      notifyListeners();
    });
  }

  final SupabaseClient _supabase = Supabase.instance.client;

  Session? _session;
  bool _isLoading = false;
  StreamSubscription<AuthState>? _authSubscription;

  Session? get session => _session;
  bool get isLoading => _isLoading;

  Future<void> signUp({required String email, required String password}) async {
    _setLoading(true);
    try {
      await _supabase.auth.signUp(email: email, password: password);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    _setLoading(true);
    try {
      await _supabase.auth.signInWithPassword(email: email, password: password);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _supabase.auth.signOut();
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
