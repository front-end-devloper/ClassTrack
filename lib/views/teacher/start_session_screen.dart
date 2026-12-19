import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../models/class_model.dart';
import '../../services/attendance_service.dart';

class StartSessionScreen extends StatefulWidget {
  final ClassModel classModel;

  const StartSessionScreen({super.key, required this.classModel});

  @override
  State<StartSessionScreen> createState() => _StartSessionScreenState();
}

class _StartSessionScreenState extends State<StartSessionScreen> {
  final AttendanceService _service = AttendanceService();
  final radiusController = TextEditingController(text: '50');
  final _formKey = GlobalKey<FormState>();

  String _mode = 'punch_in';
  Position? _currentPosition;
  bool _isLoadingLocation = true;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    try {
      setState(() => _isLoadingLocation = true);
      final position = await _service.getCurrentLocation();
      if (!mounted) return;
      setState(() {
        _currentPosition = position;
        _isLoadingLocation = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _currentPosition = null;
        _isLoadingLocation = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Location error: $e')));
    }
  }

  Future<void> _startSession() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final radius = double.tryParse(radiusController.text.trim());
    if (radius == null || radius <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Radius must be greater than 0.')),
      );
      return;
    }

    if (_currentPosition == null) {
      try {
        setState(() => _isLoadingLocation = true);
        final position = await _service.getCurrentLocation();
        if (!mounted) return;
        setState(() {
          _currentPosition = position;
          _isLoadingLocation = false;
        });
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoadingLocation = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Location error: $e')));
        return;
      }
    }

    try {
      await _service.createSession(
        classID: widget.classModel.id,
        mode: _mode,
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        radius: radius,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Attendance session started successfully.'),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Start Attendance Session')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Icon(Icons.location_on, size: 70, color: Colors.indigo),
            const SizedBox(height: 16),
            Text(
              widget.classModel.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              initialValue: _mode,
              decoration: const InputDecoration(labelText: 'Session Mode'),
              items: const [
                DropdownMenuItem(value: 'punch_in', child: Text('Punch-In')),
                DropdownMenuItem(value: 'quiz', child: Text('Quiz')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _mode = value);
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: radiusController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Allowed Radius (meters)',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a valid radius';
                }
                final radius = double.tryParse(value);
                if (radius == null || radius <= 0) {
                  return 'Radius must be greater than 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            if (_isLoadingLocation)
              const Center(child: CircularProgressIndicator())
            else if (_currentPosition != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.my_location),
                  title: const Text('Classroom Location'),
                  subtitle: Text(
                    'Lat: ${_currentPosition!.latitude.toStringAsFixed(5)}\n'
                    'Lng: ${_currentPosition!.longitude.toStringAsFixed(5)}',
                  ),
                ),
              )
            else
              const Text(
                'Unable to load your location. Enable GPS and try again.',
              ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _isLoadingLocation ? null : _startSession,
              icon: const Icon(Icons.play_arrow),
              label: Text(
                _isLoadingLocation ? 'Getting Location...' : 'Start Session',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
