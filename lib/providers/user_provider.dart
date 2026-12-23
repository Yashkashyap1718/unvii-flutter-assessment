import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/api_service.dart';

enum UserStatus { initial, loading, loaded, error }

class UserProvider extends ChangeNotifier {
  UserProvider({ApiService? apiService})
      : _apiService = apiService ?? ApiService(),
        _ownsApiService = apiService == null;

  final ApiService _apiService;
  final bool _ownsApiService;

  UserStatus _status = UserStatus.initial;
  List<UserModel> _users = [];
  String _searchQuery = '';
  String? _errorMessage;
  bool _hasFetched = false;
  bool _isDisposed = false;

  UserStatus get status => _status;
  String get searchQuery => _searchQuery;
  String? get errorMessage => _errorMessage;
  int get totalUserCount => _users.length;
  bool get isLoading => _status == UserStatus.loading;
  bool get hasError => _status == UserStatus.error;

  UnmodifiableListView<UserModel> get filteredUsers {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return UnmodifiableListView(_users);
    }

    final matches = _users
        .where((user) => user.name.toLowerCase().contains(query))
        .toList();
    return UnmodifiableListView(matches);
  }

  Future<void> fetchUsers({bool forceRefresh = false}) async {
    if (_isDisposed) return;
    if (!forceRefresh && (_hasFetched || _status == UserStatus.loading)) {
      return;
    }

    _status = UserStatus.loading;
    _errorMessage = null;
    _safeNotify();

    try {
      final fetchedUsers = await _apiService.fetchUsers();
      _users = fetchedUsers;
      _hasFetched = true;
      _status = UserStatus.loaded;
      _errorMessage = null;
    } on ApiException catch (e) {
      _status = UserStatus.error;
      _errorMessage = e.message;
    } catch (_) {
      _status = UserStatus.error;
      _errorMessage = 'Something went wrong while fetching users.';
    } finally {
      _safeNotify();
    }
  }

  Future<void> retry() => fetchUsers(forceRefresh: true);

  void updateSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    _safeNotify();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    _safeNotify();
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    if (_ownsApiService) {
      _apiService.dispose();
    }
    super.dispose();
  }
}
