import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dating_app/ui/profile/profile_card.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:swipable_stack/swipable_stack.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  final controller = SwipableStackController();

  bool loading = true;

  List<Map<String, dynamic>> allProfiles = [];
  List<Map<String, dynamic>> profiles = [];

  // filters
  RangeValues ageRange = const RangeValues(18, 80);
  String genderFilter = "Any";
  String cityFilter = "";
  double distanceKm = 50;
  String preferenceFilter = "Any";
  bool verifiedOnly = false;

  bool showFilterPanel = false;
  String uid = "";

  @override
  void initState() {
    super.initState();
    final user = _auth.currentUser;
    if (user != null) uid = user.uid;
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    setState(() => loading = true);

    try {
      final snap = await _firestore.collection("users").get();
      final List<Map<String, dynamic>> temp = [];

      for (var d in snap.docs) {
        if (d.id == uid) continue;

        final data = d.data();

        temp.add({
          "uid": d.id,
          "name": data["name"] ?? "",
          "age": data["age"] is int
              ? data["age"]
              : int.tryParse(data["age"]?.toString() ?? ""),
          "city": data["city"] ?? "",
          "gender": data["gender"] ?? "",
          "preference": data["preference"] ?? "",
          "photoUrl": data["photoUrl"] ?? "",
          "verified": data["verified"] ?? false,
          "location": data["location"],
        });
      }

      allProfiles = temp;
      _applyFilters();

    } catch (e) {
      print("ERROR LOADING PROFILES: $e");
    }

    if (!mounted) return;
    setState(() => loading = false);
  }

  void _applyFilters() {
    final minAge = ageRange.start.round();
    final maxAge = ageRange.end.round();

    List<Map<String, dynamic>> filtered = allProfiles.where((p) {
      final int? age = p["age"];
      if (age != null && (age < minAge || age > maxAge)) return false;

      if (genderFilter != "Any" && p["gender"] != genderFilter) return false;

      if (cityFilter.isNotEmpty &&
          !p["city"].toString().toLowerCase().contains(cityFilter.toLowerCase())) {
        return false;
      }

      if (preferenceFilter != "Any" &&
          p["preference"] != preferenceFilter) return false;

      if (verifiedOnly && p["verified"] != true) return false;

      return true;
    }).toList();

    filtered.shuffle(Random());

    setState(() => profiles = filtered);
  }

  void _onRefresh() {
    setState(() {
      profiles.shuffle(Random());
    });
  }

  void _toggleFilters() {
    setState(() {
      showFilterPanel = !showFilterPanel;
    });
  }

  // ⭐⭐⭐ SWIPE HANDLER — RIGHT = OPEN PROFILE PAGE
  void _onSwipe(int index, SwipeDirection direction) {
    final profile = profiles[index];

    if (direction == SwipeDirection.right) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ProfileCardPage(
            userId: profile["uid"], // ⭐ PASS CORRECT USER ID
          ),
        ),
      );
    }

    if (direction == SwipeDirection.left) {
      print("NOPE => ${profile["name"]}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "Dating app",
          style: TextStyle(
            color: Color(0xFFFF4081),
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Color(0xFFFF4081)),
            onPressed: _toggleFilters,
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFFFF4081)),
            onPressed: () async {
              await _loadProfiles();
              _onRefresh();
            },
          ),
        ],
      ),

      body: Stack(
        children: [
          if (loading)
            const Center(child: CircularProgressIndicator(color: Colors.pink))
          else if (profiles.isEmpty)
            const Center(
              child: Text("No profiles available",
                  style: TextStyle(color: Colors.pinkAccent)),
            )
          else
            Center(
              child: SwipableStack(
                detectableSwipeDirections: const {
                  SwipeDirection.left,
                  SwipeDirection.right
                },
                controller: controller,
                itemCount: profiles.length,

                onSwipeCompleted: (index, direction) =>
                    _onSwipe(index, direction),  // ⭐ UPDATED

                overlayBuilder: (context, swipeProperty) {
                  final direction = swipeProperty.direction;

                  if (direction == SwipeDirection.right) {
                    return Align(
                      alignment: Alignment.topRight,
                      child: badge("LIKE", Colors.pinkAccent),
                    );
                  }

                  if (direction == SwipeDirection.left) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: badge("NOPE", Colors.grey),
                    );
                  }

                  return const SizedBox.shrink();
                },

                builder: (context, swipeProperty) {
                  return buildCard(profiles[swipeProperty.index]);
                },
              ),
            ),

          // FILTER PANEL
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            top: showFilterPanel ? 80 : -380,
            left: 16,
            right: 16,
            height: 330,
            child: Material(
              color: Colors.white,
              elevation: 10,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: _buildFilters(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- UI COMPONENTS ----------------

Widget buildCard(Map<String, dynamic> profile) {
  final imgUrl = (profile["photoUrl"] ?? "");

  return Container(
    margin: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(26),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.2),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Stack(
        children: [

          Positioned.fill(
            child: Image.network(
              imgUrl.isNotEmpty
                  ? imgUrl
                  : "https://via.placeholder.com/600x800.png?text=No+Image",
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Image.network(
                  "https://via.placeholder.com/600x800.png?text=No+Image",
                  fit: BoxFit.cover,
                );
              },
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black87, Colors.transparent],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "${profile["name"] ?? "Unknown"}"
                    "${profile["age"] != null ? ", ${profile["age"]}" : ""}",
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "${profile["city"] ?? "City"} • "
                    "${profile["gender"] ?? "Gender"}",
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget badge(String text, Color color) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 3),
        color: Colors.white.withOpacity(0.8),
      ),
      child: Text(
        text,
        style: TextStyle(
            color: color, fontSize: 22, fontWeight: FontWeight.bold),
      ),
    );
  }

  // -------------- FILTER PANEL --------------

  Widget _buildFilters() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              const Expanded(
                child: Text("Filters",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.pink),
                  onPressed: () {
                    setState(() {
                      ageRange = const RangeValues(18, 80);
                      genderFilter = "Any";
                      cityFilter = "";
                      distanceKm = 50;
                      preferenceFilter = "Any";
                      verifiedOnly = false;
                    });
                  }),
              IconButton(
                icon: const Icon(Icons.check, color: Colors.green),
                onPressed: () {
                  _applyFilters();
                  setState(() => showFilterPanel = false);
                },
              )
            ],
          ),

          // AGE SLIDER
          const SizedBox(height: 6),
          const Text("Age", style: TextStyle(fontWeight: FontWeight.bold)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Min: ${ageRange.start.round()}"),
              Text("Max: ${ageRange.end.round()}"),
            ],
          ),
          RangeSlider(
            values: ageRange,
            min: 18,
            max: 80,
            divisions: 62,
            labels: RangeLabels(
              "${ageRange.start.round()}",
              "${ageRange.end.round()}",
            ),
            onChanged: (v) => setState(() => ageRange = v),
          ),

          // GENDER FILTER
          const SizedBox(height: 6),
          const Text("Gender", style: TextStyle(fontWeight: FontWeight.bold)),
          Wrap(
            spacing: 8,
            children: [
              _chip("Any", genderFilter == "Any",
                  () => setState(() => genderFilter = "Any")),
              _chip("Male", genderFilter == "Male",
                  () => setState(() => genderFilter = "Male")),
              _chip("Female", genderFilter == "Female",
                  () => setState(() => genderFilter = "Female")),
            ],
          ),

          // CITY FILTER
          const SizedBox(height: 6),
          const Text("City", style: TextStyle(fontWeight: FontWeight.bold)),
          TextField(
            onChanged: (v) => setState(() => cityFilter = v),
            decoration: const InputDecoration(hintText: "Type city"),
          ),

          // DISTANCE FILTER
          const SizedBox(height: 6),
          const Text("Distance (KM)",
              style: TextStyle(fontWeight: FontWeight.bold)),
          Slider(
            value: distanceKm,
            min: 1,
            max: 200,
            label: "${distanceKm.round()}km",
            onChanged: (v) => setState(() => distanceKm = v),
          ),

          // PREFERENCE + VERIFIED
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Preference",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<String>(
                    value: preferenceFilter,
                    items: const [
                      DropdownMenuItem(value: "Any", child: Text("Any")),
                      DropdownMenuItem(value: "Men", child: Text("Men")),
                      DropdownMenuItem(value: "Women", child: Text("Women")),
                      DropdownMenuItem(value: "Other", child: Text("Other")),
                    ],
                    onChanged: (v) =>
                        setState(() => preferenceFilter = v ?? "Any"),
                  )
                ],
              ),
              Column(
                children: [
                  const Text("Verified",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Switch(
                    value: verifiedOnly,
                    activeColor: Colors.pink,
                    onChanged: (v) => setState(() => verifiedOnly = v),
                  ),
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.pink.shade50 : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? Colors.pink : Colors.grey),
        ),
        child: Text(label,
            style: TextStyle(
                color: selected ? Colors.pink : Colors.black87,
                fontWeight: FontWeight.w500)),
      ),
    );
  }
}
