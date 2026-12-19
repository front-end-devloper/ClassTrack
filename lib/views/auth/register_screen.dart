import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/auth_viewmodel.dart';
import '../teacher/teacher_dashboard.dart';
import '../student/student_dashboard.dart';
import '../../core/app_settings_menu.dart';
import '../../l10n/app_localizations.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final studentIDController = TextEditingController();

  String role = 'student';

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    studentIDController.dispose();
    super.dispose();
  }

  Future<void> register() async {
    final auth = context.read<AuthViewModel>();

    final success = await auth.register(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text,
      role: role,
      studentID: role == 'student' ? studentIDController.text.trim() : null,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => role == 'teacher'
              ? const TeacherDashboard()
              : const StudentDashboard(),
        ),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Registration failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createAccount),
        actions: const [AppSettingsMenu()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: l10n.fullName),
            ),

            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: l10n.email),
            ),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: l10n.password),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: role,
              decoration: InputDecoration(labelText: l10n.accountType),
              items: [
                DropdownMenuItem(value: 'student', child: Text(l10n.student)),
                DropdownMenuItem(value: 'teacher', child: Text(l10n.teacher)),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => role = value);
                }
              },
            ),

            if (role == 'student')
              TextField(
                controller: studentIDController,
                decoration: InputDecoration(labelText: l10n.studentId),
              ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: auth.isLoading ? null : register,
                child: auth.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.register),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
