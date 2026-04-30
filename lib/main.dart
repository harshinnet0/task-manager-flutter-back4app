import 'package:flutter/material.dart';
import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:provider/provider.dart';

import 'utils/constants.dart';
import 'services/parse_service.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Back4App
  await Parse().initialize(
    Constants.appId,
    Constants.serverUrl,
    clientKey: Constants.clientKey,
    autoSendSessionId: true,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => ParseService(),
      child: const TaskManagerApp(),
    ),
  );
}

class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.blueAccent,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        scaffoldBackgroundColor: Colors.grey.shade50,
        fontFamily: 'Roboto', // Modern default font
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Colors.blueAccent,
          iconTheme: IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
      home: Consumer<ParseService>(
        builder: (context, parseService, child) {
          // While checking login status initially
          if (parseService.isLoading && parseService.currentUser == null && parseService.tasks.isEmpty) {
            return const Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Loading Session...', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            );
          }

          // If logged in, go Home. Otherwise, go to Login
          if (parseService.currentUser != null) {
            return const HomeScreen();
          } else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
}
