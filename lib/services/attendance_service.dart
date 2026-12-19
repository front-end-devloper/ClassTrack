import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';

import '../models/attendance_record_model.dart';
import '../models/attendance_session_model.dart';

class AttendanceService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;

  static const int sessionDurationMinutes = 2;

  static const List<Map<String, dynamic>> defaultQuizQuestions = [
    {
      'question': 'What protocol is used by HTTP?',
      'options': ['TCP', 'UDP', 'ICMP', 'ARP'],
      'answer': 'TCP',
    },
    {
      'question': 'Which of these is a Firebase product?',
      'options': ['Firestore', 'MySQL', 'Redis', 'MongoDB'],
      'answer': 'Firestore',
    },
    {
      'question':
          'Which widget is used to display a scrollable list in Flutter?',
      'options': ['ListView', 'Container', 'Row', 'TextField'],
      'answer': 'ListView',
    },
    {
      'question': 'Which mobile platform does Flutter primarily target?',
      'options': ['Android and iOS', 'Windows only', 'Linux only', 'Mac only'],
      'answer': 'Android and iOS',
    },
    {
      'question': 'What does GPS stand for?',
      'options': [
        'General Positioning System',
        'Global Positioning System',
        'Global Positioning Satellite',
        'General Packet Service',
      ],
      'answer': 'Global Positioning System',
    },
  ];

  static const List<Map<String, dynamic>> quizQuestions = defaultQuizQuestions;

  Future<Position> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception(
        'Location services are disabled. Turn on GPS and try again.',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('Location permission is required for attendance.');
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
    );
  }

  Future<AttendanceSessionModel> createSession({
    required String classID,
    required String mode,
    required double latitude,
    required double longitude,
    required double radius,
    List<Map<String, dynamic>> quizQuestions = const [],
  }) async {
    final initialQuizQuestions = mode == 'quiz' && quizQuestions.isEmpty
        ? defaultQuizQuestions
        : quizQuestions;
    final callable = FirebaseFunctions.instance.httpsCallable(
      'createAttendanceSession',
    );
    final result = await callable.call({
      'classID': classID,
      'mode': mode,
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
      'quizQuestions': initialQuizQuestions,
    });
    final data = Map<String, dynamic>.from(result.data as Map);
    final uid = _auth.currentUser?.uid ?? '';
    final publicQuestions = initialQuizQuestions
        .map(
          (question) => {
            'question': question['question'],
            'options': question['options'],
          },
        )
        .toList();
    final startTime = DateTime.fromMillisecondsSinceEpoch(
      data['startTimeMs'] as int,
    );
    final expiryTime = DateTime.fromMillisecondsSinceEpoch(
      data['expiryTimeMs'] as int,
    );
    final session = AttendanceSessionModel(
      id: data['sessionID'] as String,
      classID: classID,
      teacherID: uid,
      mode: mode,
      latitude: latitude,
      longitude: longitude,
      radius: radius,
      startTime: startTime,
      expiryTime: expiryTime,
      status: 'active',
      quizQuestions: mode == 'quiz' ? publicQuestions : const [],
    );
    return session;
  }

  Stream<List<AttendanceSessionModel>> getActiveSessionsForStudent() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return Stream<List<AttendanceSessionModel>>.value([]);
    }

    late StreamController<List<AttendanceSessionModel>> controller;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
    enrollmentSubscription;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
    sessionSubscription;
    Timer? expiryTimer;
    Set<String> classIDs = <String>{};
    List<AttendanceSessionModel> activeSessions = <AttendanceSessionModel>[];

    void emitActiveSessions() {
      if (controller.isClosed) return;

      final now = DateTime.now();
      final sessions =
          activeSessions
              .where(
                (session) =>
                    classIDs.contains(session.classID) &&
                    session.status == 'active' &&
                    session.expiryTime.isAfter(now),
              )
              .toList()
            ..sort((a, b) => b.startTime.compareTo(a.startTime));

      controller.add(sessions);
    }

    controller = StreamController<List<AttendanceSessionModel>>(
      onListen: () {
        enrollmentSubscription = _db
            .collection('enrollments')
            .where('studentID', isEqualTo: uid)
            .snapshots()
            .listen((snapshot) {
              classIDs = snapshot.docs
                  .map((doc) => doc.data()['classID'] as String?)
                  .whereType<String>()
                  .toSet();
              emitActiveSessions();
            }, onError: controller.addError);

        sessionSubscription = _db
            .collection('attendance_sessions')
            .where('status', isEqualTo: 'active')
            .snapshots()
            .listen((snapshot) {
              activeSessions = snapshot.docs
                  .map(
                    (doc) => AttendanceSessionModel.fromMap(doc.id, doc.data()),
                  )
                  .toList();
              emitActiveSessions();
            }, onError: controller.addError);

        expiryTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          emitActiveSessions();
        });
      },
      onCancel: () async {
        expiryTimer?.cancel();
        await enrollmentSubscription?.cancel();
        await sessionSubscription?.cancel();
      },
    );

    return controller.stream;
  }

  Stream<List<AttendanceSessionModel>> getSessionsForClassStream(
    String classID,
  ) {
    return _db
        .collection('attendance_sessions')
        .where('classID', isEqualTo: classID)
        .snapshots()
        .map((snapshot) {
          final sessions =
              snapshot.docs
                  .map(
                    (doc) => AttendanceSessionModel.fromMap(doc.id, doc.data()),
                  )
                  .toList()
                ..sort((a, b) => b.startTime.compareTo(a.startTime));
          return sessions;
        });
  }

  Stream<List<AttendanceRecordModel>> getSessionResultsStream(
    String sessionID,
  ) {
    return _db
        .collection('attendance_records')
        .where('sessionID', isEqualTo: sessionID)
        .snapshots()
        .asyncMap((snapshot) async {
          final records = await Future.wait(
            snapshot.docs.map((doc) async {
              final data = doc.data();
              final studentID = data['studentID'] as String? ?? '';
              final userDoc = await _db
                  .collection('users')
                  .doc(studentID)
                  .get();
              final studentName = userDoc.data()?['name'] ?? studentID;
              return AttendanceRecordModel.fromMap(
                data,
                studentName.toString(),
              );
            }),
          );

          records.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          return records;
        });
  }

  Future<List<AttendanceSessionModel>> getSessionsForClass(
    String classID,
  ) async {
    final snapshot = await _db
        .collection('attendance_sessions')
        .where('classID', isEqualTo: classID)
        .orderBy('startTime', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => AttendanceSessionModel.fromMap(doc.id, doc.data()))
        .toList();
  }

  Stream<List<AttendanceRecordModel>> getSessionResults(String sessionID) {
    return _db
        .collection('attendance_records')
        .where('sessionID', isEqualTo: sessionID)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .asyncMap((recordsSnapshot) async {
          final records = <AttendanceRecordModel>[];

          for (final doc in recordsSnapshot.docs) {
            final studentID = doc.data()['studentID'] as String? ?? '';
            final userDoc = await _db.collection('users').doc(studentID).get();
            final studentName = userDoc.data()?['name'] ?? studentID;
            records.add(AttendanceRecordModel.fromMap(doc.data(), studentName));
          }

          return records;
        });
  }

  Future<String> _submitAttendance({
    required String sessionID,
    required Map<int, String>? answers,
  }) async {
    final position = await getCurrentLocation();
    final normalizedAnswers = answers?.map(
      (key, value) => MapEntry(key.toString(), value),
    );
    final callable = FirebaseFunctions.instance.httpsCallable(
      'submitAttendance',
    );
    final result = await callable.call({
      'sessionID': sessionID,
      'latitude': position.latitude,
      'longitude': position.longitude,
      'answers': normalizedAnswers,
    });
    final data = Map<String, dynamic>.from(result.data as Map);
    return data['message'] as String? ?? 'Attendance submitted.';
  }

  Future<String> submitPunchIn({required String sessionID}) async {
    return _submitAttendance(sessionID: sessionID, answers: null);
  }

  Future<String> submitQuiz({
    required String sessionID,
    required Map<int, String> answers,
  }) async {
    return _submitAttendance(sessionID: sessionID, answers: answers);
  }
}
