class RendezVous {
  // Correction: idRdv est rendu optionnel car il n'existe pas lors de la création.
  final int? idRdv;
  final int userId;
  final int idDoc;
  final String fullname;
  final String email;
  final String fullnameDoc;
  final String mailDoc;
  final DateTime dateRdv;
  final String heureRdv;
  final String hopital;

  RendezVous({
    this.idRdv, // Correction: n'est plus requis.
    required this.userId,
    required this.idDoc,
    required this.fullname,
    required this.email,
    required this.fullnameDoc,
    required this.mailDoc,
    required this.dateRdv,
    required this.heureRdv,
    required this.hopital,
  });


  factory RendezVous.fromJson(Map<String, dynamic> json) => RendezVous(
    idRdv     : json['id'],        // ✅ was 'id_rdv'
    userId    : json['user_id'],
    idDoc     : json['id_doc'],
    fullname  : json['fullname'],
    email     : json['email'],
    fullnameDoc: json['fullname_doc'],
    mailDoc   : json['mail_doc'],
    dateRdv   : DateTime.parse(json['date_rdv']),
    heureRdv  : json['heure_rdv'],
    hopital   : json['hopital'],
  );

  Map<String, dynamic> toJson() => {
    if (idRdv != null) 'id': idRdv,   // ✅ was 'id_rdv'
    'user_id'     : userId,
    'id_doc'      : idDoc,
    'fullname'    : fullname,
    'email'       : email,
    'fullname_doc': fullnameDoc,
    'mail_doc'    : mailDoc,
    'date_rdv'    : dateRdv.toUtc().toIso8601String(),
    'heure_rdv'   : heureRdv,
    'hopital'     : hopital,
  };
}
