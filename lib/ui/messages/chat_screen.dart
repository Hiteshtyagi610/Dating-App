import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dating_app/ui/call/audio_call.dart';
import 'package:dating_app/ui/call/video_call.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';


class ChatScreen extends StatefulWidget {
  final String otherUserId;

  const ChatScreen({super.key, required this.otherUserId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final currentUserId = FirebaseAuth.instance.currentUser!.uid;
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  late String chatId;

  @override
  void initState() {
    super.initState();
    chatId = _getChatId(currentUserId, widget.otherUserId);
  }

  /// Chat ID generator
  String _getChatId(String id1, String id2) {
    return (id1.compareTo(id2) < 0) ? "${id1}_$id2" : "${id2}_$id1";
  }

  /// SEND MESSAGE
  void sendMessage() {
    final text = messageController.text.trim();
    if (text.isEmpty) return;

    messageController.clear();

    final msg = {
      "senderId": currentUserId,
      "text": text,
      "time": FieldValue.serverTimestamp(),
    };

    FirebaseFirestore.instance
        .collection("chats")
        .doc(chatId)
        .collection("messages")
        .add(msg);

    FirebaseFirestore.instance.collection("chats").doc(chatId).set({
  "participants": [currentUserId, widget.otherUserId],
  "lastMessage": text,
  "lastMessageTime": FieldValue.serverTimestamp(),
  "updatedAt": DateTime.now().millisecondsSinceEpoch,
}, SetOptions(merge: true));


    Future.delayed(const Duration(milliseconds: 200), () {
      scrollController.jumpTo(scrollController.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          "Chat",
          style: TextStyle(color: Colors.pink, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.pink),

        /// CALL BUTTONS
        actions: [
  IconButton(
    icon: const Icon(Icons.call, color: Colors.green),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AudioCallScreen(otherUserId: widget.otherUserId),
        ),
      );
    },
  ),
  IconButton(
    icon: const Icon(Icons.videocam, color: Colors.blue),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VideoCallScreen(otherUserId: widget.otherUserId),
        ),
      );
    },
  ),
],

      ),

      body: Column(
        children: [
          /// MESSAGE LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("chats")
                  .doc(chatId)
                  .collection("messages")
                  .orderBy("time")
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                Future.delayed(const Duration(milliseconds: 100), () {
                  if (scrollController.hasClients) {
                    scrollController.jumpTo(
                        scrollController.position.maxScrollExtent);
                  }
                });

                return ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    bool isMe = msg["senderId"] == currentUserId;

                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.pink : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          msg["text"],
                          style: TextStyle(
                            color: isMe ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          /// TEXT INPUT FIELD
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: const InputDecoration(
                      hintText: "Type a message...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.pink),
                  onPressed: sendMessage,
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
