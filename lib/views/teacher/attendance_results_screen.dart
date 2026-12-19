import 'package:flutter/material.dart';

import '../../core/app_state_widgets.dart';
import '../../models/attendance_record_model.dart';
import '../../models/attendance_session_model.dart';
import '../../models/class_model.dart';
import '../../services/attendance_service.dart';

class AttendanceResultsScreen extends StatefulWidget {
  final ClassModel classModel;

  const AttendanceResultsScreen({super.key, required this.classModel});

  @override
  State<AttendanceResultsScreen> createState() =>
      _AttendanceResultsScreenState();
}

class _AttendanceResultsScreenState extends State<AttendanceResultsScreen> {
  final AttendanceService _service = AttendanceService();
  int _streamRevision = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Results')),
      body: StreamBuilder<List<AttendanceSessionModel>>(
        key: ValueKey('sessions-$_streamRevision'),
        stream: _service.getSessionsForClassStream(widget.classModel.id),
        builder: (context, sessionSnapshot) {
          if (sessionSnapshot.hasError) {
            return AppErrorState(
              message: 'Could not load attendance sessions.',
              onRetry: () => setState(() => _streamRevision++),
            );
          }
          if (!sessionSnapshot.hasData) {
            return const AppLoadingState(
              message: 'Loading attendance sessions...',
            );
          }

          final sessions = sessionSnapshot.data!;
          if (sessions.isEmpty) {
            return const AppEmptyState(
              message: 'No attendance sessions recorded yet.',
              icon: Icons.event_busy_outlined,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final session = sessions[index];
              return StreamBuilder<List<AttendanceRecordModel>>(
                key: ValueKey('records-${session.id}-$_streamRevision'),
                stream: _service.getSessionResultsStream(session.id),
                builder: (context, recordSnapshot) {
                  if (recordSnapshot.hasError) {
                    return AppErrorState(
                      message: 'Could not load attendance records.',
                      onRetry: () => setState(() => _streamRevision++),
                    );
                  }

                  final records =
                      recordSnapshot.data ?? const <AttendanceRecordModel>[];

                  return Card(
                    child: ExpansionTile(
                      title: Text(
                        '${session.mode == 'quiz' ? 'Quiz' : 'Punch-In'} • ${session.startTime.toLocal().toString().substring(0, 16)}',
                      ),
                      subtitle: Text(
                        'Radius: ${session.radius.toStringAsFixed(0)}m • ${records.length} record(s)',
                      ),
                      children: [
                        if (!recordSnapshot.hasData)
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: AppLoadingState(
                              message: 'Loading records...',
                            ),
                          )
                        else if (records.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: AppEmptyState(
                              message: 'No attendance attempts yet.',
                              icon: Icons.person_off_outlined,
                            ),
                          )
                        else
                          ...records.map(
                            (record) => ListTile(
                              leading: Icon(
                                record.status == 'present'
                                    ? Icons.check_circle
                                    : Icons.cancel,
                                color: record.status == 'present'
                                    ? Colors.green
                                    : Colors.red,
                              ),
                              title: Text(
                                record.studentName ?? record.studentID,
                              ),
                              subtitle: Text(
                                'Distance: ${record.distance.toStringAsFixed(0)}m • '
                                'Score: ${record.quizScore ?? '—'}',
                              ),
                              trailing: Text(record.status.toUpperCase()),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
