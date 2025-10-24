// features/users/ui/profile_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';


class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? _user;
  final TextEditingController _nameController = TextEditingController();
  File? _imageFile;
  String? _photoUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _user = FirebaseAuth.instance.currentUser;
    _nameController.text = _user?.displayName ?? '';
    _photoUrl = _user?.photoURL;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  Future<void> _uploadImage() async {
    if (_imageFile == null || _user == null) return;

    setState(() => _isLoading = true);

    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_pictures')
          .child('${_user!.uid}.jpg');

      final uploadTask = await ref.putFile(_imageFile!);
      final url = await ref.getDownloadURL();

      // Mettre à jour Firebase Auth
      await _user!.updatePhotoURL(url);
      await FirebaseAuth.instance.currentUser?.reload();
      _photoUrl = FirebaseAuth.instance.currentUser?.photoURL;

      // Optionnel : sauvegarder aussi dans Firestore (collection "users")
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_user!.uid)
          .set({'photoURL': url}, SetOptions(merge: true));

      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo mise à jour avec succès !')),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors de l'upload : $e")),
      );
    }
  }

  Future<void> _updateProfile() async {
    if (_user == null) return;

    setState(() => _isLoading = true);

    try {
      final newName = _nameController.text.trim();
      if (newName.isNotEmpty) {
        await _user!.updateDisplayName(newName);
      }
      await FirebaseAuth.instance.currentUser?.reload();
      final refreshed = FirebaseAuth.instance.currentUser;
      // Optionnel : sauvegarder aussi dans Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_user!.uid)
          .set({'displayName': refreshed?.displayName ?? ''}, SetOptions(merge: true));

      setState(() {
        _isLoading = false;
        _nameController.text = refreshed?.displayName ?? '';
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil mis à jour avec succès !')),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur lors de la mise à jour : $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageProvider = _imageFile != null
        ? FileImage(_imageFile!)
        : (_photoUrl != null
        ? NetworkImage(_photoUrl!)
        : const AssetImage('assets/default_avatar.png')) as ImageProvider;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon Profil')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundImage: imageProvider,
                ),
                FloatingActionButton(
                  mini: true,
                  backgroundColor: Colors.red.shade800,
                  onPressed: _pickImage,
                  child: const Icon(Icons.camera_alt),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nom',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Text(_user?.email ?? 'Email non disponible'),
            const Spacer(),
            if (_isLoading) const CircularProgressIndicator(),
            if (!_isLoading) ...[
              ElevatedButton.icon(
                onPressed: _imageFile != null ? _uploadImage : null,
                icon: const Icon(Icons.upload),
                label: const Text('Mettre à jour la photo'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade800),
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: _updateProfile,
                icon: const Icon(Icons.save),
                label: const Text('Sauvegarder le profil'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade800),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
