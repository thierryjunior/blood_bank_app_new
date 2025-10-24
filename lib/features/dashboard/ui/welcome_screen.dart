import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _checkingAuth = true;

  @override
  void initState() {
    super.initState();

    // Vérifie si un utilisateur est déjà connecté
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        // L'utilisateur est connecté → on redirige
        Navigator.pushReplacementNamed(context, '/dashboard');
      } else {
        // Pas d’utilisateur → on affiche la page normalement
        setState(() {
          _checkingAuth = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Pendant la vérification, on peut afficher un écran de chargement
    if (_checkingAuth) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.red),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // Dégradé de fond rouge
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFB71C1C), Color(0xFFE57373)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Filtre semi-transparent
          Container(color: Colors.black.withOpacity(0.2)),
          // Contenu principal
          SafeArea(
            child: Column(
              children: [
                // En-tête avec logo textuel
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: const [
                      Icon(Icons.bloodtype, color: Colors.white, size: 40),
                      SizedBox(width: 12),
                      Text(
                        'Blood Bank BF',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 50),
                // Goutte de sang centrale stylisée avec Hero pour l’animation
                const Center(
                  child: Hero(
                    tag: "logo",
                    child: Icon(Icons.bloodtype, size: 150, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 30),
                // Texte d'accueil
                const Text(
                  'Bienvenue sur Blood Bank BF',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32.0),
                  child: Text(
                    'Votre application de gestion de dons de sang, 100% burkinabé et conviviale.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                ),
                const Spacer(),
                // Boutons d'action
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.login),
                          label: const Text('Se connecter'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade900,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            textStyle: const TextStyle(fontSize: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pushNamed(context, '/signin');
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.person_add),
                          label: const Text('S\'inscrire'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            textStyle: const TextStyle(fontSize: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: const BorderSide(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                          onPressed: () {
                            Navigator.pushNamed(context, '/signup');
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
