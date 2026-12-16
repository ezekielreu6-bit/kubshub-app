import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import '../widgets/load.dart';

class StoryViewerScreen extends StatelessWidget {
  const StoryViewerScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Stories')),
        body: Load(
          fetch: () async => listOf(await ApiService.getStories(), 'stories'),
          builder: (stories) => PageView(children: [
            for (final s in stories)
              Column(children: [
                Text('@${s['username'] ?? ''}'),
                Expanded(child: Image.network('${s['mediaUrl'] ?? s['imageUrl'] ?? ''}', errorBuilder: (_, __, ___) => const Icon(Icons.broken_image))),
                Text('${s['caption'] ?? ''}'),
              ]),
          ]),
        ),
      );
}
