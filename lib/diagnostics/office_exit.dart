import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

void main() => runApp(
  const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: OfficeExitDiagnostic(),
  ),
);

class OfficeExitDiagnostic extends StatefulWidget {
  const OfficeExitDiagnostic({super.key});

  @override
  State<OfficeExitDiagnostic> createState() => _OfficeExitDiagnosticState();
}

class _OfficeExitDiagnosticState extends State<OfficeExitDiagnostic> {
  static const _channel = MethodChannel('com.tys.hrms/office_exit');
  static const _id = 'hrms-office-diagnostic';
  static const _grace = Duration(minutes: 5);

  final _latitude = TextEditingController(text: '19.0667374');
  final _longitude = TextEditingController(text: '73.0082586');
  late final AppLifecycleListener _lifecycle;
  late final Timer _poll;

  bool _hasAccess = false;
  bool _armed = false;
  bool _busy = false;
  bool _reading = false;
  DateTime? _exit;
  DateTime? _entry;
  String? _error;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    _poll = Timer.periodic(const Duration(seconds: 2), (_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        unawaited(_refresh());
      }
    });
    unawaited(_refresh());
  }

  DateTime? _date(Object? value) => value is int && value > 0
      ? DateTime.fromMillisecondsSinceEpoch(value)
      : null;

  Future<void> _refresh() async {
    if (_busy || _reading) return;
    _reading = true;
    try {
      final access = await _channel.invokeMethod<bool>('hasAccess') ?? false;
      final trace = await _channel.invokeMapMethod<String, Object?>('trace', {
        'id': _id,
      });
      if (!mounted || _busy) return;
      setState(() {
        _hasAccess = access;
        _armed = trace != null;
        _exit = _date(trace?['exitAt']);
        _entry = _date(trace?['entryAt']);
      });
    } on PlatformException catch (error) {
      if (mounted)
        setState(() => _error = error.message ?? 'Could not read events.');
    } finally {
      _reading = false;
    }
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await operation();
    } on PlatformException catch (error) {
      if (mounted)
        setState(() => _error = error.message ?? 'The operation failed.');
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        await _refresh();
      }
    }
  }

  Future<void> _requestAccess() => _run(() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
    } else if (permission == LocationPermission.whileInUse) {
      await _channel.invokeMethod<void>('requestAccess');
    }
  });

  Future<void> _start() => _run(() async {
    final lat = double.tryParse(_latitude.text.trim());
    final lon = double.tryParse(_longitude.text.trim());
    if (lat == null ||
        lon == null ||
        !lat.isFinite ||
        !lon.isFinite ||
        lat.abs() > 90 ||
        lon.abs() > 180) {
      setState(() => _error = 'Enter valid office coordinates.');
      return;
    }
    await _channel.invokeMethod<void>('stop');
    final started = await _channel.invokeMethod<bool>('start', {
      'id': _id,
      'latitude': lat,
      'longitude': lon,
      'radius': 100.0,
      'expiresAt': DateTime.now()
          .add(const Duration(hours: 2))
          .millisecondsSinceEpoch,
    });
    if (started != true && mounted) {
      setState(
        () => _error = 'Could not start monitoring. Check location permissions and services.',
      );
    }
  });

  String get _result {
    if (!_hasAccess) return 'Background location is required.';
    if (!_armed) return 'Monitoring is off.';
    final exit = _exit;
    if (exit == null) return 'Monitoring is armed. Waiting for an exit.';
    final entry = _entry;
    if (entry != null && !entry.isBefore(exit)) {
      final seconds = entry.difference(exit).inSeconds;
      return seconds < _grace.inSeconds
          ? 'Returned after $seconds seconds. Grace period cancelled.'
          : 'Returned after $seconds seconds. Re-entry arrived after the grace period.';
    }
    if (DateTime.now().difference(exit) < _grace)
      return 'Exit recorded. Grace period is running.';
    return 'Exit recorded. Five minutes elapsed with no re-entry event.';
  }

  String _timestamp(DateTime? time) => time?.toIso8601String() ?? 'None';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Office Exit Diagnostic')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Local test only. Attendance and sign-in are disabled.'),
            const SizedBox(height: 12),
            const Text(
              'Start inside the office boundary. Once monitoring is armed, lock the phone, cross the 100 m boundary, and return. Unlock and reopen this app to review the timestamps.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _latitude,
              decoration: const InputDecoration(labelText: 'Office latitude'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
            ),
            TextField(
              controller: _longitude,
              decoration: const InputDecoration(labelText: 'Office longitude'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
            ),
            const SizedBox(height: 16),
            if (!_hasAccess)
              OutlinedButton(
                onPressed: _busy ? null : _requestAccess,
                child: const Text('Allow background location'),
              ),
            FilledButton(
              onPressed: _busy || !_hasAccess ? null : _start,
              child: const Text('Start new test'),
            ),
            OutlinedButton(
              onPressed: _busy || !_armed
                  ? null
                  : () => _run(() => _channel.invokeMethod<void>('stop')),
              child: const Text('Stop monitoring'),
            ),
            const SizedBox(height: 12),
            Text(_result, style: Theme.of(context).textTheme.titleMedium),
            Text('Last exit · ${_timestamp(_exit)}'),
            Text('Last re-entry · ${_timestamp(_entry)}'),
            if (_error case final message?) Text(message),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _poll.cancel();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }
}
