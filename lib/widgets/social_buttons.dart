import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class SocialButtonsRow extends StatelessWidget {
  const SocialButtonsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () {
            // Logique pour la connexion avec Google
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Connexion avec Google...')),
            );
          },
          icon: const FaIcon(FontAwesomeIcons.google,
              size: 40, color: Colors.red),
        ),
        const SizedBox(width: 15),
        IconButton(
          onPressed: () {
            // Logique pour la connexion avec Apple
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Connexion avec Apple...')),
            );
          },
          icon: const FaIcon(FontAwesomeIcons.apple,
              size: 40, color: Colors.black),
        ),
        const SizedBox(width: 15),
        IconButton(
          onPressed: () {
            // Logique pour la connexion avec Twitter
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Connexion avec Twitter...')),
            );
          },
          icon: const FaIcon(FontAwesomeIcons.twitter,
              size: 40, color: Colors.lightBlue),
        ),
        const SizedBox(width: 15),
        IconButton(
          onPressed: () {
            // Logique pour la connexion avec Facebook
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Connexion avec Facebook...')),
            );
          },
          icon: const FaIcon(FontAwesomeIcons.facebook,
              size: 40, color: Colors.blueAccent),
        ),
      ],
    );
  }
}
