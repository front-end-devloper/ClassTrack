import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceRecordModel {
  final String sessionID;
  final String studentID;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final double distance;
  final String status;
  final int? quizScore;
  final bool submitted;
  final bool locationVerified;
  final String? studentName;

  AttendanceRecordModel({
    required this.sessionID,
    required this.studentID,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.distance,
    required this.status,
    required this.submitted,
    required this.locationVerified,
    this.quizScore,
    this.studentName,
  });

  Map<String, dynamic> toMap() {
    return {
      'sessionID': sessionID,
      'studentID': studentID,
      'timestamp': Timestamp.fromDate(timestamp),
      'latitude': latitude,
      'longitude': longitude,
      'distance': distance,
      'status': status,
      'quizScore': quizScore,
      'submitted': submitted,
      'locationVerified': locationVerified,
    };
  }

  factory AttendanceRecordModel.fromMap(
    Map<String, dynamic> data,
    String studentName,
  ) {
    final timestamp = data['timestamp'] is Timestamp
        ? (data['timestamp'] as Timestamp).toDate()
        : DateTime.now();

    return AttendanceRecordModel(
      sessionID: data['sessionID'] ?? '',
      studentID: data['studentID'] ?? '',
      timestamp: timestamp,
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
      distance: (data['distance'] as num?)?.toDouble() ?? 0.0,
      status: data['status'] ?? 'rejected',
      quizScore: data['quizScore'] as int?,
      submitted: data['submitted'] ?? false,
      locationVerified: data['locationVerified'] ?? false,
      studentName: studentName,
    );
  }
}
