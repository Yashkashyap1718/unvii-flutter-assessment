import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/user_model.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiService {
  ApiService({http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  static const String _usersUrl = 'https://jsonplaceholder.typicode.com/users';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;
  final bool _ownsClient;

  Future<List<UserModel>> fetchUsers() async {
    final uri = Uri.parse(_usersUrl);

    try {
      final response = await _client.get(
        uri,
        headers: const {'Accept': 'application/json'},
      ).timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException(
          _statusCodeMessage(response.statusCode),
          statusCode: response.statusCode,
        );
      }

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const FormatException('Expected a JSON list of users.');
      }

      return decoded.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid user entry in API response.');
        }
        return UserModel.fromJson(item);
      }).toList();
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'The request timed out. Please check your connection and try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Unable to connect to the server. Please check your internet connection.',
      );
    } on FormatException {
      throw const ApiException(
        'Received invalid data from the server. Please try again later.',
      );
    } catch (_) {
      throw const ApiException(
        'An unexpected error occurred while loading users.',
      );
    }
  }

  String _statusCodeMessage(int statusCode) {
    if (statusCode == 404) {
      return 'Requested user data was not found (Error 404).';
    }
    if (statusCode >= 500) {
      return 'The server encountered an error (Error $statusCode). Please try again later.';
    }
    return 'Failed to load users (Error $statusCode). Please try again.';
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}
