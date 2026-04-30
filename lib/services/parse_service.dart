import 'dart:io';
import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import '../models/task_model.dart';

class ParseService extends ChangeNotifier {
  ParseUser? _currentUser;
  List<TaskModel> _tasks = [];
  bool _isLoading = false;

  ParseUser? get currentUser => _currentUser;
  List<TaskModel> get tasks => _tasks;
  bool get isLoading => _isLoading;

  ParseService() {
    _checkLoggedInUser();
  }

  // --- Utility ---
  
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Extracts error message from Parse response or handles generic exceptions.
  String _handleError(ParseResponse response) {
    return response.error?.message ?? 'An unknown backend error occurred.';
  }

  // --- Authentication ---
  
  Future<void> _checkLoggedInUser() async {
    _setLoading(true);
    try {
      final user = await ParseUser.currentUser();
      
      // Safe casting to avoid runtime exceptions
      if (user is ParseUser) {
        final sessionToken = user.sessionToken;
        if (sessionToken != null) {
          final response = await ParseUser.getCurrentUserFromServer(sessionToken);
          if (response?.success ?? false) {
            _currentUser = response!.result as ParseUser;
            await fetchTasks();
          } else {
            await user.logout();
            _currentUser = null;
          }
        }
      }
    } catch (e) {
      debugPrint('Error checking logged in user: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> register(String email, String password) async {
    _setLoading(true);
    try {
      final user = ParseUser(email, password, email);
      final response = await user.signUp();

      if (response.success) {
        _currentUser = response.result as ParseUser;
        return null; // Success
      } else {
        return _handleError(response);
      }
    } on SocketException {
      return 'No internet connection. Please check your network.';
    } catch (e) {
      return 'Registration failed: ${e.toString()}';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> login(String email, String password) async {
    _setLoading(true);
    try {
      final user = ParseUser(email, password, null);
      final response = await user.login();

      if (response.success) {
        _currentUser = response.result as ParseUser;
        await fetchTasks();
        return null; // Success
      } else {
        return _handleError(response);
      }
    } on SocketException {
      return 'No internet connection. Please check your network.';
    } catch (e) {
      return 'Login failed: ${e.toString()}';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      if (_currentUser != null) {
        await _currentUser!.logout();
        _currentUser = null;
        _tasks.clear();
      }
    } catch (e) {
      debugPrint('Logout error: $e');
    } finally {
      _setLoading(false);
    }
  }

  // --- Task CRUD Operations ---

  Future<String?> fetchTasks() async {
    if (_currentUser == null) return 'No user logged in';

    _setLoading(true);
    try {
      final query = QueryBuilder<ParseObject>(ParseObject('Task'))
        ..whereEqualTo('user', _currentUser)
        ..orderByDescending('createdAt');

      final response = await query.query();

      if (response.success) {
        _tasks = (response.results ?? [])
            .map((e) => TaskModel.fromParse(e as ParseObject))
            .toList();
        notifyListeners();
        return null;
      } else {
        return _handleError(response);
      }
    } on SocketException {
      return 'No internet connection.';
    } catch (e) {
      return 'Failed to fetch tasks: ${e.toString()}';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> createTask(String title, String description) async {
    if (_currentUser == null) return 'No user logged in';

    _setLoading(true);
    try {
      final task = ParseObject('Task')
        ..set('title', title)
        ..set('description', description)
        ..set('user', _currentUser);

      final response = await task.save();

      if (response.success) {
        await fetchTasks(); // Refresh tasks to include the new one properly
        return null;
      } else {
        return _handleError(response);
      }
    } on SocketException {
      return 'No internet connection.';
    } catch (e) {
      return 'Failed to create task: ${e.toString()}';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> updateTask(String id, String title, String description) async {
    _setLoading(true);
    try {
      final task = ParseObject('Task')
        ..objectId = id
        ..set('title', title)
        ..set('description', description);

      final response = await task.save();

      if (response.success) {
        await fetchTasks();
        return null;
      } else {
        return _handleError(response);
      }
    } on SocketException {
      return 'No internet connection.';
    } catch (e) {
      return 'Failed to update task: ${e.toString()}';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> deleteTask(String id) async {
    _setLoading(true);
    try {
      final task = ParseObject('Task')..objectId = id;
      final response = await task.delete();

      if (response.success) {
        await fetchTasks();
        return null;
      } else {
        return _handleError(response);
      }
    } on SocketException {
      return 'No internet connection.';
    } catch (e) {
      return 'Failed to delete task: ${e.toString()}';
    } finally {
      _setLoading(false);
    }
  }
}
