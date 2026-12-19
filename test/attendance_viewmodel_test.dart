import 'package:classtrack/viewmodels/attendance_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAttendanceRepository implements AttendanceRepository {
  String result = 'Attendance accepted.';
  int calls = 0;

  @override
  Future<String> submitPunchIn({required String sessionId}) async {
    calls++;
    return result;
  }
}

void main() {
  test('AttendanceViewModel submits through fake repository', () async {
    final repo = FakeAttendanceRepository();
    final viewModel = AttendanceViewModel(repo);

    final message = await viewModel.punchIn('session-1');

    expect(repo.calls, 1);
    expect(message, 'Attendance accepted.');
    expect(viewModel.message, 'Attendance accepted.');
    expect(viewModel.isLoading, isFalse);
  });

  test('AttendanceViewModel reports rejected repository result', () async {
    final repo = FakeAttendanceRepository()
      ..result = 'Attendance rejected. You are outside the allowed radius.';
    final viewModel = AttendanceViewModel(repo);

    final message = await viewModel.punchIn('session-2');

    expect(message, contains('outside the allowed radius'));
  });
}
