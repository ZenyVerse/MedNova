import 'package:flutter/material.dart';
import '../services/health_service.dart';

/// A page that displays basic health metrics fetched from the device.
///
/// The page requests health permissions on load and then shows the total
/// steps and average heart rate from the last 24 hours.  If no data is
/// available or permissions are denied, the values remain zero.
class HealthPage extends StatefulWidget {
  const HealthPage({super.key});

  @override
  State<HealthPage> createState() => _HealthPageState();
}

class _HealthPageState extends State<HealthPage> {
  num _steps = 0;
  num _heartRate = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final service = HealthService();
    final data = await service.fetchDailyHealthData();
    setState(() {
      _steps = data['steps'] ?? 0;
      _heartRate = data['heartRate'] ?? 0;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Health Metrics')),
      body: Center(
        child: _loading
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Steps (last 24h): ${_steps.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.headline6,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Average Heart Rate: ${_heartRate.toStringAsFixed(1)} bpm',
                    style: Theme.of(context).textTheme.headline6,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _loadData,
                    child: const Text('Refresh'),
                  ),
                ],
              ),
      ),
    );
  }
}