import 'package:flutter/material.dart';

import '../models/class_model.dart';
import '../services/class_service.dart';

class ClassViewModel extends ChangeNotifier {
  final ClassService _service = ClassService();

  bool isLoading = false;
  String? errorMessage;

  Stream<List<ClassModel>> get teacherClasses => _service.getTeacherClasses();

  Future<bool> createClass({
    required String name,
    required String semester,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _service.createClass(name: name, semester: semester);

      return true;
    } catch (e) {
      errorMessage = e.toString();
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
