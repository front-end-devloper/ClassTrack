import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/class_model.dart';

class ClassService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String generateJoinCode() {
    const characters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

    final random = Random.secure();

    return List.generate(
      10,
      (_) => characters[random.nextInt(characters.length)],
    ).join();
  }

  Future<void> createClass({
    required String name,
    required String semester,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('You must log in first.');
    }

    final document = _db.collection('classes').doc();

    final classModel = ClassModel(
      id: document.id,
      name: name.trim(),
      teacherID: user.uid,
      semester: semester.trim(),
      joinCode: generateJoinCode(),
    );

    await document.set(classModel.toMap());
  }

  Stream<List<ClassModel>> getTeacherClasses() {
    final user = _auth.currentUser;

    if (user == null) {
      return Stream.value([]);
    }

    return _db
        .collection('classes')
        .where('teacherID', isEqualTo: user.uid)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ClassModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }
}
