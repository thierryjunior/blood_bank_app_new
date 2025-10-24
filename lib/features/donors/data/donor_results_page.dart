// dans donor_results_page.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

class DonorResultsPage extends StatelessWidget {
  const DonorResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Résultats d\'Analyse'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('results')
            .where('donorId', isEqualTo: userId) // Filtrer par l'ID du donneur
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Aucun résultat d\'analyse disponible.'));
          }

          final results = snapshot.data!.docs;

          return ListView.builder(
            itemCount: results.length,
            itemBuilder: (context, index) {
              final result = results[index];
              final resultData = result.data() as Map<String, dynamic>;
              final fileName = resultData['fileName'] as String;
              final fileUrl = resultData['fileUrl'] as String;

              return ListTile(
                title: Text(fileName),
                subtitle: Text('Téléchargé le : ${resultData['uploadedAt'].toDate()}'),
                trailing: IconButton(
                  icon: const Icon(Icons.file_download),
                  onPressed: () async {
                    if (await canLaunchUrl(Uri.parse(fileUrl))) {
                      await launchUrl(Uri.parse(fileUrl));
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Impossible d\'ouvrir le fichier.')),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> launchUrl(Uri parse) async {}
}