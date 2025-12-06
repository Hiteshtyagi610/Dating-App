// profile_page.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dating_app/auth/login_page.dart';
import 'package:dating_app/ui/profile/update_profile.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';


class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  bool isLoading = true;

  String uid = "";
  String photoUrl = "";
  int photoCacheBuster = 0;

  String name = "";
  String email = "";
  String phone = "";
  String dob = "";
  String gender = "";
  String preference = "";
  String city = "";
  String bio = "";
  String plan = "Free";

  @override
  void initState() {
    super.initState();
    final user = _auth.currentUser;
    if (user != null) {
      uid = user.uid;
      _loadData();
    } else {
      // No user signed in — show defaults
      setState(() => isLoading = false);
    }
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    // Default values (ensure UI shows placeholders if doc missing)
    photoUrl = "";
    name = "";
    email = "";
    phone = "";
    dob = "";
    gender = "";
    preference = "";
    city = "";
    bio = "";
    plan = "Free";

    try {
      final docRef = _firestore.collection("users").doc(uid);
      final doc = await docRef.get();

      if (doc.exists) {
        final data = doc.data()!;

        photoUrl = (data["photoUrl"] ?? "") as String;
        name = (data["name"] ?? "") as String;
        email = (data["email"] ?? "") as String;
        phone = (data["phone"] ?? "") as String;
        gender = (data["gender"] ?? "") as String;
        preference = (data["preference"] ?? "") as String;
        city = (data["city"] ?? "") as String;
        bio = (data["bio"] ?? "") as String;
        plan = (data["plan"] ?? "Free") as String;

        // dob handling: Timestamp -> formatted string, otherwise string
        final rawDob = data["dob"];
        if (rawDob != null) {
          if (rawDob is Timestamp) {
            dob = DateFormat('dd/MMM/yyyy').format(rawDob.toDate());
          } else {
            dob = rawDob.toString();
          }
        } else {
          dob = "";
        }
      } else {
        // doc not found -> keep defaults (empty fields visible)
        // No extra action needed because defaults already set above
      }

      // small cache buster so new image shows immediately after update
      photoCacheBuster = DateTime.now().millisecondsSinceEpoch;
    } catch (e, st) {
      // Keep defaults and print error for debugging
      print("ERROR LOADING PROFILE: $e\n$st");
    }

    if (!mounted) return;
    setState(() => isLoading = false);
  }

  Widget _infoTile(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.pink,
              fontWeight: FontWeight.bold,
            )),
        const SizedBox(height: 6),
        Text(
          value.isEmpty ? "Not provided" : value,
          style: const TextStyle(fontSize: 16),
        ),
        const Divider(height: 25, thickness: 1),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFE9EE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(
            "assets/images/logo.png",
            height: 32,
          ),
        ),
        title: const Text(
          "My Profile",
          style: TextStyle(color: Colors.pink, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              try {
                await _auth.signOut();
                if (!mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              } catch (e) {
                print("Logout Error: $e");
              }
            },
            icon: const Icon(Icons.logout, color: Colors.pink),
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.pink))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // PHOTO
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: photoUrl.isNotEmpty
                        ? NetworkImage(
                            // append cache-buster to force immediate reload after upload
                            photoUrl.contains('?')
                                ? "$photoUrl&cb=$photoCacheBuster"
                                : "$photoUrl?cb=$photoCacheBuster",
                          )
                        : null,
                    child: photoUrl.isEmpty
                        ? const Icon(Icons.person, size: 70, color: Colors.grey)
                        : null,
                  ),

                  const SizedBox(height: 20),

                  // INFO LIST - shows "Not provided" when the field is empty
                  _infoTile("Name", name),
                  _infoTile("Email", email),
                  _infoTile("Phone", phone),
                  _infoTile("DOB", dob),
                  _infoTile("Gender", gender),
                  _infoTile("Preference", preference),
                  _infoTile("City", city),
                  _infoTile("Bio", bio),
                  _infoTile("Plan", plan),

                  const SizedBox(height: 30),

                  // EDIT PROFILE BUTTON (bottom) — returns and refreshes data
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const UpdateProfilePage()),
                      ).then((_) {
                        // refresh after returning from update page
                        if (mounted) _loadData();
                      });
                    },
                    child: const Text(
                      "Edit Profile",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}
