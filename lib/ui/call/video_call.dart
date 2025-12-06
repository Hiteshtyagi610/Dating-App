import 'package:flutter/material.dart';

class VideoCallScreen extends StatelessWidget {
  final String otherUserId;

  const VideoCallScreen({super.key, required this.otherUserId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // BIG REMOTE VIDEO (dummy)
          Container(
            color: Colors.grey.shade900,
            child: const Center(
              child: Text(
                "Video Call...",
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
          ),

          // SMALL LOCAL VIDEO PREVIEW (dummy)
          Positioned(
            right: 16,
            top: 40,
            child: Container(
              height: 130,
              width: 90,
              decoration: BoxDecoration(
                color: Colors.grey.shade700,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.videocam, color: Colors.white),
            ),
          ),

          // END CALL BUTTON
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: InkWell(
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
            ),
          )
        ],
      ),
    );
  }
}
