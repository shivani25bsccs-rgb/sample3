import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/visit_store.dart';
import 'visit_photo_screen.dart';

class VisitCheckInScreen extends StatefulWidget {
  const VisitCheckInScreen({
    super.key,
    required this.visit,
  });

  final Visit visit;

  @override
  State<VisitCheckInScreen> createState() => _VisitCheckInScreenState();
}

class _VisitCheckInScreenState extends State<VisitCheckInScreen> {
  final _store = VisitStore();
  final _noteController = TextEditingController();
  Position? _position;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<Position?> _getPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw const LocationUnavailable('Location services are turned off.');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationUnavailable(
        'Location permission is required for check-in and check-out.',
      );
    }
    return Geolocator.getCurrentPosition();
  }

  Future<void> _checkIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final position = await _getPosition();
      final visits = await _store.load();
      final visit = Visit(
        id: widget.visit.id,
        beatId: widget.visit.beatId,
        customerId: widget.visit.customerId,
        status: VisitStatus.inProgress,
        plannedAt: widget.visit.plannedAt,
        startedAt: DateTime.now(),
        note: widget.visit.note,
        checkInLatitude: position.latitude,
        checkInLongitude: position.longitude,
      );
      await _store.save([
        visit,
        ...visits.where((item) => item.id != visit.id),
      ]);
      if (!mounted) {
        return;
      }
      setState(() => _position = position);
      Navigator.pop(context, visit);
    } on LocationUnavailable catch (error) {
      setState(() => _error = error.message);
    } catch (_) {
      setState(() => _error = 'Unable to check in. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _checkOut() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final position = await _getPosition();
      final visits = await _store.load();
      final visit = Visit(
        id: widget.visit.id,
        beatId: widget.visit.beatId,
        customerId: widget.visit.customerId,
        status: VisitStatus.completed,
        plannedAt: widget.visit.plannedAt,
        startedAt: widget.visit.startedAt,
        completedAt: DateTime.now(),
        note: _noteController.text.trim(),
        checkInLatitude: widget.visit.checkInLatitude,
        checkInLongitude: widget.visit.checkInLongitude,
        checkOutLatitude: position.latitude,
        checkOutLongitude: position.longitude,
      );
      await _store.save([
        visit,
        ...visits.where((item) => item.id != visit.id),
      ]);
      if (mounted) {
        Navigator.pop(context, visit);
      }
    } on LocationUnavailable catch (error) {
      setState(() => _error = error.message);
    } catch (_) {
      setState(() => _error = 'Unable to check out. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final inProgress = widget.visit.status == VisitStatus.inProgress;

    return Scaffold(
      appBar: AppBar(
        title: Text(inProgress ? 'Visit check-out' : 'Visit check-in'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF146EF5), Color(0xFF084CB4)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  inProgress ? 'Currently visiting' : 'Ready to visit',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  inProgress
                      ? 'Record your completion and visit notes.'
                      : 'Capture your GPS location when you arrive.',
                  style: const TextStyle(color: Color(0xFFDCEAFF)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (inProgress) ...[
            TextField(
              controller: _noteController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Visit notes',
                hintText: 'Products discussed, orders, issues...',
                alignLabelWithHint: true,
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            if (widget.visit.startedAt != null)
              Text(
                'Started ${_formatDateTime(widget.visit.startedAt!)}',
                style: const TextStyle(color: Color(0xFF64748B)),
              ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: _busy
                ? null
                : inProgress
                    ? _checkOut
                    : _checkIn,
            icon: Icon(
              inProgress
                  ? Icons.logout_rounded
                  : Icons.location_on_rounded,
            ),
            label: Text(
              _busy
                  ? 'Recording...'
                  : inProgress
                      ? 'Check out'
                      : 'Check in',
            ),
          ),
          if (inProgress) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => VisitPhotoScreen(visit: widget.visit),
                ),
              ),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Attach visit photos'),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDateTime(DateTime date) =>
      '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
}

class LocationUnavailable implements Exception {
  const LocationUnavailable(this.message);

  final String message;
}
