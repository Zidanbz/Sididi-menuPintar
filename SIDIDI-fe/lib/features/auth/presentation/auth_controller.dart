import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../domain/baseline_payload.dart';
import '../domain/user_profile.dart';

enum AuthStatus {
  checkingSession,
  unauthenticated,
  authenticatedNeedsBaseline,
  authenticated,
}

class AuthController extends ChangeNotifier {
  AuthController(this._repository) {
    restoreSession();
  }

  final AuthRepository _repository;

  UserProfile? _user;
  bool _isLoading = false;
  bool _hasCheckedSession = false;
  String? _errorMessage;

  UserProfile? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthStatus get status {
    if (!_hasCheckedSession) {
      return AuthStatus.checkingSession;
    }

    final current = _user;

    if (current == null) {
      return AuthStatus.unauthenticated;
    }

    if (!current.baselineCompleted) {
      return AuthStatus.authenticatedNeedsBaseline;
    }

    return AuthStatus.authenticated;
  }

  Future<void> restoreSession() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _repository.restoreSession();
    } catch (_) {
      _user = null;
    } finally {
      _hasCheckedSession = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phoneNumber,
  }) async {
    await _run(() async {
      _user = await _repository.register(
        fullName: fullName,
        email: email,
        password: password,
        phoneNumber: phoneNumber,
      );
    });
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    await _run(() async {
      _user = await _repository.login(email: email, password: password);
    });
  }

  Future<void> completeBaseline(BaselinePayload payload) async {
    await _run(() async {
      _user = await _repository.completeBaseline(payload);
    });
  }

  Future<bool> updateProfile({
    required String fullName,
    required int age,
    required double heightCm,
  }) async {
    var updated = false;
    await _run(() async {
      _user = await _repository.updateProfile(
        fullName: fullName,
        age: age,
        heightCm: heightCm,
      );
      updated = true;
    });
    return updated;
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _repository.sendPasswordResetEmail(email);
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _user = null;
    _hasCheckedSession = true;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _run(Future<void> Function() action) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await action();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
