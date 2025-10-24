import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserFormPage extends StatefulWidget {
  final String? userId;

  const UserFormPage({super.key, this.userId});

  @override
  _UserFormPageState createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey = GlobalKey<FormState>();
  String? _displayName;
  String? _selectedRole;
  String? _selectedBloodGroup;
  bool _isLoading = false;

  final List<String> _roles = ['admin', 'donneur', 'demandeur'];
  final List<String> _bloodGroups = [
    'Non spécifié', // Ajout de "Non spécifié" à la liste
    'O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.userId != null) {
      _loadUserData();
    }
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .get();

      if (doc.exists && doc.data() != null) {
        final data = doc.data()!;
        setState(() {
          _displayName = data['displayName'] as String? ?? '';
          _selectedRole = data['role'] as String? ?? 'donneur';
          _selectedBloodGroup = data['groupeSanguin'] as String? ?? 'Non spécifié';
        });
      }
    } catch (e) {
      print('Erreur lors du chargement des données de l\'utilisateur : $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveUser() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() {
        _isLoading = true;
      });

      final data = {
        'displayName': _displayName,
        'role': _selectedRole,
        'groupeSanguin': _selectedBloodGroup,
      };

      try {
        if (widget.userId != null) {
          // Mise à jour de l'utilisateur existant
          await FirebaseFirestore.instance
              .collection('users')
              .doc(widget.userId)
              .update(data);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Utilisateur mis à jour avec succès!')),
          );
        } else {
          // Ajout d'un nouvel utilisateur (logique de création de compte)
          await FirebaseFirestore.instance.collection('users').add(data);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Utilisateur ajouté avec succès!')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.userId == null ? 'Ajouter un utilisateur' : 'Modifier un utilisateur'),
        backgroundColor: Colors.red,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _displayName,
                decoration: const InputDecoration(labelText: 'Nom d\'affichage'),
                onSaved: (value) {
                  _displayName = value;
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer un nom';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedRole,
                decoration: const InputDecoration(labelText: 'Rôle'),
                items: _roles.map((String role) {
                  return DropdownMenuItem<String>(
                    value: role,
                    child: Text(role),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedRole = newValue;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Veuillez sélectionner un rôle';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedBloodGroup,
                decoration: const InputDecoration(labelText: 'Groupe sanguin'),
                items: _bloodGroups.map((String bloodGroup) {
                  return DropdownMenuItem<String>(
                    value: bloodGroup,
                    child: Text(bloodGroup),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedBloodGroup = newValue;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Veuillez sélectionner un groupe sanguin';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _saveUser,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                ),
                child: Text(
                  widget.userId == null ? 'Ajouter l\'utilisateur' : 'Enregistrer les modifications',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
