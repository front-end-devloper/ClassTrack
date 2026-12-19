import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/class_viewmodel.dart';

class CreateClassScreen extends StatefulWidget {
  const CreateClassScreen({super.key});

  @override
  State<CreateClassScreen> createState() => _CreateClassScreenState();
}

class _CreateClassScreenState extends State<CreateClassScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final semesterController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    semesterController.dispose();
    super.dispose();
  }

  Future<void> createClass() async {
    if (!_formKey.currentState!.validate()) return;

    final viewModel = context.read<ClassViewModel>();

    final success = await viewModel.createClass(
      name: nameController.text,
      semester: semesterController.text,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Class created successfully!')),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(viewModel.errorMessage ?? 'Failed to create class'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ClassViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Create Class')),

      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(Icons.school, size: 80, color: Colors.indigo),

            const SizedBox(height: 25),

            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Class Name',
                hintText: 'Mobile Programming II',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter class name';
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            TextFormField(
              controller: semesterController,
              decoration: const InputDecoration(
                labelText: 'Semester',
                hintText: 'Fall 2026',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter semester';
                }
                return null;
              },
            ),

            const SizedBox(height: 30),

            ElevatedButton.icon(
              onPressed: viewModel.isLoading ? null : createClass,
              icon: const Icon(Icons.add),
              label: viewModel.isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Create Class'),
            ),
          ],
        ),
      ),
    );
  }
}
