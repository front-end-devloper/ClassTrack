import 'package:flutter/foundation.dart';

abstract class AttendanceRepository {
  Future<String> submitPunchIn({required String sessionId});
}

class AttendanceViewModel extends ChangeNotifier {
  AttendanceViewModel(this._repository);

  final AttendanceRepository _repository;
  bool isLoading = false;
  String? message;

  Future<String> punchIn(String sessionId) async {
    isLoading = true;
    message = null;
    notifyListeners();
    try {
      message = await _repository.submitPunchIn(sessionId: sessionId);
      return message!;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
