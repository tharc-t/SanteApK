class SanteModel {
  final int? idSante;
  final int userId;
  final double poids;
  final int taille;
  final double temperature;
  final String pression;
  final DateTime dateSaisie;

  SanteModel({
    this.idSante,
    required this.userId,
    required this.poids,
    required this.taille,
    required this.temperature,
    required this.pression,
    required this.dateSaisie,
  });

  factory SanteModel.fromJson(Map<String, dynamic> json) => SanteModel(
    idSante: json['id_sante'],
    userId: json['user_id'],
    poids: json['poids'].toDouble(),
    taille: json['taille'],
    temperature: json['temperature'].toDouble(),
    pression: json['pression'],
    dateSaisie: DateTime.parse(json['date_saisie']),
  );
}