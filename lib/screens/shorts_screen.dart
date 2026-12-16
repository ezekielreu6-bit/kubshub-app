import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ShortsScreen extends StatefulWidget {
  final String? initialId;
  const ShortsScreen({super.key, this.initialId});

  @override
  State<ShortsScreen> createState() => _ShortsScreenState();
}

class _ShortsScreenState extends State<ShortsScreen> {
  bool _playing = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => setState(() => _playing = !_playing),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Center(
              child: Icon(
                _playing ? Icons.pause_circle_filled : Icons.play_circle_fill,
                size: 72,
                color: Colors.white54,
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
            Positioned(
              left: 16,
              bottom: 40,
              child: Text(
                'Video ${widget.initialId ?? ''}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
