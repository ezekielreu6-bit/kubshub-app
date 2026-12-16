import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/data.dart';
import '../widgets/load.dart';
import 'view_profile_screen.dart';

class FollowingScreen extends StatelessWidget {
  final String title, uid;
  const FollowingScreen({super.key, required this.title, required this.uid});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Load(
          fetch: () async => title == 'Followers'
              ? listOf(await ApiService.getFollowers(uid), 'followers')
              : listOf(await ApiService.getFollowing(uid), 'following'),
          builder: (users) => ListView(children: [for (final u in users) userTile(context, u)]),
        ),
      );
}

Widget userTile(BuildContext context, Map u) => ListTile(
      leading: const CircleAvatar(child: Icon(Icons.person)),
      title: Text('${u['displayName'] ?? u['username'] ?? ''}'),
      subtitle: Text('@${u['username'] ?? ''}'),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ViewProfileScreen(userId: idOf(u), username: '${u['username'] ?? ''}'))),
    );
