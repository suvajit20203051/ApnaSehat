import 'package:flutter/material.dart';
import 'webview_page.dart';

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _heartbeatAnimation;

  @override
  void initState() {
    super.initState();

    // Logo heartbeat animation
    _controller = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween(begin: 0.85, end: 1.08).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    // Bottom heart pulse animation (slightly faster feel)
    _heartbeatAnimation = Tween<double>(begin: 1.0, end: 1.35).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    // Navigate after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => WebViewPage()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // ── Center section: Logo + subtitle ──
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: Image.asset(
                      "assets/logo.png",
                      width: 260,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ✅ Plain text — no animation
                  const Text(
                    "A unit of Apnasehat Services Pvt Ltd",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom heartbeat icon ──
          Padding(
            padding: const EdgeInsets.only(bottom: 48.0),
            child: Column(
              children: [
                ScaleTransition(
                  scale: _heartbeatAnimation,
                  child: const Icon(
                    Icons.favorite,
                    color: Colors.redAccent,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Your Health, Our Priority",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black45,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}