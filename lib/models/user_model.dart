class User {
  // Correction: Utilisation de 'id' pour suivre les conventions Dart
  // et assurer la cohérence avec les autres modèles.
  final int id;
  final String fullname;
  final String email;
  // Ajout d'un champ d'adresse pour la cohérence avec la page de profil
  final String? address;

  User({
    required this.id,
    required this.fullname,
    required this.email,
    this.address,
  });

  /// Pour l'inscription ou la mise à jour (on n'envoie pas l'id)
  Map<String, dynamic> toJson() => {
        "fullname": fullname,
        "email": email,
        if (address != null) "address": address,
      };

  /// Pour la réponse du serveur
  factory User.fromJson(Map<String, dynamic> json) => User(
        // Gère 'id' et l'ancien 'user_id' pour plus de flexibilité avec l'API
        id: json["id"] ?? json["user_id"] ?? 0,
        fullname: json["fullname"] ?? '',
        email: json["email"] ?? '',
        address: json["address"],
      );
}
