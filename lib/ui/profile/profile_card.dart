import 'package:dating_app/ui/messages/chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';


class ProfileCardPage extends StatefulWidget {
  final String userId;

  const ProfileCardPage({super.key, required this.userId});

  @override
  State<ProfileCardPage> createState() => _ProfileCardPageState();
}

class _ProfileCardPageState extends State<ProfileCardPage> {
  Map<String, dynamic>? userData;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchDetails();
  }

  Future<void> fetchDetails() async {
    try {
      DocumentSnapshot snap = await FirebaseFirestore.instance
          .collection("users")
          .doc(widget.userId)
          .get();

      if (snap.exists) {
        setState(() {
          userData = snap.data() as Map<String, dynamic>;
        });
      }
    } catch (e) {
      print("Error loading profile: $e");
    }
    setState(() => loading = false);
  }

  int? calculateAge(dynamic dobField) {
    try {
      if (dobField is Timestamp) {
        final dob = dobField.toDate();
        final now = DateTime.now();
        int age = now.year - dob.year;
        if (now.month < dob.month ||
            (now.month == dob.month && now.day < dob.day)) {
          age--;
        }
        return age;
      }
    } catch (_) {}
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(
          userData?["name"] ?? "",
          style: const TextStyle(
            color: Color(0xFFFF4081),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.pink))
          : userData == null
              ? const Center(
                  child: Text("User not found",
                      style: TextStyle(color: Colors.black)),
                )
              : buildProfileUI(),
    );
  }

  Widget buildProfileUI() {
    final photoUrl = userData!["photoUrl"] ?? "";
    final name = userData!["name"] ?? "";
    final city = userData!["city"] ?? "";
    final bio = userData!["bio"] ?? "";
    final dob = userData!["dob"];
    final age = calculateAge(dob);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // IMAGE CARD
          Container(
            margin: const EdgeInsets.only(top: 20),
            height: 380,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                photoUrl.isNotEmpty
                    ? photoUrl
                    : "https://via.placeholder.com/600x800.png?text=No+Image",
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // NAME + AGE
          Text(
            "$name${age != null ? ", $age" : ""}",
            style: const TextStyle(
              fontSize: 28,
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          // ---- ONLY CITY ----
          detailTile("City", city),

          const SizedBox(height: 20),

          // ---- Bio ----
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "About",
              style: TextStyle(
                fontSize: 20,
                color: Color(0xFFFF4081),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            bio.isEmpty ? "No bio added" : bio,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 40),

          // MESSAGE BUTTON
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF4081),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ChatScreen(otherUserId: widget.userId),
                  ),
                );
              },
              child: const Text(
                "Message",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // CONTINUE BUTTON
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade200,
                foregroundColor: Colors.black87,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Continue Browsing Profiles",
                style: TextStyle(fontSize: 18),
              ),
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget detailTile(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            "$label: ",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
