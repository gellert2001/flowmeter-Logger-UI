// ignore: file_names

class SensorReading {
  final double value;
  final DateTime timestamp;
  SensorReading({
    required this.value,required this.timestamp
  });
  factory SensorReading.fromJson(Map<String, dynamic> json){
    return SensorReading(value: (json['value'] as num?)?.toDouble() ?? 0.0, timestamp: DateTime.now());
  }

}