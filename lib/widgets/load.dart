import 'package:flutter/material.dart';
import '../services/data.dart';

/// Loading, error and empty states for one request.
class Load extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> Function() fetch;
  final Widget Function(List<Map<String, dynamic>>) builder;
  const Load({super.key, required this.fetch, required this.builder});
  @override
  State<Load> createState() => _LoadState();
}

class _LoadState extends State<Load> {
  late Future<List<Map<String, dynamic>>> f = widget.fetch();
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Map<String, dynamic>>>(
        future: f,
        builder: (_, s) {
          if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (s.hasError) {
            return Center(child: TextButton(onPressed: () => setState(() { f = widget.fetch(); }), child: Text('${errorText(s.error!)}. Retry')));
          }
          if (s.data!.isEmpty) return const Center(child: Text('Nothing here yet'));
          return widget.builder(s.data!);
        },
      );
}
