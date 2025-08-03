import 'package:health/health.dart';

/// Service for fetching health and fitness data from the underlying
/// platform.  This uses the [health] plugin to request permissions and
/// retrieve step count and heart rate samples from the last 24 hours.
class HealthService {
  final HealthFactory _health = HealthFactory(useHealthConnectIfAvailable: true);

  /// Requests permission and returns a map containing the total steps and
  /// average heart rate for the past 24 hours.
  ///
  /// If permissions are denied or no data is available, the returned map
  /// contains zeros.  Callers should handle lack of data gracefully.
  Future<Map<String, num>> fetchDailyHealthData() async {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final types = [HealthDataType.STEPS, HealthDataType.HEART_RATE];
    final permissions = [HealthDataAccess.READ, HealthDataAccess.READ];

    // Request the necessary permissions from the user.
    final bool granted = await _health.requestAuthorization(types, permissions: permissions);
    if (!granted) {
      return {'steps': 0, 'heartRate': 0};
    }

    // Fetch data for each type in the last 24 hours.
    final List<HealthDataPoint> data = await _health.getHealthDataFromTypes(
      yesterday,
      now,
      types,
    );

    // Aggregate the results.
    double steps = 0;
    double heartRateSum = 0;
    int heartRateCount = 0;
    for (final point in data) {
      switch (point.type) {
        case HealthDataType.STEPS:
          steps += (point.value as num).toDouble();
          break;
        case HealthDataType.HEART_RATE:
          heartRateSum += (point.value as num).toDouble();
          heartRateCount++;
          break;
        default:
          break;
      }
    }
    final heartRate = heartRateCount > 0 ? heartRateSum / heartRateCount : 0;
    return {'steps': steps, 'heartRate': heartRate};
  }
}