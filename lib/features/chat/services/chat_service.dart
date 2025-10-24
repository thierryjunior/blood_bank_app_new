import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_message.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Génère un ID unique de conversation entre deux utilisateurs
  String getChatId(String uid1, String uid2) {
    return uid1.hashCode <= uid2.hashCode ? '$uid1-$uid2' : '$uid2-$uid1';
  }

  /// Envoie un message et crée automatiquement la conversation si elle n'existe pas
  Future<void> sendMessage(ChatMessage message) async {
    try {
      final chatId = getChatId(message.senderId, message.receiverId);

      // Si l'ID est vide, Firestore générera automatiquement un ID
      final docRef = message.id.isEmpty
          ? _firestore.collection('chats').doc(chatId).collection('messages').doc()
          : _firestore.collection('chats').doc(chatId).collection('messages').doc(message.id);

      await docRef.set(message.toMap());
    } catch (e) {
      print("Erreur en envoyant le message : $e");
      rethrow;
    }
  }

  /// Récupère les messages d'une conversation en temps réel
  Stream<List<ChatMessage>> getMessages(String uid1, String uid2) {
    final chatId = getChatId(uid1, uid2);

    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) {
      final data = doc.data();
      // Sécurité : si un champ manque, fromMap gère les valeurs par défaut
      return ChatMessage.fromMap(data as Map<String, dynamic>);
    })
        .toList());
  }

  /// Marque tous les messages comme vus
  Future<void> markMessagesAsViewed(String uid1, String uid2) async {
    final chatId = getChatId(uid1, uid2);
    final batch = _firestore.batch();

    final querySnapshot = await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .where('receiverId', isEqualTo: uid1)
        .where('messageStatus', isEqualTo: MessageStatus.notView.index)
        .get();

    for (var doc in querySnapshot.docs) {
      batch.update(doc.reference, {'messageStatus': MessageStatus.viewed.index});
    }

    await batch.commit();
  }
}
