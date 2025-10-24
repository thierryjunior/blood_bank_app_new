import 'dart:convert';

enum RequestType { urgent, planned }

class Request {
  final String id;
  final String requesterId; // ID de l'utilisateur qui fait la demande
  final String donorId; // ID du donneur visé par la demande
  final String donorName; // Nom du donneur pour affichage
  final String bloodType; // Groupe sanguin demandé
  final String rhesus; // Rhésus demandé
  final String? region; // Région de la demande
  final String? ville; // Ville de la demande
  final RequestType type; // Urgent ou Planifié
  final String?
      plannedDate; // Date prévue pour une demande planifiée (JJ/MM/AAAA)
  final String message; // Message du demandeur
  final DateTime requestDate; // Date à laquelle la demande a été faite
  bool isAccepted; // Si le donneur a accepté
  bool isCompleted; // Si le don a été effectué
  bool isCancelled; // Si la demande a été annulée

  Request({
    required this.id,
    required this.requesterId,
    required this.donorId,
    required this.donorName,
    required this.bloodType,
    required this.rhesus,
    this.region,
    this.ville,
    required this.type,
    this.plannedDate,
    required this.message,
    required this.requestDate,
    this.isAccepted = false,
    this.isCompleted = false,
    this.isCancelled = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'requesterId': requesterId,
        'donorId': donorId,
        'donorName': donorName,
        'bloodType': bloodType,
        'rhesus': rhesus,
        'region': region,
        'ville': ville,
        'type': type.toString().split('.').last, // Convertir l'enum en String
        'plannedDate': plannedDate,
        'message': message,
        'requestDate':
            requestDate.toIso8601String(), // Stocker comme String ISO
        'isAccepted': isAccepted,
        'isCompleted': isCompleted,
        'isCancelled': isCancelled,
      };

  factory Request.fromMap(Map<String, dynamic> map) => Request(
        id: map['id'],
        requesterId: map['requesterId'],
        donorId: map['donorId'],
        donorName: map['donorName'],
        bloodType: map['bloodType'],
        rhesus: map['rhesus'],
        region: map['region'],
        ville: map['ville'],
        type: RequestType.values
            .firstWhere((e) => e.toString().split('.').last == map['type']),
        plannedDate: map['plannedDate'],
        message: map['message'],
        requestDate: DateTime.parse(map['requestDate']),
        isAccepted: map['isAccepted'] ?? false,
        isCompleted: map['isCompleted'] ?? false,
        isCancelled: map['isCancelled'] ?? false,
      );

  static String encodeList(List<Request> requests) =>
      json.encode(requests.map((r) => r.toMap()).toList());

  static List<Request> decodeList(String source) =>
      (json.decode(source) as List<dynamic>)
          .map((e) => Request.fromMap(Map<String, dynamic>.from(e)))
          .toList();
}
