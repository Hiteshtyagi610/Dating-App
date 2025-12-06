import 'package:flutter/material.dart';

class AudioCallScreen extends StatelessWidget {
  final String otherUserId;

  const AudioCallScreen({super.key, required this.otherUserId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person, size: 120, color: Colors.white70),

            const SizedBox(height: 20),

            const Text("Audio Calling...",
                style: TextStyle(color: Colors.white, fontSize: 22)),

            const SizedBox(height: 40),

            // END CALL BUTTON
            InkWell(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.call_end, color: Colors.white, size: 35),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
