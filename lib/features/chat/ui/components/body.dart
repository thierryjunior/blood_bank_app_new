import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../../constants.dart';
import '../../models/chat_message.dart';
import '../../services/chat_service.dart';
import 'chat_input_field.dart';
import 'message.dart';

class Body extends StatefulWidget {
  final String currentUserId;
  final String otherUserId;

  const Body({
    super.key,
    required this.currentUserId,
    required this.otherUserId,
  });

  @override
  State<Body> createState() => _BodyState();
}

class _BodyState extends State<Body> {
  late ChatService _chatService;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _chatService = ChatService();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String messageText) async {
    if (messageText.trim().isEmpty) return;

    final message = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: widget.currentUserId,
      receiverId: widget.otherUserId,
      text: messageText,
      isSender: true,
      messageType: ChatMessageType.text,
      messageStatus: MessageStatus.notSent,
      timestamp: Timestamp.fromDate(DateTime.now()),
    );

    await _chatService.sendMessage(message);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: StreamBuilder<List<ChatMessage>>(
            stream: _chatService.getMessages(widget.currentUserId, widget.otherUserId),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final messages = snapshot.data!;
              return ListView.builder(
                reverse: true,
                padding: const EdgeInsets.symmetric(vertical: kDefaultPadding),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return Message(message: messages[index]);
                },
              );
            },
          ),
        ),
        ChatInputField(
          controller: _controller, // <-- passer le controller ici
          onSend: _sendMessage,
        ),
      ],
    );
  }
}
