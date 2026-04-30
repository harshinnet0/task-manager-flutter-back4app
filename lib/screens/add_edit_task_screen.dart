import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task_model.dart';
import '../services/parse_service.dart';
import '../widgets/custom_text_field.dart';
import '../utils/ui_helpers.dart';

class AddEditTaskScreen extends StatefulWidget {
  final TaskModel? task; // If null, it's Add mode. If provided, it's Edit mode.

  const AddEditTaskScreen({super.key, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descController;

  bool get isEditMode => widget.task != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descController = TextEditingController(text: widget.task?.description ?? '');
  }

  void _saveTask() async {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      
      final parseService = Provider.of<ParseService>(context, listen: false);
      String? error;

      if (isEditMode) {
        error = await parseService.updateTask(
          widget.task!.id,
          _titleController.text.trim(),
          _descController.text.trim(),
        );
      } else {
        error = await parseService.createTask(
          _titleController.text.trim(),
          _descController.text.trim(),
        );
      }

      if (!mounted) return;

      if (error == null) {
        UIHelpers.showSuccessSnackbar(context, isEditMode ? 'Task updated successfully' : 'Task created successfully');
        Navigator.pop(context);
      } else {
        UIHelpers.showErrorDialog(context, 'Failed to Save', error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<ParseService>(context).isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Task' : 'New Task'),
        elevation: 0,
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _titleController,
                  labelText: 'Task Title',
                  prefixIcon: Icons.title,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Please enter a title';
                    if (val.trim().length > 50) return 'Title is too long (max 50 chars)';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                CustomTextField(
                  controller: _descController,
                  labelText: 'Task Description',
                  prefixIcon: Icons.description_outlined,
                  maxLines: 5,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Please enter a description';
                    return null;
                  },
                ),
                const SizedBox(height: 40),
                SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _saveTask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            isEditMode ? 'Update Task' : 'Save Task',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }
}
