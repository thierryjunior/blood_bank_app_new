import 'package:flutter/material.dart';
import '../../../constants.dart';
import 'components/body.dart';

class MessagesScreen extends StatelessWidget {
  final String currentUserId;
  final String otherUserId;
  final String otherUserName;
  final String? otherUserAvatar; // Optionnel : URL ou chemin local

  const MessagesScreen({
    super.key,
    required this.currentUserId,
    required this.otherUserId,
    required this.otherUserName,
    this.otherUserAvatar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: kPrimaryColor,
        title: Row(
          children: [
            BackButton(color: Colors.white),
            const SizedBox(width: kDefaultPadding / 2),
            CircleAvatar(
              radius: 20,
              backgroundImage: otherUserAvatar != null
                  ? NetworkImage(otherUserAvatar!)
                  : const AssetImage("assets/images/user_2.png") as ImageProvider,
            ),
            const SizedBox(width: kDefaultPadding / 2),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  otherUserName,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const Text(
                  "En ligne",
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call, color: Colors.white),
            onPressed: () {
              // TODO: Appel vocal
            },
          ),
          IconButton(
            icon: const Icon(Icons.videocam, color: Colors.white),
            onPressed: () {
              // TODO: Appel vidéo
            },
          ),
        ],
      ),
      body: Body(
        currentUserId: currentUserId,
        otherUserId: otherUserId,
      ),
    );
  }
}
