import 'package:cloud_firestore/cloud_firestore.dart';

enum ChatMessageType { text, audio, video }
enum MessageStatus { notSent, notView, viewed }

class ChatMessage {
  final String id;
  final String senderId;
  final String receiverId;
  final String text;
  final bool isSender; // <-- non-nullable
  final ChatMessageType messageType;
  final MessageStatus messageStatus;
  final Timestamp timestamp;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.isSender, // <-- doit toujours être passé
    required this.messageType,
    required this.messageStatus,
    required this.timestamp,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      text: map['text'] ?? '',
      isSender: map['isSender'] ?? false, // valeur par défaut pour sécurité
      messageType: ChatMessageType.values[map['messageType'] ?? 0],
      messageStatus: MessageStatus.values[map['messageStatus'] ?? 0],
      timestamp: map['timestamp'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'isSender': isSender,
      'messageType': messageType.index,
      'messageStatus': messageStatus.index,
      'timestamp': timestamp,
    };
  }
}
