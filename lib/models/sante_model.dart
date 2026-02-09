class SanteModel {
  final int id;
  final int userId;
  final double? tension;
  final double? poids;
  final double? temperature;
  final double? frequenceCardiaque;
  final String? symptome;
  final DateTime createdAt;

  SanteModel({
    required this.id,
    required this.userId,
    this.tension,
    this.poids,
    this.temperature,
    this.frequenceCardiaque,
    this.symptome,
    required this.createdAt,
  });

  factory SanteModel.fromJson(Map<String, dynamic> json) => SanteModel(
    id: json['id'],
    userId: json['user_id'],
    tension: (json['tension'] as num?)?.toDouble(),
    poids: (json['poids'] as num?)?.toDouble(),
    temperature: (json['temperature'] as num?)?.toDouble(),
    frequenceCardiaque: (json['frequence_cardiaque'] as num?)?.toDouble(),
    symptome: json['symptome'],
    createdAt: DateTime.parse(json['created_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'tension': tension,
    'poids': poids,
    'temperature': temperature,
    'frequence_cardiaque': frequenceCardiaque,
    'symptome': symptome,
    'created_at': createdAt.toIso8601String(),
  };
}