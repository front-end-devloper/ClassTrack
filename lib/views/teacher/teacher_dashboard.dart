import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/app_settings_menu.dart';
import '../../core/app_state_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/class_model.dart';
import '../../viewmodels/class_viewmodel.dart';
import 'attendance_results_screen.dart';
import 'create_class_screen.dart';
import 'start_session_screen.dart';

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.teacherDashboard),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: const [AppSettingsMenu()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.myClasses, // Localized class heading
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<List<ClassModel>>(
                stream: context.read<ClassViewModel>().teacherClasses,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return AppErrorState(
                      message: 'Could not load your classes.',
                    );
                  }

                  if (!snapshot.hasData) {
                    return const AppLoadingState(
                      message: 'Loading your classes...',
                    );
                  }

                  final classes = snapshot.data!;

                  if (classes.isEmpty) {
                    return const AppEmptyState(
                      message: 'No classes yet.\nCreate your first class!',
                      icon: Icons.school_outlined,
                    );
                  }

                  return ListView.builder(
                    itemCount: classes.length,
                    itemBuilder: (context, index) {
                      final classModel = classes[index];

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ListTile(
                                leading: const Icon(
                                  Icons.school,
                                  color: Colors.indigo,
                                ),
                                title: Text(classModel.name),
                                subtitle: Text(
                                  'Semester: ${classModel.semester}\n'
                                  'Join Code: ${classModel.joinCode}',
                                ),
                                isThreeLine: true,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => StartSessionScreen(
                                              classModel: classModel,
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Text('Start Session'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () {
                                        showDialog<void>(
                                          context: context,
                                          builder: (dialogContext) => AlertDialog(
                                            title: const Text('Class Join QR'),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                QrImageView(
                                                  data:
                                                      'CLASSTRACK:${classModel.joinCode}',
                                                  size: 220,
                                                  backgroundColor: Colors.white,
                                                ),
                                                const SizedBox(height: 12),
                                                Text(classModel.joinCode),
                                              ],
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(
                                                  dialogContext,
                                                ),
                                                child: const Text('Close'),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      child: const Text('Show QR'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AttendanceResultsScreen(
                                                  classModel: classModel,
                                                ),
                                          ),
                                        );
                                      },
                                      child: const Text('Results'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateClassScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Create Class'),
      ),
    );
  }
}
