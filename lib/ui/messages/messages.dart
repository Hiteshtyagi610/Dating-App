import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'chat_screen.dart';

class Messages extends StatefulWidget {
  const Messages({super.key});

  @override
  State<Messages> createState() => _MessagesState();
}

class _MessagesState extends State<Messages> {
  String searchQuery = "";
  final currentUserId = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset("assets/images/logo.jpg", height: 35),
            ),
            const SizedBox(width: 10),
            const Text(
              "Dating APP",
              style: TextStyle(
                color: Colors.pink,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            )
          ],
        ),
      ),

      body: Column(
        children: [
          /// SEARCH BAR
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: TextField(
              onChanged: (value) {
                setState(() => searchQuery = value.toLowerCase());
              },
              decoration: const InputDecoration(
                icon: Icon(Icons.search, color: Colors.pink),
                border: InputBorder.none,
                hintText: "Search conversations...",
              ),
            ),
          ),

          const SizedBox(height: 20),

          /// CHAT LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("chats")
                  .where("participants", arrayContains: currentUserId)
                  .orderBy("updatedAt", descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.pink),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return buildEmptyState();
                }

                final chats = snapshot.data!.docs;

                /// SEARCH FILTER
                final filtered = chats.where((doc) {
                  String lastMessage = doc["lastMessage"] ?? "";
                  return lastMessage.toLowerCase().contains(searchQuery);
                }).toList();

                if (filtered.isEmpty) return buildEmptyState();

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    var chat = filtered[index];
                    return buildChatTile(chat);
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }

  /// EMPTY STATE UI
  Widget buildEmptyState() {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.pink.shade200, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chat_bubble_outline,
                size: 45, color: Colors.pink.shade300),
            const SizedBox(height: 10),
            const Text(
              "No conversations yet",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 5),
            const Text(
              "Your matches will appear here.\nSay hi and keep the vibe going!",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  /// CHAT TILE BUILDER
  Widget buildChatTile(DocumentSnapshot chat) {
    List participants = chat["participants"];
    String otherUserId =
        participants.firstWhere((id) => id != currentUserId);

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection("users").doc(otherUserId).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        var user = snapshot.data!;
        String name = user["name"] ?? "Unknown";
        String profilePic = user["photoUrl"] ?? "";


        return ListTile(
          leading: CircleAvatar(
            radius: 25,
            backgroundImage:
                profilePic.isNotEmpty ? NetworkImage(profilePic) : null,
            child: profilePic.isEmpty
                ? const Icon(Icons.person, color: Colors.white)
                : null,
          ),
          title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(
            chat["lastMessage"] ?? "",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChatScreen(
                  otherUserId: otherUserId,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
