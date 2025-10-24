// dans upload_results_page.dart
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UploadResultsPage extends StatefulWidget {
  const UploadResultsPage({super.key});

  @override
  State<UploadResultsPage> createState() => _UploadResultsPageState();
}

class _UploadResultsPageState extends State<UploadResultsPage> {
  // TODO: Ajoutez un contrôleur pour le donneur sélectionné
  String? _selectedDonorId;
  PlatformFile? _pickedFile;
  bool _isLoading = false;

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null) {
      setState(() {
        _pickedFile = result.files.first;
      });
    }
  }

  Future<void> _uploadFile() async {
    if (_pickedFile == null || _selectedDonorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner un donneur et un fichier.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Uploader le fichier dans Firebase Storage
      final fileBytes = _pickedFile!.bytes;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${_pickedFile!.name}';
      final storageRef = FirebaseStorage.instance.ref('results/$_selectedDonorId/$fileName');
      await storageRef.putData(fileBytes!);

      // 2. Récupérer l'URL de téléchargement
      final downloadUrl = await storageRef.getDownloadURL();

      // 3. Sauvegarder les informations dans Firestore
      await FirebaseFirestore.instance.collection('results').add({
        'donorId': _selectedDonorId,
        'fileName': _pickedFile!.name,
        'fileUrl': downloadUrl,
        'uploadedAt': Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Résultats téléchargés avec succès !')),
      );
      Navigator.pop(context); // Retour à la page précédente
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l\'upload : $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // TODO: Construisez l'interface utilisateur avec le formulaire
    // pour sélectionner le donneur et le fichier
    return Scaffold(
      appBar: AppBar(title: const Text('Upload des résultats')),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // TODO: Ajoutez ici la liste déroulante des donneurs
            // ...

            ElevatedButton(
              onPressed: _pickFile,
              child: const Text('Sélectionner un fichier'),
            ),
            if (_pickedFile != null)
              Text('Fichier sélectionné : ${_pickedFile!.name}'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _uploadFile,
              child: const Text('Envoyer les résultats'),
            ),
          ],
        ),
      ),
    );
  }
}