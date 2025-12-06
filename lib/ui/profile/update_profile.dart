// update_profile_page.dart

import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class UpdateProfilePage extends StatefulWidget {
  const UpdateProfilePage({super.key});

  @override
  State<UpdateProfilePage> createState() => _UpdateProfilePageState();
}

class _UpdateProfilePageState extends State<UpdateProfilePage> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController dobCtrl = TextEditingController();
  final TextEditingController genderCtrl = TextEditingController();
  final TextEditingController preferenceCtrl = TextEditingController();
  final TextEditingController cityCtrl = TextEditingController();
  final TextEditingController bioCtrl = TextEditingController();

  String uid = "";
  String photoUrl = "";
  String plan = "Free";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    uid = _auth.currentUser!.uid;
    _loadOld();
  }

  // ------------------------ LOAD DATA ------------------------
  Future<void> _loadOld() async {
    try {
      final doc = await _firestore.collection("users").doc(uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        nameCtrl.text = data["name"] ?? "";
        emailCtrl.text = data["email"] ?? "";
        phoneCtrl.text = data["phone"] ?? "";
        genderCtrl.text = data["gender"] ?? "";
        preferenceCtrl.text = data["preference"] ?? "";
        cityCtrl.text = data["city"] ?? "";
        bioCtrl.text = data["bio"] ?? "";
        photoUrl = data["photoUrl"] ?? "";
        plan = data["plan"] ?? "Free";

        if (data["dob"] != null) {
          if (data["dob"] is Timestamp) {
            dobCtrl.text =
                DateFormat('dd/MMM/yyyy').format((data["dob"] as Timestamp).toDate());
          } else {
            dobCtrl.text = data["dob"];
          }
        }
      }
    } catch (e) {
      print("ERR loading: $e");
    }

    setState(() => isLoading = false);
  }

  // ------------------------ UPLOAD PHOTO ------------------------
  Future<void> _uploadPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );

      if (picked == null) return;

      File imageFile = File(picked.path);

      final ref = FirebaseStorage.instance
          .ref()
          .child("profile_photos")
          .child("$uid.jpg");

      await ref.putFile(imageFile, SettableMetadata(contentType: "image/jpeg"));

      String url = await ref.getDownloadURL();

      await _firestore.collection("users").doc(uid).set({
        "photoUrl": url
      }, SetOptions(merge: true));

      setState(() => photoUrl = url);

      print("PHOTO UPLOADED SUCCESS: $url");
    } catch (e) {
      print("PHOTO UPLOAD ERROR: $e");
    }
  }

  // ------------------------ SAVE PROFILE ------------------------
  Future<void> _save() async {
    try {
      final data = {
        "name": nameCtrl.text.trim(),
        "email": emailCtrl.text.trim(),
        "phone": phoneCtrl.text.trim(),
        "gender": genderCtrl.text.trim(),
        "preference": preferenceCtrl.text.trim(),
        "city": cityCtrl.text.trim(),
        "bio": bioCtrl.text.trim(),
        "plan": plan,
        "updatedAt": FieldValue.serverTimestamp(),
      };

      if (photoUrl.isNotEmpty) {
        data["photoUrl"] = photoUrl;
      }

      if (dobCtrl.text.isNotEmpty) {
        try {
          final parsed = DateFormat('dd/MMM/yyyy').parse(dobCtrl.text);
          data["dob"] = Timestamp.fromDate(parsed);
        } catch (_) {
          data["dob"] = dobCtrl.text;
        }
      }

      await _firestore.collection("users").doc(uid).set(
            data,
            SetOptions(merge: true),
          );

      Navigator.pop(context);
    } catch (e) {
      print("SAVE ERROR: $e");
    }
  }

  // ------------------------ FIELD WIDGET ------------------------
  Widget _field(String label, TextEditingController ctrl,
      {bool readOnly = false, VoidCallback? onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 15, color: Colors.pink, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          readOnly: readOnly,
          onTap: onTap,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  // ------------------------ UI ------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFE9EE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title:
            const Text("Edit Profile", style: TextStyle(color: Colors.pink)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.pink))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundImage:
                            photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                        child: photoUrl.isEmpty
                            ? const Icon(Icons.person,
                                size: 70, color: Colors.grey)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _uploadPhoto,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                                color: Colors.pink, shape: BoxShape.circle),
                            child: const Icon(Icons.camera_alt,
                                color: Colors.white),
                          ),
                        ),
                      )
                    ],
                  ),

                  const SizedBox(height: 25),

                  _field("Name", nameCtrl),
                  _field("Email", emailCtrl),
                  _field("Phone", phoneCtrl),
                  _field("DOB", dobCtrl,
                      readOnly: true,
                      onTap: () async {
                        DateTime? d = await showDatePicker(
                          context: context,
                          firstDate: DateTime(1950),
                          lastDate: DateTime.now(),
                          initialDate: DateTime.now(),
                        );
                        if (d != null) {
                          dobCtrl.text =
                              DateFormat('dd/MMM/yyyy').format(d);
                        }
                      }),
                  _field("Gender", genderCtrl),
                  _field("Preference", preferenceCtrl),
                  _field("City", cityCtrl),
                  _field("Bio", bioCtrl),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 50, vertical: 14)),
                    child: const Text("Save Profile",
                        style: TextStyle(color: Colors.white, fontSize: 18)),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}
