class PatientData {
  final DateTime createdAt;
  final double? systolic;   // ← nullable
  final double? diastolic;  // ← nullable
  final double? temperature;// ← nullable
  final double? weight;     // ← nullable
  final double? heartRate;  // ← nullable

  PatientData({
    required this.createdAt,
    this.systolic,
    this.diastolic,
    this.temperature,
    this.weight,
    this.heartRate,
  });

  factory PatientData.fromJson(Map<String, dynamic> json) => PatientData(
    createdAt: DateTime.parse(json['created_at']),
    systolic:  json['systolic']?.toDouble(),
    diastolic: json['tension']?.toDouble(),
    temperature: json['temperature']?.toDouble(),
    weight:    json['poids']?.toDouble(),
    heartRate: json['frequence_cardiaque']?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'created_at': createdAt.toIso8601String(),
    'systolic': systolic,
    'diastolic': diastolic,
    'temperature': temperature,
    'weight': weight,
    'heart_rate': heartRate,
  };
}