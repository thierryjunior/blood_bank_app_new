import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:blood_bank_app/features/donors/data/donor_model.dart';
import 'package:blood_bank_app/features/donors/ui/donor_detail_page.dart';

class DonorCard extends StatelessWidget {
  final Donor donor;
  const DonorCard({super.key, required this.donor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3, // Ombre plus légère comme sur l'image
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10)), // Bordures plus petites
      child: InkWell(
        onTap: () {
          // Navigue vers la page de détails du donneur
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DonorDetailPage(donor: donor),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0), // Padding réduit
          child: Row(
            children: [
              // Icône de sang à gauche
              CircleAvatar(
                radius: 22, // Taille réduite
                backgroundColor: Colors.red.shade100,
                child: const FaIcon(FontAwesomeIcons.tint,
                    color: Colors.red, size: 20),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Num. ID: ${donor.numeroId}', // Numéro d'identification
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Région: ${donor.region ?? 'Non spécifiée'}', // Région
                      style:
                          const TextStyle(color: Colors.black87, fontSize: 14),
                    ),
                    // Optionnel: Vous pouvez ajouter le groupe sanguin ici si désiré
                    // Text(
                    //   'Groupe: ${donor.bloodType}${donor.rhesus}',
                    //   style: const TextStyle(color: Colors.black54, fontSize: 12),
                    // ),
                  ],
                ),
              ),
              // Icône de groupe sanguin à droite
              Text(
                '${donor.bloodType}${donor.rhesus}',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.arrow_forward_ios,
                  color: Colors.grey, size: 18), // Petite flèche
            ],
          ),
        ),
      ),
    );
  }
}
