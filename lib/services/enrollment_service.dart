import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/class_model.dart';

class EnrollmentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<String> joinClass(String code) async {
    final uid = _auth.currentUser?.uid;

    if (uid == null) {
      throw Exception('Please log in first.');
    }

    final joinCode = code.trim().toUpperCase();

    if (!RegExp(r'^[A-Z2-9]{10}$').hasMatch(joinCode)) {
      throw Exception('Invalid joining code.');
    }

    final userDoc = await _db.collection('users').doc(uid).get();

    if (!userDoc.exists || userDoc.data()?['role'] != 'student') {
      throw Exception('Only students can join classes.');
    }

    final classSnapshot = await _db
        .collection('classes')
        .where('joinCode', isEqualTo: joinCode)
        .limit(2)
        .get();

    if (classSnapshot.docs.isEmpty) {
      throw Exception('Class not found. Check your joining code.');
    }

    if (classSnapshot.docs.length != 1) {
      throw Exception('Multiple classes use this joining code.');
    }

    final classDoc = classSnapshot.docs.first;
    final enrollmentRef = _db
        .collection('enrollments')
        .doc('${classDoc.id}_$uid');

    final alreadyJoined = await _db.runTransaction<bool>((transaction) async {
      final existingEnrollment = await transaction.get(enrollmentRef);

      if (existingEnrollment.exists) {
        return true;
      }

      transaction.set(enrollmentRef, {
        'classID': classDoc.id,
        'studentID': uid,
        'joinedAt': FieldValue.serverTimestamp(),
      });

      return false;
    });

    final className = classDoc.data()['name'] as String? ?? 'class';

    return alreadyJoined
        ? 'You already joined $className'
        : 'Successfully joined $className';
  }

  Stream<List<ClassModel>> getStudentClasses() {
    final uid = _auth.currentUser?.uid;

    if (uid == null) {
      return Stream.value([]);
    }

    return _db
        .collection('enrollments')
        .where('studentID', isEqualTo: uid)
        .snapshots()
        .asyncMap((snapshot) async {
          final classes = await Future.wait(
            snapshot.docs.map((enrollment) async {
              final classID = enrollment.data()['classID'] as String;

              final classDoc = await _db
                  .collection('classes')
                  .doc(classID)
                  .get();

              if (!classDoc.exists || classDoc.data() == null) {
                return null;
              }

              return ClassModel.fromMap(classDoc.id, classDoc.data()!);
            }),
          );

          return classes.whereType<ClassModel>().toList();
        });
  }
}
