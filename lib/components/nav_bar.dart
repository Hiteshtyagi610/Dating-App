import 'package:dating_app/ui/home/home_page.dart';
import 'package:dating_app/ui/messages/messages.dart';
import 'package:dating_app/ui/profile/profile_page.dart';
import 'package:dating_app/ui/reels/reels.dart';
import 'package:flutter/material.dart';


class NavBar extends StatefulWidget {
  const NavBar({super.key});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  int _currentIndex = 0;

  final List<Widget> pages = const [
    HomePage(),
    Reels(),
    Messages(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: pages[_currentIndex],

      bottomNavigationBar: SafeArea(
        child: Container(
          height: 65,
          decoration: const BoxDecoration(
            color: Color(0xFFFF4081), // 🎯 EXACT PINK NAVBAR
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, -2),
              ),
            ],
          ),

          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              navItem(Icons.home_filled, "Home", 0),
              navItem(Icons.movie_filter_outlined, "Reels", 1),
              navItem(Icons.chat_bubble_outline, "Chat", 2),
              navItem(Icons.person_outline, "Profile", 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget navItem(IconData icon, String label, int index) {
    bool isActive = _currentIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 26,
            color: isActive ? Colors.white : Colors.grey[600], // ✔ EXACT STYLE
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isActive ? Colors.white : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
