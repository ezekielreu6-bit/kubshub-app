import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import '../widgets/load.dart';

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});
  Future<void> _buy(BuildContext context, String id) async {
    try {
      final r = await ApiService.startCheckout(id);
      final url = r['url'] ?? r['checkoutUrl'] ?? r['authorization_url'];
      if (url == null) throw Exception('No checkout link returned');
      await native.invokeMethod('open', url);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorText(e))));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('KUBS Pro')),
        body: Load(
          fetch: () async => listOf(await ApiService.getPremiumPlans(), 'plans'),
          builder: (plans) => ListView(children: [
            for (final p in plans)
              ListTile(
                title: Text('${p['name'] ?? p['title'] ?? p['id']}'),
                subtitle: Text('${p['price'] ?? p['amount'] ?? ''}'),
                trailing: ElevatedButton(onPressed: () => _buy(context, idOf(p)), child: const Text('Subscribe')),
              ),
          ]),
        ),
      );
}
