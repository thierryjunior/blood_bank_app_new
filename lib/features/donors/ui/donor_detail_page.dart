import 'package:flutter/material.dart';
import 'package:blood_bank_app/features/donors/data/donor_model.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:blood_bank_app/features/requests/ui/request_page.dart'; // Import nécessaire pour la page de demande

class DonorDetailPage extends StatelessWidget {
  final Donor donor;
  const DonorDetailPage({super.key, required this.donor});

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context)
        .textTheme
        .titleSmall
        ?.copyWith(color: Colors.grey.shade700);
    final valueStyle = Theme.of(context)
        .textTheme
        .titleMedium
        ?.copyWith(fontWeight: FontWeight.w600);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail du donneur'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 8,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const FaIcon(FontAwesomeIcons.tint,
                          color: Colors.red, size: 30),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${donor.prenom} ${donor.nom}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor),
                          ),
                          const SizedBox(height: 4),
                          Text('ID: ${donor.numeroId}', style: labelStyle),
                        ],
                      ),
                    )
                  ],
                ),
                const Divider(height: 40, thickness: 1, color: Colors.grey),

                _buildInfoRow(
                  context,
                  icon: FontAwesomeIcons.droplet,
                  label: 'Groupe Sanguin',
                  value: '${donor.bloodType}${donor.rhesus}',
                  isHighlight: true,
                ),
                const SizedBox(height: 20),

                _buildInfoRow(context,
                    icon: Icons.person_outline,
                    label: 'Genre',
                    value: donor.genre ?? '-'),
                _buildInfoRow(context,
                    icon: Icons.cake,
                    label: 'Date de naissance',
                    value: donor.dateNaissance ?? '-'),
                _buildInfoRow(context,
                    icon: Icons.phone,
                    label: 'Téléphone',
                    value: donor.telephone ?? '-'),
                _buildInfoRow(context,
                    icon: Icons.work,
                    label: 'Profession',
                    value: donor.profession ?? '-'),
                _buildInfoRow(context,
                    icon: Icons.location_on,
                    label: 'Région',
                    value: donor.region ?? '-'),
                _buildInfoRow(context,
                    icon: Icons.location_city,
                    label: 'Ville',
                    value: donor.ville ?? '-'),
                _buildInfoRow(context,
                    icon: Icons.event,
                    label: 'Dernier Don',
                    value: donor.dernierDon ?? '-'),

                const SizedBox(height: 30),
                // Le bouton pour faire une demande de don
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(FontAwesomeIcons.handHoldingMedical),
                    label: const Text('Faire une demande de don'),
                    onPressed: () {
                      // Navigue vers la page de demande avec les infos du donneur
                      Navigator.pushNamed(
                        context,
                        '/request_donor',
                        arguments:
                            donor, // Passe l'objet donneur comme argument
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    bool isHighlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon,
              color: isHighlight
                  ? Theme.of(context).primaryColor
                  : Colors.grey.shade600,
              size: 22),
          const SizedBox(width: 15),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isHighlight
                        ? Theme.of(context).primaryColor
                        : Colors.black87,
                  ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: isHighlight
                        ? Theme.of(context).primaryColor
                        : Colors.black87,
                    fontWeight:
                        isHighlight ? FontWeight.bold : FontWeight.normal,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
