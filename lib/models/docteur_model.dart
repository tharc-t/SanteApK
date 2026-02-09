class Docteur {
  final int idDoc;
  final String fullnameDoc;
  final String mailDoc;
  final String specialty;

  Docteur({
    required this.idDoc,
    required this.fullnameDoc,
    required this.mailDoc,
    required this.specialty,
  });

  factory Docteur.fromJson(Map<String, dynamic> json) => Docteur(
    idDoc: json['id_doc'],
    fullnameDoc: json['fullname_doc'],
    mailDoc: json['mail_doc'],
    specialty: json['specialty'],
  );

  Map<String, dynamic> toJson() => {
    'id_doc': idDoc,
    'fullname_doc': fullnameDoc,
    'mail_doc': mailDoc,
    'specialty': specialty,
  };
}
