import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/network/api_client.dart';
import '../domain/baseline_payload.dart';
import '../domain/user_profile.dart';

abstract class AuthRepository {
  Future<UserProfile?> restoreSession();

  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String password,
    String? phoneNumber,
  });

  Future<UserProfile> login({
    required String email,
    required String password,
  });

  Future<UserProfile> completeBaseline(BaselinePayload payload);

  Future<UserProfile> updateProfile({
    required String fullName,
    required int age,
    required double heightCm,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}

class FirebaseBackendAuthRepository implements AuthRepository {
  FirebaseBackendAuthRepository({
    FirebaseAuth? firebaseAuth,
    ApiClient? apiClient,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _apiClient = apiClient ?? ApiClient();

  final FirebaseAuth _firebaseAuth;
  final ApiClient _apiClient;

  @override
  Future<UserProfile?> restoreSession() async {
    if (_firebaseAuth.currentUser == null) {
      return null;
    }

    try {
      final token = await _idToken();
      final response = await _apiClient.get('/auth/me', token: token);
      return _userFromResponse(response);
    } catch (_) {
      await _firebaseAuth.signOut();
      return null;
    }
  }

  @override
  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String password,
    String? phoneNumber,
  }) async {
    await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _firebaseAuth.currentUser?.updateDisplayName(fullName);
    final token = await _idToken();
    final response = await _apiClient.post(
      '/auth/register',
      token: token,
      body: {
        'fullName': fullName,
        'phoneNumber': phoneNumber,
      },
    );

    return _userFromResponse(response);
  }

  @override
  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final token = await _idToken();
    final response = await _apiClient.post('/auth/login', token: token);

    return _userFromResponse(response);
  }

  @override
  Future<UserProfile> completeBaseline(BaselinePayload payload) async {
    final token = await _idToken();
    final response = await _apiClient.put(
      '/users/me/baseline',
      token: token,
      body: payload.toJson(),
    );

    return _userFromResponse(response);
  }

  @override
  Future<UserProfile> updateProfile({
    required String fullName,
    required int age,
    required double heightCm,
  }) async {
    final token = await _idToken();
    final response = await _apiClient.put(
      '/users/me/profile',
      token: token,
      body: {
        'fullName': fullName,
        'age': age,
        'heightCm': heightCm,
      },
    );
    await _firebaseAuth.currentUser?.updateDisplayName(fullName);
    return _userFromResponse(response);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) {
    return _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> signOut() => _firebaseAuth.signOut();

  Future<String> _idToken() async {
    final token = await _firebaseAuth.currentUser?.getIdToken();

    if (token == null) {
      throw const ApiException('Sesi login tidak ditemukan');
    }

    return token;
  }
}

class LocalDemoAuthRepository implements AuthRepository {
  UserProfile? _profile;

  @override
  Future<UserProfile?> restoreSession() async {
    return _profile;
  }

  @override
  Future<UserProfile> register({
    required String fullName,
    required String email,
    required String password,
    String? phoneNumber,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _profile = UserProfile(
      uid: 'demo-user',
      role: 'responden',
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      baselineCompleted: false,
    );

    return _profile!;
  }

  @override
  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _profile ??= UserProfile(
      uid: 'demo-user',
      role: 'responden',
      fullName: 'Ibu Sari',
      email: email,
      baselineCompleted: false,
    );

    return _profile!;
  }

  @override
  Future<UserProfile> completeBaseline(BaselinePayload payload) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final current = _profile;

    if (current == null) {
      throw const ApiException('Sesi login tidak ditemukan');
    }

    _profile = current.copyWith(
      baselineCompleted: true,
      age: payload.age,
      heightCm: payload.heightCm,
      baselineWeightKg: payload.baselineWeightKg,
      baselineSystolic: payload.baselineSystolic,
      baselineDiastolic: payload.baselineDiastolic,
    );

    return _profile!;
  }

  @override
  Future<UserProfile> updateProfile({
    required String fullName,
    required int age,
    required double heightCm,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final current = _profile;
    if (current == null) throw const ApiException('Sesi login tidak ditemukan');
    _profile = current.copyWith(
      fullName: fullName,
      age: age,
      heightCm: heightCm,
    );
    return _profile!;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  @override
  Future<void> signOut() async {
    _profile = null;
  }
}

UserProfile _userFromResponse(Map<String, dynamic> response) {
  final data = response['data'] as Map<String, dynamic>? ?? {};
  final user = data['user'] as Map<String, dynamic>? ?? {};

  return UserProfile.fromJson(user);
}
