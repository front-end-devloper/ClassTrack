import 'package:classtrack/core/app_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppLogic', () {
    test('identifies identical coordinates as zero distance', () {
      expect(AppLogic.distanceInMeters(25, 55, 25, 55), closeTo(0, 0.001));
    });

    test('within radius accepts a point inside', () {
      expect(AppLogic.isWithinRadius(49.9, 50), isTrue);
    });

    test('within radius accepts the exact boundary', () {
      expect(AppLogic.isWithinRadius(50, 50), isTrue);
    });

    test('within radius rejects outside point', () {
      expect(AppLogic.isWithinRadius(50.1, 50), isFalse);
    });

    test('active session requires active status', () {
      final now = DateTime(2026, 1, 1, 12);
      expect(
        AppLogic.isSessionActive(
          status: 'closed',
          expiryTime: now.add(const Duration(minutes: 1)),
          now: now,
        ),
        isFalse,
      );
    });

    test('session expires at its expiry time', () {
      final expiry = DateTime(2026, 1, 1, 12);
      expect(AppLogic.isSessionExpired(expiry, expiry), isTrue);
    });

    test('one-record rule rejects a second submission', () {
      expect(AppLogic.canSubmitOnce(true), isFalse);
    });

    test('quiz score counts correct answers', () {
      final questions = [
        {'answer': 'A'},
        {'answer': 'B'},
        {'answer': 'C'},
        {'answer': 'D'},
        {'answer': 'E'},
      ];
      expect(
        AppLogic.calculateQuizScore({
          0: 'A',
          1: 'X',
          2: 'C',
          3: 'D',
          4: 'E',
        }, questions),
        4,
      );
    });

    test('quiz requires all five answers', () {
      expect(
        AppLogic.hasAnsweredAllQuestions({0: 'A', 1: 'B', 2: 'C', 3: 'D'}, 5),
        isFalse,
      );
      expect(
        AppLogic.hasAnsweredAllQuestions({
          0: 'A',
          1: 'B',
          2: 'C',
          3: 'D',
          4: 'E',
        }, 5),
        isTrue,
      );
    });
  });
}
