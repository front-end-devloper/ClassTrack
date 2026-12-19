import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceSessionModel {
  final String id;
  final String classID;
  final String teacherID;
  final String mode;
  final double latitude;
  final double longitude;
  final double radius;
  final DateTime startTime;
  final DateTime expiryTime;
  final String status;
  final List<Map<String, dynamic>> quizQuestions;

  AttendanceSessionModel({
    required this.id,
    required this.classID,
    required this.teacherID,
    required this.mode,
    required this.latitude,
    required this.longitude,
    required this.radius,
    required this.startTime,
    required this.expiryTime,
    required this.status,
    List<Map<String, dynamic>>? quizQuestions,
  }) : quizQuestions = quizQuestions ?? const [];

  Map<String, dynamic> toMap() {
    return {
      'classID': classID,
      'teacherID': teacherID,
      'mode': mode,
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
      'startTime': Timestamp.fromDate(startTime),
      'expiryTime': Timestamp.fromDate(expiryTime),
      'status': status,
      'quizQuestions': quizQuestions,
    };
  }

  factory AttendanceSessionModel.fromMap(String id, Map<String, dynamic> data) {
    final start = data['startTime'] is Timestamp
        ? (data['startTime'] as Timestamp).toDate()
        : DateTime.now();
    final expiry = data['expiryTime'] is Timestamp
        ? (data['expiryTime'] as Timestamp).toDate()
        : start.add(const Duration(minutes: 2));

    return AttendanceSessionModel(
      id: id,
      classID: data['classID'] ?? '',
      teacherID: data['teacherID'] ?? '',
      mode: data['mode'] ?? 'punch_in',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
      radius: (data['radius'] as num?)?.toDouble() ?? 0.0,
      startTime: start,
      expiryTime: expiry,
      status: data['status'] ?? 'active',
      quizQuestions: List<Map<String, dynamic>>.from(
        data['quizQuestions'] ?? const [],
      ),
    );
  }

  AttendanceSessionModel copyWith({
    String? id,
    String? classID,
    String? teacherID,
    String? mode,
    double? latitude,
    double? longitude,
    double? radius,
    DateTime? startTime,
    DateTime? expiryTime,
    String? status,
    List<Map<String, dynamic>>? quizQuestions,
  }) {
    return AttendanceSessionModel(
      id: id ?? this.id,
      classID: classID ?? this.classID,
      teacherID: teacherID ?? this.teacherID,
      mode: mode ?? this.mode,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radius: radius ?? this.radius,
      startTime: startTime ?? this.startTime,
      expiryTime: expiryTime ?? this.expiryTime,
      status: status ?? this.status,
      quizQuestions: quizQuestions ?? this.quizQuestions,
    );
  }
}
