import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../domain/baseline_payload.dart';
import '../domain/user_profile.dart';

enum AuthStatus {
  unauthenticated,
  authenticatedNeedsBaseline,
  authenticated,
}

class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;

  UserProfile? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserProfile? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthStatus get status {
    final current = _user;

    if (current == null) {
      return AuthStatus.unauthenticated;
    }

    if (!current.baselineCompleted) {
      return AuthStatus.authenticatedNeedsBaseline;
    }

    return AuthStatus.authenticated;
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

  Future<bool> sendPasswordResetEmail(String email) async {
    var sent = false;
    await _run(() async {
      await _repository.sendPasswordResetEmail(email);
      sent = true;
    });
    return sent;
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _user = null;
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
