import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_service.dart';
import 'features/authentication/data/auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.title});
  final String title;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthService _authService = AuthService();
  User? _currentUser;
  String _message = 'Connexion en cours...';

  @override
  void initState() {
    super.initState();
    _signInAndCheckUser();
  }

  Future<void> _signInAndCheckUser() async {
    final user = await _authService.signInAnonymously();
    if (user != null) {
      setState(() {
        _currentUser = user;
        _message = 'Bonjour, bienvenue sur votre application !';
      });
    } else {
      setState(() {
        _message = "Erreur de connexion. Veuillez réessayer.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              _message,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            if (_currentUser != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  'ID Utilisateur (anonyme) : ${_currentUser!.uid}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
