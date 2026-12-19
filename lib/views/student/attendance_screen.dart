import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/attendance_session_model.dart';
import '../../services/attendance_service.dart';
import 'quiz_screen.dart';

class AttendanceScreen extends StatefulWidget {
  final AttendanceSessionModel session;

  const AttendanceScreen({super.key, required this.session});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  late final AttendanceSessionModel session;
  late Duration remaining;
  Timer? countdownTimer;
  late final AnimationController _countdownController;
  late final Animation<double> _countdownTween;
  bool? _attemptAccepted;

  @override
  void initState() {
    super.initState();
    session = widget.session;
    final calculated = session.expiryTime.difference(DateTime.now());
    remaining = calculated.isNegative ? Duration.zero : calculated;

    _countdownController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 120),
    );
    _countdownTween = Tween<double>(begin: 120, end: 0).animate(
      CurvedAnimation(parent: _countdownController, curve: Curves.linear),
    );
    _countdownController.forward(
      from: 1 - remaining.inSeconds.clamp(0, 120) / 120,
    );
    startCountdown();
  }

  void startCountdown() {
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        final calculated = session.expiryTime.difference(DateTime.now());
        remaining = calculated.isNegative ? Duration.zero : calculated;

        if (remaining.inSeconds <= 0) {
          timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    _countdownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = remaining.inMinutes.remainder(60);
    final seconds = remaining.inSeconds.remainder(60);

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              session.mode == 'quiz'
                  ? 'Quiz Attendance'
                  : 'Punch-In Attendance',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AnimatedOpacity(
              opacity: remaining.inSeconds > 0 ? 1 : 0,
              duration: const Duration(milliseconds: 350),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: Card(
                  key: ValueKey(remaining.inSeconds > 0),
                  child: ListTile(
                    leading: SizedBox(
                      width: 44,
                      height: 44,
                      child: AnimatedBuilder(
                        animation: _countdownTween,
                        builder: (context, child) {
                          final secondsLeft = _countdownTween.value.clamp(
                            0,
                            120,
                          );
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: secondsLeft / 120,
                                strokeWidth: 5,
                                backgroundColor: Colors.indigo.shade100,
                              ),
                              Text(
                                secondsLeft.ceil().toString(),
                                style: const TextStyle(fontSize: 10),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    title: const Text('Session Active'),
                    subtitle: Text(
                      '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')} remaining',
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Teacher location: ${session.latitude.toStringAsFixed(4)}, ${session.longitude.toStringAsFixed(4)}',
            ),
            Text('Allowed radius: ${session.radius.toStringAsFixed(0)}m'),
            const SizedBox(height: 24),
            if (session.mode == 'quiz')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: remaining.inSeconds <= 0
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => QuizScreen(session: session),
                            ),
                          );
                        },
                  icon: const Icon(Icons.quiz),
                  label: const Text('Open Quiz'),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: _attemptAccepted == null
                        ? Colors.indigo
                        : (_attemptAccepted! ? Colors.green : Colors.red),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: remaining.inSeconds <= 0
                        ? null
                        : () async {
                            try {
                              final message = await AttendanceService()
                                  .submitPunchIn(sessionID: session.id);
                              if (!context.mounted) return;
                              setState(
                                () => _attemptAccepted = message.contains(
                                  'accepted',
                                ),
                              );
                              ScaffoldMessenger.of(
                                context,
                              ).showSnackBar(SnackBar(content: Text(message)));
                            } catch (e) {
                              if (!context.mounted) return;
                              setState(() => _attemptAccepted = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          },
                    icon: const Icon(Icons.location_on),
                    label: const Text('Punch In'),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const Text(
              'Only students within the allowed radius can be recorded as present.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            const Spacer(),
            Text(
              'Start: ${DateFormat('HH:mm:ss').format(session.startTime)}',
              style: const TextStyle(color: Colors.grey),
            ),
            Text(
              'Expiry: ${DateFormat('HH:mm:ss').format(session.expiryTime)}',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
