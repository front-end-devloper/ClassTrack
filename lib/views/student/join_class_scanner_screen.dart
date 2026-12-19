import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class JoinClassScannerScreen extends StatefulWidget {
  const JoinClassScannerScreen({super.key, required this.onCodeScanned});

  final ValueChanged<String> onCodeScanned;

  @override
  State<JoinClassScannerScreen> createState() => _JoinClassScannerScreenState();
}

class _JoinClassScannerScreenState extends State<JoinClassScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleBarcode(BarcodeCapture capture) {
    if (_handled || capture.barcodes.isEmpty) return;

    final rawValue = capture.barcodes.first.rawValue?.trim();
    if (rawValue == null) return;

    final code = rawValue.startsWith('CLASSTRACK:')
        ? rawValue.substring('CLASSTRACK:'.length)
        : rawValue;

    if (RegExp(r'^[A-Z2-9]{10}$').hasMatch(code)) {
      _handled = true;
      widget.onCodeScanned(code);
      Navigator.of(context).pop(); // Return from the scanner screen
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Class Join QR')),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(controller: _controller, onDetect: _handleBarcode),
          IgnorePointer(
            child: Center(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 3),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 24,
            right: 24,
            bottom: 32,
            child: Text(
              'Point the camera at the teacher\'s ClassTrack QR code',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
