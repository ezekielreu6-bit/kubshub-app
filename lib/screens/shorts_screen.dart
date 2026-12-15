import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ShortsScreen extends StatelessWidget {
  const ShortsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        scrollDirection: Axis.vertical,
        itemCount: 5,
        itemBuilder: (context, i) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Container(
                color: AppTheme.surfaceLight,
                child: const Center(child: Icon(Icons.play_circle_fill, size: 72, color: Colors.white54)),
              ),
              Positioned(
                left: 16,
                bottom: 80,
                right: 80,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('@user${i + 1}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 6),
                    const Text('Short caption goes here', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
              Positioned(
                right: 12,
                bottom: 100,
                child: Column(
                  children: const [
                    Icon(Icons.favorite, color: Colors.white, size: 32),
                    SizedBox(height: 16),
                    Icon(Icons.chat_bubble, color: Colors.white, size: 30),
                    SizedBox(height: 16),
                    Icon(Icons.share, color: Colors.white, size: 28),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
