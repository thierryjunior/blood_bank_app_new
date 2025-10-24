import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../chat/models/user_model.dart';
import '../../chat/ui/messages_screen.dart';

class UsersListPage extends StatelessWidget {
  final String currentUserId;

  const UsersListPage({super.key, required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Choisissez un utilisateur")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Aucun utilisateur disponible"));
          }

          // Convertit les documents Firestore en UserModel
          final users = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;

            // Sécurise les valeurs pour éviter les null
            return UserModel(
              uid: data['uid'] ?? '',
              name: data['name'] ?? 'Nom inconnu',
              email: data['email'] ?? '',
              avatarUrl: data['avatarUrl'], // peut rester null
              isOnline: data['isOnline'] ?? false,
            );
          }).where((user) => user.uid != currentUserId).toList();

          if (users.isEmpty) {
            return const Center(child: Text("Aucun utilisateur disponible"));
          }

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                      ? NetworkImage(user.avatarUrl!)
                      : const AssetImage("assets/images/user_2.png") as ImageProvider,
                ),
                title: Text(user.name.isNotEmpty ? user.name : "Nom inconnu"),
                subtitle: Text(user.isOnline ? "En ligne" : "Hors ligne"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MessagesScreen(
                        currentUserId: currentUserId,
                        otherUserId: user.uid,
                        otherUserName: user.name.isNotEmpty ? user.name : "Utilisateur",
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
