import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ReelService {
  final picker = ImagePicker();

  Future<void> pickAndUploadReel() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw "User Not Logged In";
    }

    final pickedVideo = await picker.pickVideo(source: ImageSource.gallery);

    if (pickedVideo == null) return;

    File file = File(pickedVideo.path);

    String fileName = "reels/${user.uid}/${DateTime.now().millisecondsSinceEpoch}.mp4";

    // Upload Video to Firebase Storage
    final storageRef = FirebaseStorage.instance.ref().child(fileName);
    await storageRef.putFile(file);

    String videoUrl = await storageRef.getDownloadURL();

    // Save reel metadata to Firestore
    await FirebaseFirestore.instance.collection("reels").add({
      "uid": user.uid,
      "username": user.email ?? "User",
      "videoUrl": videoUrl,
      "caption": "My new reel",
      "tags": ["fun"],
      "likes": 0,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }
}
