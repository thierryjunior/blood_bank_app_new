import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Importation nécessaire pour Firestore
import 'package:blood_bank_app/features/auth/ui/sign_up_screen.dart';
import 'package:blood_bank_app/features/auth/ui/forgot_password_screen.dart';
import 'package:blood_bank_app/widgets/social_buttons.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  String email = '';
  String password = '';
  bool isLoading = false;

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      // 1️⃣ Connexion avec FirebaseAuth
      final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Vérifier si l'utilisateur est bien connecté
      if (userCredential.user != null) {
        // 2️⃣ Récupérer le rôle de l'utilisateur depuis Firestore
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .get();

        final role = userDoc.data()?['role'];

        // 3️⃣ Succès → Redirection conditionnelle en fonction du rôle
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Connexion réussie ✅")),
        );

        if (role == 'admin') {
          // Si le rôle est 'admin', rediriger vers la page d'administration
          Navigator.pushReplacementNamed(context, '/admin_home');
        } else {
          // Sinon, rediriger vers le tableau de bord standard
          Navigator.pushReplacementNamed(context, '/dashboard');
        }
      }
    } on FirebaseAuthException catch (e) {
      // 4️⃣ Gestion des erreurs de connexion
      String message = "Une erreur est survenue";
      if (e.code == 'user-not-found') {
        message = "Aucun utilisateur trouvé avec cet email";
      } else if (e.code == 'wrong-password') {
        message = "Mot de passe incorrect";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade50,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Connexion",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 40),

                // Email
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email, color: Colors.red),
                  ),
                  validator: (value) =>
                  value == null || value.isEmpty ? 'Entrez votre email' : null,
                  onChanged: (value) => email = value,
                ),
                const SizedBox(height: 20),

                // Mot de passe
                TextFormField(
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mot de passe',
                    prefixIcon: Icon(Icons.lock, color: Colors.red),
                  ),
                  validator: (value) =>
                  value == null || value.isEmpty ? 'Entrez votre mot de passe' : null,
                  onChanged: (value) => password = value,
                ),
                const SizedBox(height: 10),

                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, '/forgot_password');
                    },
                    child: const Text(
                      "Mot de passe oublié ?",
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Bouton connexion
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _signIn,
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("SE CONNECTER"),
                  ),
                ),

                const SizedBox(height: 20),
                const Text("Connectez-vous avec", style: TextStyle(fontSize: 16)),
                const SizedBox(height: 10),

                const SocialButtonsRow(),

                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Vous n'avez pas de compte ? "),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacementNamed(context, '/signup');
                      },
                      child: const Text(
                        "Inscrivez-vous",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
