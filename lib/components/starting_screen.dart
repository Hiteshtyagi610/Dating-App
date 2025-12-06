import 'dart:math';
import 'package:dating_app/auth/login_page.dart';
import 'package:dating_app/components/nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';


class StartingScreen extends StatefulWidget {
  const StartingScreen({super.key});

  @override
  State<StartingScreen> createState() => _StartingScreenState();
}

class _StartingScreenState extends State<StartingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;
  List<Particle> particles = [];
  final Random random = Random();

  @override
  void initState() {
    super.initState();

    /// Create particles (hearts + butterflies)
    generateParticles();

    /// Master fast animation controller
    controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();

    /// Navigate after animation → Check login status
    Future.delayed(const Duration(seconds: 4), checkLoginStatus);
  }

  /// 🔥 CHECK IF USER IS LOGGED IN
  void checkLoginStatus() {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      /// User already logged in → Go to Home/NavBar
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => NavBar()),
      );
    } else {
      /// No user logged in → Go to Login Page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  void generateParticles() {
    for (int i = 0; i < 30; i++) {
      particles.add(
        Particle(
          type: i % 2 == 0 ? ParticleType.heart : ParticleType.butterfly,
          startX: random.nextDouble(),
          size: random.nextDouble() * 20 + 10,
          speed: random.nextDouble() * 0.6 + 0.4,
          curveStrength: random.nextDouble() * 80,
          curveOffset: random.nextDouble() * 2 * pi,
        ),
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: controller,
        builder: (_, __) {
          return Stack(
            children: [
              /// PARTICLES
              ...particles.map((p) {
                double t = controller.value * p.speed;

                double y = size.height - (t * size.height * 1.5);
                if (y < -50) y += size.height;

                double x = (p.startX * size.width) +
                    sin(t * 10 + p.curveOffset) * p.curveStrength;

                return Positioned(
                  left: x,
                  top: y,
                  child: p.type == ParticleType.heart
                      ? Icon(
                          Icons.favorite,
                          size: p.size,
                          color: const Color(0xFFFF4181),
                        )
                      : Image.asset(
                          "assets/images/butterfly.png",
                          height: p.size,
                        ),
                );
              }),

              /// CENTER LOGO
              Center(
                child: Image.asset(
                  "assets/images/logo.png",
                  height: 170,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// TYPE OF PARTICLE
enum ParticleType { heart, butterfly }

/// PARTICLE MODEL
class Particle {
  final ParticleType type;
  final double startX;
  final double size;
  final double speed;
  final double curveStrength;
  final double curveOffset;

  Particle({
    required this.type,
    required this.startX,
    required this.size,
    required this.speed,
    required this.curveStrength,
    required this.curveOffset,
  });
}
