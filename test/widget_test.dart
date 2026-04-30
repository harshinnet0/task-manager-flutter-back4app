import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:assignment_2/main.dart';
import 'package:assignment_2/services/parse_service.dart';
import 'package:assignment_2/models/task_model.dart';

// Mock ParseService to bypass actual Back4App network calls during testing
class MockParseService extends ChangeNotifier implements ParseService {
  @override
  bool get isLoading => false;

  @override
  get currentUser => null;

  @override
  List<TaskModel> get tasks => [];

  @override
  Future<String?> fetchTasks() async => null;

  @override
  Future<String?> login(String email, String password) async => null;

  @override
  Future<void> logout() async {}

  @override
  Future<String?> register(String email, String password) async => null;

  @override
  Future<String?> createTask(String title, String description) async => null;

  @override
  Future<String?> updateTask(String id, String title, String description) async => null;

  @override
  Future<String?> deleteTask(String id) async => null;
}

void main() {
  testWidgets('Task Manager app loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame, injecting the Mock provider.
    await tester.pumpWidget(
      ChangeNotifierProvider<ParseService>(
        create: (_) => MockParseService(),
        child: const TaskManagerApp(),
      ),
    );

    // Verify that the MaterialApp loads properly.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
