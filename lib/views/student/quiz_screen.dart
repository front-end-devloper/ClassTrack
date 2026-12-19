import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/attendance_session_model.dart';
import '../../services/attendance_service.dart';

class QuizScreen extends StatefulWidget {
  final AttendanceSessionModel session;

  const QuizScreen({super.key, required this.session});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final AttendanceService _service = AttendanceService();
  final Map<int, String> _selectedAnswers = {};
  Timer? _timer;
  late Duration _remaining;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _remaining = widget.session.expiryTime.difference(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      final updated = widget.session.expiryTime.difference(DateTime.now());
      if (updated.isNegative) {
        timer.cancel();
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('The quiz session has expired.')),
          );
        }
        return;
      }

      setState(() => _remaining = updated);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _submitQuiz() async {
    setState(() {
      _isSubmitting = true;
    });
    final message = await _service.submitQuiz(
      sessionID: widget.session.id,
      answers: _selectedAnswers,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));

    Navigator.pop(context);
  }

  List<Map<String, dynamic>> get _questions {
    if (widget.session.quizQuestions.isNotEmpty) {
      return widget.session.quizQuestions;
    }
    return List.generate(
      5,
      (index) => {
        'question': 'Default question ${index + 1}?',
        'options': ['Option A', 'Option B', 'Option C', 'Option D'],
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _remaining.inMinutes.remainder(60);
    final seconds = _remaining.inSeconds.remainder(60);

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Quiz')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Time Remaining',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ..._questions.asMap().entries.map((entry) {
              final index = entry.key;
              final question = entry.value;
              final options = List<String>.from(question['options']);

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${index + 1}. ${question['question']}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: options.map((option) {
                          final selected = _selectedAnswers[index] == option;
                          return ChoiceChip(
                            label: Text(option),
                            selected: selected,
                            onSelected: (_) {
                              setState(() => _selectedAnswers[index] = option);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
            ElevatedButton(
              key: const Key('submit-quiz'),
              onPressed: _selectedAnswers.length == _questions.length
                  ? _submitQuiz
                  : null,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Text('Submit Quiz'),
            ),
          ],
        ),
      ),
    );
  }
}
