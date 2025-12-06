import 'package:dating_app/auth/login_page.dart';
import 'package:dating_app/ui/reels/reel_upload.dart';
import 'package:dating_app/widgets/reel_video_player.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class Reels extends StatefulWidget {
  const Reels({super.key});

  @override
  State<Reels> createState() => _ReelsState();
}

class _ReelsState extends State<Reels> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9B659),

      // TOP BAR
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              height: 32,
              width: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage("assets/images/logo.png"),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 10),

            const Text(
              "dating app",
              style: TextStyle(
                color: Color(0xFFFF4081),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        actions: [
          InkWell(
            onTap: () async {
              try {
                await ReelService().pickAndUploadReel();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Reel Uploaded Successfully")),
                );
              } catch (e) {
                if (e == "User Not Logged In") {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
                }
              }
            },
            child: Container(
              height: 42,
              width: 42,
              margin: const EdgeInsets.only(right: 15),
              decoration: const BoxDecoration(
                color: Color(0xFFFF4081),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
      ),

      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("reels")
            .orderBy("createdAt", descending: true)
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No Reels Available",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }

          final reels = snapshot.data!.docs;

          return PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: reels.length,
            itemBuilder: (context, index) {
              final data = reels[index].data() as Map<String, dynamic>;

              return ReelVideoPlayer(
                videoUrl: data["videoUrl"],
                username: data["username"],
                caption: data["caption"],
                tags: List<String>.from(data["tags"]),
              );
            },
          );
        },
      ),
    );
  }
}
