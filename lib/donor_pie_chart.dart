import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DonorPieChart extends StatelessWidget {
  const DonorPieChart({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('role', isEqualTo: 'donneur')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        // A. Agrégation des données par groupe sanguin
        final donneurs = snapshot.data!.docs;
        Map<String, int> bloodGroupCount = {};
        for (var doc in donneurs) {
          final data = doc.data() as Map<String, dynamic>;
          String groupeSanguin = data['groupeSanguin'] ?? 'Inconnu';
          bloodGroupCount.update(groupeSanguin, (value) => value + 1,
              ifAbsent: () => 1);
        }

        // B. Conversion des données pour le graphique
        final List<PieChartSectionData> sections =
        bloodGroupCount.entries.map((entry) {
          return PieChartSectionData(
            color: _getBloodGroupColor(entry.key),
            value: entry.value.toDouble(),
            title: '${entry.key}\n${entry.value}',
            radius: 80,
            titleStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }).toList();

        return Center(
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 40,
              sectionsSpace: 2,
              startDegreeOffset: -90,
            ),
          ),
        );
      },
    );
  }

  // Fonction pour associer une couleur à chaque groupe sanguin
  Color _getBloodGroupColor(String group) {
    switch (group) {
      case 'A+':
        return Colors.blue;
      case 'A-':
        return Colors.lightBlue;
      case 'B+':
        return Colors.green;
      case 'B-':
        return Colors.lightGreen;
      case 'O+':
        return Colors.purple;
      case 'O-':
        return Colors.pink;
      case 'AB+':
        return Colors.orange;
      case 'AB-':
        return Colors.deepOrange;
      default:
        return Colors.grey;
    }
  }
}

PieChartData({required List<dynamic> sections, required int centerSpaceRadius, required int sectionsSpace, required int startDegreeOffset}) {
}