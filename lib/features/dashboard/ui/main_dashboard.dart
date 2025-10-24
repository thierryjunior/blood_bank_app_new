import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:blood_bank_app/features/donors/ui/donors_page.dart';
import 'package:blood_bank_app/features/donors/ui/search_page.dart';
import 'package:blood_bank_app/features/offers/ui/offers_page.dart';
import 'package:blood_bank_app/features/requests/ui/requests_list_page.dart';
import 'package:blood_bank_app/features/users/ui/users_list_page.dart';

class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _dialogAnimationController;
  late Animation<double> _scaleAnimation;

  late String currentUserId;

  late List<Widget> _widgetOptions;

  @override
  void initState() {
    super.initState();

    // Récupération de l'utilisateur courant
    currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

    // Initialisation des widgets
    _widgetOptions = [
      const _HomeContent(),
      SearchPage(),
      OffersPage(),
      RequestsListPage(),
      UsersListPage(currentUserId: currentUserId), // Chat
      const Center(
        child: Text(
          "Paramètres",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    ];

    _dialogAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = CurvedAnimation(
        parent: _dialogAnimationController, curve: Curves.easeOutBack);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showDonorQuestionDialog();
    });
  }

  @override
  void dispose() {
    _dialogAnimationController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _showDonorQuestionDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (BuildContext buildContext, _, __) {
        return ScaleTransition(
          scale: _scaleAnimation,
          child: AlertDialog(
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Column(
              children: [
                Icon(Icons.bloodtype,
                    color: Theme.of(context).primaryColor, size: 50),
                const SizedBox(height: 10),
                const Text(
                  'Voulez-vous vous mentionner comme un donneur ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
            content: const Text(
              'Aidez à sauver des vies en devenant un donneur de sang !',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey),
            ),
            actionsAlignment: MainAxisAlignment.spaceEvenly,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Pas maintenant"),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await Navigator.pushNamed(context, "/add_donor");
                },
                child: const Text("Oui"),
              ),
            ],
          ),
        );
      },
    );
    _dialogAnimationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(context),
      appBar: AppBar(
        title: const Text("Blood Bank BF"),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Aucune nouvelle notification.")),
              );
            },
          )
        ],
      ),
      body: Center(child: _widgetOptions[_selectedIndex]),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red.shade800,
        child: const Icon(Icons.add, size: 30),
        onPressed: () {
          Navigator.pushNamed(context, "/add_donor");
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.red.shade800,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Accueil"),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: "Recherche"),
          BottomNavigationBarItem(
              icon: Icon(Icons.volunteer_activism), label: "Offres"),
          BottomNavigationBarItem(
              icon: Icon(Icons.playlist_add_check), label: "Demandes"),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: "Messages"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Paramètres"),
        ],
      ),
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.red.shade800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Icon(Icons.bloodtype, size: 50, color: Colors.white),
                SizedBox(height: 10),
                Text("Blood Bank BF",
                    style: TextStyle(color: Colors.white, fontSize: 20)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Mon Profil"),
            onTap: () {
              Navigator.pop(context); // ferme le drawer
              Navigator.pushNamed(context, "/profile");
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text("Paramètres"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/questionnaire"); // page existante
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Déconnexion"),
            onTap: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, "/signin");
            },
          ),
        ],
      ),
    );
  }
} // <-- fermeture de _MainDashboardState

// ----------------- _HomeContent défini en dehors -----------------
class _HomeContent extends StatelessWidget {
  const _HomeContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.red.shade100,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.shade100.withOpacity(0.5),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                FaIcon(FontAwesomeIcons.handHoldingMedical,
                    size: 60, color: Theme.of(context).primaryColor),
                const SizedBox(width: 20),
                Expanded(
                  child: Text(
                    "Le plus beau du don c'est le don de SOI",
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          Text("Sauvons des vies ensemble",
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(color: Colors.grey.shade700)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStat(context, "500+", "Dons effectués"),
                _buildStat(context, "120+", "Donneurs actifs"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold)),
        Text(label,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(color: Colors.grey.shade700)),
      ],
    );
  }
}
