
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = 'http://127.0.0.1:3000';
  static const String _tokenKey = 'smart_library_jwt';

  final FlutterSecureStorage _storage =
      const FlutterSecureStorage();

  Future<Map<String, dynamic>> _request({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final uri = Uri.parse('$baseUrl$path');

    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    late http.Response response;

    switch (method) {
      case 'GET':
        response = await http.get(uri, headers: headers);
        break;
      case 'POST':
        response = await http.post(
          uri,
          headers: headers,
          body: jsonEncode(body ?? {}),
        );
        break;
      case 'PATCH':
        response = await http.patch(
          uri,
          headers: headers,
          body: jsonEncode(body ?? {}),
        );
        break;
      default:
        throw Exception('Unsupported request method.');
    }

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Unexpected response from the server.');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] == false) {
      throw Exception(
        decoded['message']?.toString() ?? 'Request failed.',
      );
    }

    return decoded;
  }

  Future<void> register({
    required String collegeEmail,
    required String password,
  }) async {
    await _request(
      method: 'POST',
      path: '/api/auth/register',
      body: {
        'collegeEmail': collegeEmail.trim().toLowerCase(),
        'password': password,
      },
    );
  }

  Future<void> verifyEmail({
    required String collegeEmail,
    required String code,
  }) async {
    await _request(
      method: 'POST',
      path: '/api/auth/verify-email',
      body: {
        'collegeEmail': collegeEmail.trim().toLowerCase(),
        'code': code.trim(),
      },
    );
  }

  Future<Map<String, dynamic>> login({
    required String collegeEmail,
    required String password,
  }) async {
    final result = await _request(
      method: 'POST',
      path: '/api/auth/login',
      body: {
        'collegeEmail': collegeEmail.trim().toLowerCase(),
        'password': password,
      },
    );

    final token = result['token']?.toString();

    if (token == null || token.isEmpty) {
      throw Exception('The server did not return a login token.');
    }

    await _storage.write(key: _tokenKey, value: token);

    return Map<String, dynamic>.from(
      result['student'] as Map,
    );
  }

  Future<String?> getToken() {
    return _storage.read(key: _tokenKey);
  }

  Future<Map<String, dynamic>> getMe() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in first.');
    }

    final result = await _request(
      method: 'GET',
      path: '/api/auth/me',
      token: token,
    );

    return Map<String, dynamic>.from(
      result['student'] as Map,
    );
  }

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String branch,
    required int year,
    required String registrationNumber,
    required String dateOfBirth,
  }) async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in first.');
    }

    final result = await _request(
      method: 'PATCH',
      path: '/api/auth/profile',
      token: token,
      body: {
        'name': name.trim(),
        'branch': branch.trim(),
        'year': year,
        'registrationNumber': registrationNumber.trim(),
        'dateOfBirth': dateOfBirth,
      },
    );

    return Map<String, dynamic>.from(
      result['student'] as Map,
    );
  }

  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
  }
}
