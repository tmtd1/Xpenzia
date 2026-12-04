import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/profile_preferences.dart';
import '../services/profile_image_service.dart';

class ProfileSettingsScreen extends StatefulWidget {
  final String username;
  final int avatar;
  final File? photo;
  const ProfileSettingsScreen({super.key, required this.username, required this.avatar, this.photo});
  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}
class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  late final TextEditingController _name = TextEditingController(text: widget.username);
  late int _avatar = widget.avatar;
  final String? _uid = FirebaseAuth.instance.currentUser?.uid;
  ThemeMode _mode = ProfilePreferences.theme.value;
  bool _saving = false;
  bool _picking = false;
  bool _removePhoto = false;
  XFile? _selectedPhoto;
  bool get _busy => _saving || _picking;
  File? get _preview => _selectedPhoto != null ? File(_selectedPhoto!.path) : (_removePhoto ? null : widget.photo);

  @override
  void dispose() { _name.dispose(); super.dispose(); }

  Future<void> _pick(ImageSource source) async {
    if (_busy) return;
    setState(() => _picking = true);
    try {
      final photo = await ProfileImageService.pick(source);
      if (mounted && photo != null) setState(() { _selectedPhoto = photo; _removePhoto = false; });
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to open photo picker. Check permissions.')));
    } finally { if (mounted) setState(() => _picking = false); }
  }

  Future<void> _save() async {
    if (_busy) return;
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your name.')));
      return;
    }
    setState(() => _saving = true);
    try {
      final uid = _uid;
      if (uid == null || FirebaseAuth.instance.currentUser?.uid != uid) throw StateError('Account changed');
      await ProfilePreferences.save(_name.text.trim(), _avatar, _mode);
      if (FirebaseAuth.instance.currentUser?.uid != uid) throw StateError('Account changed');
      if (_selectedPhoto != null) {
        await ProfileImageService.save(uid, _selectedPhoto!);
      } else if (_removePhoto) {
        await ProfileImageService.remove(uid);
      } else {
        ProfileImageService.changes.value++;
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to save all settings. Try again.')));
    } finally { if (mounted) setState(() => _saving = false); }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Center(child: ClipOval(child: _preview != null
          ? Image.file(_preview!, width: 100, height: 100, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 48)))
          : CircleAvatar(radius: 50, backgroundImage: _avatar == -1 ? const AssetImage('assets/images/user.jpg') : null, child: _avatar >= 0 ? Icon(ProfilePreferences.avatars[_avatar], size: 48) : null))),
        const SizedBox(height: 12),
        Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
          OutlinedButton.icon(onPressed: _busy ? null : () => _pick(ImageSource.gallery), icon: const Icon(Icons.photo_library), label: const Text('Gallery')),
          OutlinedButton.icon(onPressed: _busy ? null : () => _pick(ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text('Camera')),
          if (_preview != null) TextButton.icon(onPressed: _busy ? null : () => setState(() { _selectedPhoto = null; _removePhoto = true; }), icon: const Icon(Icons.delete_outline), label: const Text('Remove photo')),
        ]),
        const SizedBox(height: 8),
        const Center(child: Text('Your photo is stored on this device only.')),
        const SizedBox(height: 24),
        TextField(controller: _name, enabled: !_busy, decoration: const InputDecoration(labelText: 'Display name', border: OutlineInputBorder())),
        const SizedBox(height: 24), const Text('Choose avatar'),
        Wrap(spacing: 8, children: [for (int i = -1; i < ProfilePreferences.avatars.length; i++)
          ChoiceChip(label: i == -1 ? const CircleAvatar(backgroundImage: AssetImage('assets/images/user.jpg'), radius: 16) : Icon(ProfilePreferences.avatars[i]), selected: _preview == null && _avatar == i, onSelected: _busy ? null : (_) => setState(() { _avatar = i; _selectedPhoto = null; _removePhoto = true; }))]),
        const SizedBox(height: 24), const Text('Theme'),
        for (final mode in ThemeMode.values) RadioListTile<ThemeMode>(title: Text(mode.name), value: mode, groupValue: _mode, onChanged: _busy ? null : (value) => setState(() => _mode = value!)),
        const SizedBox(height: 24), FilledButton(onPressed: _busy ? null : _save, child: Text(_saving ? 'Saving...' : 'Save changes')),
      ]),
    ),
  );
}
