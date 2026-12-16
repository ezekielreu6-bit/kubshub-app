import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import '../widgets/load.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Shop')),
        body: Load(
          fetch: () async => listOf(await ApiService.getShopProducts(), 'products'),
          builder: (items) => ListView(children: [
            for (final p in items)
              ListTile(
                leading: p['imageUrl'] == null ? const Icon(Icons.shopping_bag) : Image.network('${p['imageUrl']}', width: 56, fit: BoxFit.cover),
                title: Text('${p['name'] ?? p['title'] ?? ''}'),
                subtitle: Text('${p['description'] ?? ''}', maxLines: 2),
                trailing: Text('${p['price'] ?? ''}'),
              ),
          ]),
        ),
      );
}
