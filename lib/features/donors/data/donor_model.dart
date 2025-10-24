import 'dart:convert';

class Donor {
  final String id;
  final String nom;
  final String prenom;
  final String numeroId;
  final String? genre; // M/F
  final String? dateNaissance; // yyyy-MM-dd
  final String bloodType; // A, B, AB, O
  final String rhesus; // + or -
  final String? region;
  final String? ville;
  final String? telephone;
  final String? profession;
  final String? dernierDon; // yyyy-MM-dd
  bool
      isAvailable; // Nouveau: pour indiquer la disponibilité du donneur (utilisé pour les requêtes)

  Donor({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.numeroId,
    required this.bloodType,
    required this.rhesus,
    this.genre,
    this.dateNaissance,
    this.region,
    this.ville,
    this.telephone,
    this.profession,
    this.dernierDon,
    this.isAvailable = true, // Par défaut, un donneur est disponible
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'nom': nom,
        'prenom': prenom,
        'numeroId': numeroId,
        'genre': genre,
        'dateNaissance': dateNaissance,
        'bloodType': bloodType,
        'rhesus': rhesus,
        'region': region,
        'ville': ville,
        'telephone': telephone,
        'profession': profession,
        'dernierDon': dernierDon,
        'isAvailable': isAvailable,
      };

  factory Donor.fromMap(Map<String, dynamic> map) => Donor(
        id: map['id'],
        nom: map['nom'],
        prenom: map['prenom'],
        numeroId: map['numeroId'],
        genre: map['genre'],
        dateNaissance: map['dateNaissance'],
        bloodType: map['bloodType'],
        rhesus: map['rhesus'],
        region: map['region'],
        ville: map['ville'],
        telephone: map['telephone'],
        profession: map['profession'],
        dernierDon: map['dernierDon'],
        isAvailable: map['isAvailable'] ??
            true, // Gérer les anciennes données sans isAvailable
      );

  static String encodeList(List<Donor> donors) =>
      json.encode(donors.map((d) => d.toMap()).toList());

  static List<Donor> decodeList(String source) =>
      (json.decode(source) as List<dynamic>)
          .map((e) => Donor.fromMap(Map<String, dynamic>.from(e)))
          .toList();
}
