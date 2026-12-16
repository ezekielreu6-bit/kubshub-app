import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import '../services/media.dart';
import '../widgets/kubs_hub_loader.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _displayName = TextEditingController();
  final _username = TextEditingController();
  final _bio = TextEditingController();
  final _website = TextEditingController();
  final _location = TextEditingController();
  final _phone = TextEditingController();
  bool _saving = false;

  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  // Save stays off until the current values load, so blanks never overwrite them.
  Future<void> _fill() async {
    try {
      final d = await ApiService.getMe();
      final u = d['user'] ?? d;
      _displayName.text = '${u['displayName'] ?? ''}';
      _username.text = '${u['username'] ?? ''}';
      _bio.text = '${u['bio'] ?? ''}';
      _website.text = '${u['website'] ?? ''}';
      _location.text = '${u['location'] ?? ''}';
      _phone.text = '${u['phone'] ?? ''}';
      if (mounted) setState(() => _ready = true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  void dispose() {
    _displayName.dispose();
    _username.dispose();
    _bio.dispose();
    _website.dispose();
    _location.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ApiService.updateMe({
        'displayName': _displayName.text.trim(),
        'username': _username.text.trim().toLowerCase(),
        'bio': _bio.text.trim(),
        'website': _website.text.trim(),
        'location': _location.text.trim(),
        'phone': _phone.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          TextButton(
            onPressed: _saving || !_ready ? null : _save,
            child: _saving
                ? const SizedBox(width: 18, height: 18, child: KubsHubLoader(size: 18, showWordmark: false))
                : const Text('Save', style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextButton(
            onPressed: () async {
              try {
                final p = await pickFile('image/*');
                if (p == null) return;
                await ApiService.updateMe({'avatarUrl': await uploadFile(p)});
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Photo updated')));
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
              }
            },
            child: const Text('Change profile photo'),
          ),
          TextField(controller: _displayName, decoration: const InputDecoration(labelText: 'Display Name')),
          const SizedBox(height: 12),
          TextField(controller: _username, decoration: const InputDecoration(labelText: 'Username')),
          const SizedBox(height: 12),
          TextField(controller: _bio, maxLines: 3, maxLength: 150, decoration: const InputDecoration(labelText: 'Bio')),
          const SizedBox(height: 12),
          TextField(controller: _website, decoration: const InputDecoration(labelText: 'Website')),
          const SizedBox(height: 12),
          TextField(controller: _location, decoration: const InputDecoration(labelText: 'Location')),
          const SizedBox(height: 12),
          TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone')),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
