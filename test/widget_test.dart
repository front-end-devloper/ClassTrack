import 'package:classtrack/models/attendance_session_model.dart';
import 'package:classtrack/views/student/attendance_screen.dart';
import 'package:classtrack/views/student/quiz_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AttendanceSessionModel session({String mode = 'punch_in', DateTime? expiry}) {
  final now = DateTime.now();
  return AttendanceSessionModel(
    id: 'session-1',
    classID: 'class-1',
    teacherID: 'teacher-1',
    mode: mode,
    latitude: 25.0,
    longitude: 55.0,
    radius: 50,
    startTime: now,
    expiryTime: expiry ?? now.add(const Duration(minutes: 2)),
    status: 'active',
  );
}

void main() {
  testWidgets('Punch-in screen shows Session Active banner', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: AttendanceScreen(session: session())),
    );
    expect(find.text('Session Active'), findsOneWidget);
    expect(find.text('Punch In'), findsOneWidget);
  });

  testWidgets('Punch-in screen explains outside allowed area', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: AttendanceScreen(session: session())),
    );
    expect(
      find.text(
        'Only students within the allowed radius can be recorded as present.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Quiz submit is disabled until all 5 questions are answered', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: QuizScreen(session: session(mode: 'quiz')),
      ),
    );
    await tester.scrollUntilVisible(find.byKey(const Key('submit-quiz')), 500);
    final submit = tester.widget<ElevatedButton>(
      find.byKey(const Key('submit-quiz')),
    );
    expect(submit.onPressed, isNull);
  });

  testWidgets('Quiz submit becomes enabled after 5 selections', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: QuizScreen(session: session(mode: 'quiz')),
      ),
    );
    for (final label in [
      'TCP',
      'Firestore',
      'ListView',
      'Android and iOS',
      'Global Positioning System',
    ]) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pump();
    }
    await tester.scrollUntilVisible(find.byKey(const Key('submit-quiz')), 500);
    final submit = tester.widget<ElevatedButton>(
      find.byKey(const Key('submit-quiz')),
    );
    expect(submit.onPressed, isNotNull);
  });
}
