class TemperaturePoint {
  final DateTime timestamp;
  final double temperatureC;
  final String? sensor;

  const TemperaturePoint({
    required this.timestamp,
    required this.temperatureC,
    this.sensor,
  });

  factory TemperaturePoint.fromJson(Map<String, dynamic> json) {
    return TemperaturePoint(
      timestamp: DateTime.parse(json['timestamp'] as String).toLocal(),
      temperatureC: (json['temperature_c'] as num).toDouble(),
      sensor: json['sensor'] as String?,
    );
  }
}
