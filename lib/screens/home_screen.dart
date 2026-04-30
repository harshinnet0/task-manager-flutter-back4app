import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/parse_service.dart';
import '../widgets/task_card.dart';
import '../utils/ui_helpers.dart';
import 'add_edit_task_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ParseService>(context, listen: false).fetchTasks();
    });
  }

  void _logout() async {
    final parseService = Provider.of<ParseService>(context, listen: false);
    final confirm = await UIHelpers.showConfirmationDialog(
      context, 
      'Logout', 
      'Are you sure you want to log out?'
    );
    if (!confirm) return;

    await parseService.logout();
    if (!mounted) return;
    
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _deleteTask(String id) async {
    final parseService = Provider.of<ParseService>(context, listen: false);
    final confirm = await UIHelpers.showConfirmationDialog(
      context,
      'Delete Task',
      'Are you sure you want to delete this task? This action cannot be undone.',
    );

    if (!confirm) return;

    final error = await parseService.deleteTask(id);
    if (!mounted) return;
    
    if (error != null) {
      UIHelpers.showErrorDialog(context, 'Delete Failed', error);
    } else {
      UIHelpers.showSuccessSnackbar(context, 'Task deleted successfully');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('My Tasks', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Consumer<ParseService>(
        builder: (context, parseService, child) {
          if (parseService.isLoading && parseService.tasks.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (parseService.tasks.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.task, size: 80, color: Colors.blueAccent),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'All caught up!',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You have no tasks pending.\nTap the + button to add a new task.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade600, height: 1.5),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => parseService.fetchTasks(),
            color: Theme.of(context).primaryColor,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 12, bottom: 80),
              itemCount: parseService.tasks.length,
              itemBuilder: (context, index) {
                final task = parseService.tasks[index];
                return TaskCard(
                  task: task,
                  onEdit: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddEditTaskScreen(task: task),
                      ),
                    );
                  },
                  onDelete: () => _deleteTask(task.id),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
          );
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Task', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 4,
      ),
    );
  }
}
