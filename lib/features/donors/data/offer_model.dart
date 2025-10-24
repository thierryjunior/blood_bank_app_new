import 'dart:convert';

class Offer {
  final String id;
  final String donorId; // ID du donneur qui fait l'offre
  final String donorName; // Nom du donneur
  final String bloodType;
  final String rhesus;
  final String? region;
  final String? ville;
  final String startDate; // Date de début de disponibilité (JJ/MM/AAAA)
  final String endDate; // Date de fin de disponibilité (JJ/MM/AAAA)
  final String? message; // Message additionnel
  final DateTime offerDate; // Date à laquelle l'offre a été faite
  bool isAccepted; // Si l'offre a été acceptée par un demandeur

  Offer({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.bloodType,
    required this.rhesus,
    this.region,
    this.ville,
    required this.startDate,
    required this.endDate,
    this.message,
    required this.offerDate,
    this.isAccepted = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'donorId': donorId,
        'donorName': donorName,
        'bloodType': bloodType,
        'rhesus': rhesus,
        'region': region,
        'ville': ville,
        'startDate': startDate,
        'endDate': endDate,
        'message': message,
        'offerDate': offerDate.toIso8601String(),
        'isAccepted': isAccepted,
      };

  factory Offer.fromMap(Map<String, dynamic> map) => Offer(
        id: map['id'],
        donorId: map['donorId'],
        donorName: map['donorName'],
        bloodType: map['bloodType'],
        rhesus: map['rhesus'],
        region: map['region'],
        ville: map['ville'],
        startDate: map['startDate'],
        endDate: map['endDate'],
        message: map['message'],
        offerDate: DateTime.parse(map['offerDate']),
        isAccepted: map['isAccepted'] ?? false,
      );

  static String encodeList(List<Offer> offers) =>
      json.encode(offers.map((o) => o.toMap()).toList());

  static List<Offer> decodeList(String source) =>
      (json.decode(source) as List<dynamic>)
          .map((e) => Offer.fromMap(Map<String, dynamic>.from(e)))
          .toList();
}
