import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'api_client.dart';

class SididiDataApi {
  SididiDataApi({ApiClient? client, FirebaseAuth? firebaseAuth})
      : _client = client ?? ApiClient(),
        _firebaseAuth = firebaseAuth;

  final ApiClient _client;
  final FirebaseAuth? _firebaseAuth;

  Future<List<Map<String, dynamic>>> foods() async {
    final response = await _client.get('/foods');
    return _list(response, 'foods');
  }

  Future<List<Map<String, dynamic>>> recipes() async {
    final response = await _client.get('/recipes');
    return _list(response, 'recipes');
  }

  Future<List<Map<String, dynamic>>> recommendations() async {
    final response = await _client.get('/recommendations');
    return _list(response, 'recommendations');
  }

  Future<List<Map<String, dynamic>>> educations() async {
    final response = await _client.get('/educations');
    return _list(response, 'educations');
  }

  Future<List<Map<String, dynamic>>> foodLogs() async {
    final response =
        await _client.get('/daily-food-logs', token: await _token());
    return _list(response, 'logs');
  }

  Future<Map<String, dynamic>> detectFoodPhoto({
    required String imageBase64,
    required String mimeType,
    required String mealCategory,
  }) async {
    final response = await _client.post(
      '/daily-food-logs/detect-photo',
      token: await _token(),
      body: {
        'imageBase64': imageBase64,
        'mimeType': mimeType,
        'mealCategory': mealCategory,
      },
    );
    return response['data'] as Map<String, dynamic>? ?? {};
  }

  Future<Map<String, dynamic>> createFoodLog(Map<String, dynamic> body) async {
    final response = await _client.post(
      '/daily-food-logs',
      token: await _token(),
      body: body,
    );
    return _object(response, 'log');
  }

  Future<Map<String, dynamic>> updateFoodLog(
    String id,
    Map<String, dynamic> body,
  ) async {
    final response = await _client.put(
      '/daily-food-logs/$id',
      token: await _token(),
      body: body,
    );
    return _object(response, 'log');
  }

  Future<void> deleteFoodLog(String id) async {
    await _client.delete('/daily-food-logs/$id', token: await _token());
  }

  Future<List<Map<String, dynamic>>> bloodPressures() async {
    final response =
        await _client.get('/blood-pressures', token: await _token());
    return _list(response, 'bloodPressures');
  }

  Future<Map<String, dynamic>> createBloodPressure(
    Map<String, dynamic> body,
  ) async {
    final response = await _client.post(
      '/blood-pressures',
      token: await _token(),
      body: body,
    );
    return _object(response, 'bloodPressure');
  }

  Future<List<Map<String, dynamic>>> weightLogs() async {
    final response = await _client.get('/weight-logs', token: await _token());
    return _list(response, 'weightLogs');
  }

  Future<Map<String, dynamic>> createWeightLog(
      Map<String, dynamic> body) async {
    final response = await _client.post(
      '/weight-logs',
      token: await _token(),
      body: body,
    );
    return _object(response, 'weightLog');
  }

  Future<String> _token() async {
    final auth =
        _firebaseAuth ?? (Firebase.apps.isEmpty ? null : FirebaseAuth.instance);
    final token = await auth?.currentUser?.getIdToken();
    if (token == null) throw const ApiException('Sesi backend tidak tersedia');
    return token;
  }

  List<Map<String, dynamic>> _list(
    Map<String, dynamic> response,
    String key,
  ) {
    final data = response['data'] as Map<String, dynamic>? ?? {};
    return (data[key] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  Map<String, dynamic> _object(
    Map<String, dynamic> response,
    String key,
  ) {
    final data = response['data'] as Map<String, dynamic>? ?? {};
    return data[key] as Map<String, dynamic>? ?? {};
  }
}
