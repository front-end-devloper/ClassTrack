import 'package:flutter/material.dart';

import '../../services/enrollment_service.dart';
import 'join_class_scanner_screen.dart';

class JoinClassScreen extends StatefulWidget {
  const JoinClassScreen({super.key});

  @override
  State<JoinClassScreen> createState() => _JoinClassScreenState();
}

class _JoinClassScreenState extends State<JoinClassScreen> {
  final codeController = TextEditingController();
  final service = EnrollmentService();

  bool loading = false;

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  Future<void> joinClass() async {
    if (codeController.text.trim().isEmpty) {
      return;
    }

    setState(() => loading = true);

    try {
      final message = await service.joinClass(codeController.text);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> _openScanner() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JoinClassScannerScreen(
          onCodeScanned: (code) {
            setState(() => codeController.text = code);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Join Class')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.group_add, size: 80, color: Colors.indigo),
            const SizedBox(height: 24),
            TextField(
              controller: codeController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Class Joining Code',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : joinClass,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text('Join Class'),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: loading ? null : _openScanner,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scan Class Join QR'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
