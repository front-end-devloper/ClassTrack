import 'package:flutter/material.dart';

import '../../core/app_settings_menu.dart';
import '../../core/app_state_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../models/attendance_session_model.dart';
import '../../models/class_model.dart';
import '../../services/attendance_service.dart';
import '../../services/enrollment_service.dart';
import 'attendance_screen.dart';
import 'join_class_screen.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final EnrollmentService service = EnrollmentService();
  final AttendanceService attendanceService = AttendanceService();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.studentDashboard),
        actions: const [AppSettingsMenu()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.myClasses,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<List<ClassModel>>(
                stream: service.getStudentClasses(),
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
                      message: 'You have not joined any classes yet.',
                      icon: Icons.school_outlined,
                    );
                  }

                  return ListView.builder(
                    itemCount: classes.length,
                    itemBuilder: (context, index) {
                      final item = classes[index];

                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.school),
                          title: Text(item.name),
                          subtitle: Text(item.semester),
                          onTap: () async {
                            final activeSessions = await attendanceService
                                .getActiveSessionsForStudent()
                                .first;
                            final matchingSessions = activeSessions
                                .where((session) => session.classID == item.id)
                                .toList();

                            if (matchingSessions.isNotEmpty) {
                              if (!context.mounted) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AttendanceScreen(
                                    session: matchingSessions.first,
                                  ),
                                ),
                              );
                              return;
                            }

                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'No active attendance session currently available.',
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            StreamBuilder<List<AttendanceSessionModel>>(
              stream: attendanceService.getActiveSessionsForStudent(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const AppErrorState(
                    message: 'Could not load active attendance sessions.',
                  );
                }

                if (!snapshot.hasData) {
                  return const AppLoadingState(
                    message: 'Checking active sessions...',
                  );
                }

                if (snapshot.data!.isEmpty) {
                  return const Text('No active attendance sessions.');
                }

                final sessions = snapshot.data!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Active Sessions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ...sessions.map(
                      (session) => Card(
                        child: ListTile(
                          title: Text(
                            session.mode == 'quiz'
                                ? 'Quiz Session'
                                : 'Punch-in Session',
                          ),
                          subtitle: Text('${session.radius}m radius'),
                          trailing: const Icon(Icons.arrow_forward_ios),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AttendanceScreen(session: session),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const JoinClassScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Join Class'),
      ),
    );
  }
}
