import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import '../widgets/load.dart';
import 'following_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _S();
}

class _S extends State<SearchScreen> {
  String q = '';
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: TextField(autofocus: true, decoration: const InputDecoration(hintText: 'Search users'), onSubmitted: (v) => setState(() => q = v.trim()))),
        body: q.isEmpty
            ? const SizedBox()
            : Load(
                key: ValueKey(q),
                fetch: () async => listOf(await ApiService.search(q: q, type: 'users'), 'results'),
                builder: (users) => ListView(children: [for (final u in users) userTile(context, u)]),
              ),
      );
}
