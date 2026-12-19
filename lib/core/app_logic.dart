import 'dart:math' as math;

class AppLogic {
  static double distanceInMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371000.0;
    final dLat = (lat2 - lat1) * math.pi / 180;
    final dLon = (lon2 - lon1) * math.pi / 180;
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1 * math.pi / 180) *
            math.cos(lat2 * math.pi / 180) *
            math.pow(math.sin(dLon / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt((1 - a).clamp(0.0, 1.0)));
    return earthRadius * c;
  }

  static bool isWithinRadius(
    double distanceMeters,
    double allowedRadiusMeters,
  ) => distanceMeters <= allowedRadiusMeters;

  static bool isSessionActive({
    required String status,
    required DateTime expiryTime,
    required DateTime now,
  }) => status == 'active' && now.isBefore(expiryTime);

  static bool isSessionExpired(DateTime expiryTime, DateTime now) {
    return !now.isBefore(expiryTime);
  }

  static bool canSubmitOnce(bool existingRecord) => !existingRecord;

  static int calculateQuizScore(
    Map<int, String> answers,
    List<Map<String, dynamic>> questions,
  ) {
    var score = 0;
    for (var i = 0; i < questions.length; i++) {
      if (answers[i] == questions[i]['answer']) score++;
    }
    return score;
  }

  static bool hasAnsweredAllQuestions(
    Map<int, String> answers,
    int questionCount,
  ) => answers.length == questionCount;
}
