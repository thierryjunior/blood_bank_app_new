import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'appointment_list_page.dart';
import 'features/dashboard/ui/sign_in_screen.dart';
import 'user_list_page.dart';
import 'blood_stock_page.dart';
import 'upload_results_page.dart';
import 'sign_in_screen.dart'; // Importez le fichier de votre écran de connexion

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  Future<void> _signOut(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const SignInScreen()), // Remplacez LoginPage par le nom de votre classe SignInScreen
            (Route<dynamic> route) => false,
      );
    } catch (e) {
      print('Erreur de déconnexion : $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Échec de la déconnexion')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Le reste de votre code reste inchangé
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tableau de bord de l'administration"),
        backgroundColor: Colors.red,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // Action pour les notifications
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _signOut(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Statistiques',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 20),
              _buildStatsCards(),
              const SizedBox(height: 30),
              ListTile(
                leading: const Icon(Icons.calendar_today, color: Colors.red),
                title: const Text(
                  'Gestion des Rendez-vous',
                  style: TextStyle(fontSize: 18),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AppointmentListPage()),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.group, color: Colors.red),
                title: const Text(
                  'Gestion des Utilisateurs',
                  style: TextStyle(fontSize: 18),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const UserListPage()),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.bloodtype, color: Colors.red),
                title: const Text(
                  'Gestion du Stock de Sang',
                  style: TextStyle(fontSize: 18),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const BloodStockPage()),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.upload_file, color: Colors.red),
                title: const Text(
                  'Télécharger les résultats d\'analyse',
                  style: TextStyle(fontSize: 18),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const UploadResultsPage()),
                  );
                },
              ),
              const Divider(),
              _buildPieChartSection(
                title: 'Répartition des donneurs par groupe sanguin',
                role: 'donneur',
                colors: [Colors.red, Colors.blue, Colors.green, Colors.yellow, Colors.purple, Colors.orange, Colors.cyan, Colors.indigo],
              ),
              _buildPieChartSection(
                title: 'Répartition des demandeurs par groupe sanguin',
                role: 'demandeur',
                colors: [Colors.redAccent, Colors.blueAccent, Colors.greenAccent, Colors.yellowAccent, Colors.purpleAccent, Colors.orangeAccent, Colors.cyanAccent, Colors.indigoAccent],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCards() {
    return Row(
      children: [
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'donneur').snapshots(),
            builder: (context, snapshot) {
              final count = snapshot.data?.docs.length ?? 0;
              return _buildStatCard('Donneurs', Icons.person, count);
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'demandeur').snapshots(),
            builder: (context, snapshot) {
              final count = snapshot.data?.docs.length ?? 0;
              return _buildStatCard('Demandeurs', Icons.person_add, count);
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('poches_de_sang').snapshots(),
            builder: (context, snapshot) {
              final count = snapshot.data?.docs.length ?? 0;
              return _buildStatCard('Poches', Icons.bloodtype, count);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, IconData icon, int count) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 30),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            count.toString(),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChartSection({
    required String title,
    required String role,
    required List<Color> colors,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.red,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 250,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: role).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    'Aucune donnée de ${role}s trouvée. 😭',
                    style: const TextStyle(color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                );
              }

              final docs = snapshot.data!.docs;
              final Map<String, int> bloodTypeCounts = {};

              for (var doc in docs) {
                final data = doc.data() as Map<String, dynamic>;
                final String bloodType = data['groupeSanguin'] as String? ?? 'Non spécifié';
                bloodTypeCounts.update(bloodType, (value) => value + 1, ifAbsent: () => 1);
              }

              final totalDonors = docs.length;
              if (totalDonors == 0) {
                return Center(
                  child: Text(
                    'Aucune donnée de ${role}s trouvée. 😭',
                    style: const TextStyle(color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                );
              }

              final List<PieChartSectionData> sections = [];
              int colorIndex = 0;

              bloodTypeCounts.forEach((bloodType, count) {
                final double percentage = (count / totalDonors) * 100;
                sections.add(
                  PieChartSectionData(
                    color: colors[colorIndex % colors.length],
                    value: percentage,
                    title: '$bloodType\n${percentage.toStringAsFixed(1)}%',
                    radius: 80,
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                );
                colorIndex++;
              });

              return PieChart(
                PieChartData(
                  sections: sections,
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {},
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}