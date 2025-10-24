import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class BloodBagFormPage extends StatefulWidget {
  // L'ID du document est un paramètre optionnel pour la modification
  final String? bagId;

  const BloodBagFormPage({super.key, this.bagId});

  @override
  State<BloodBagFormPage> createState() => _BloodBagFormPageState();
}

class _BloodBagFormPageState extends State<BloodBagFormPage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedBloodGroup;
  String? _selectedStatus;
  DateTime? _selectedExpirationDate;
  final _quantityController = TextEditingController();

  final List<String> _bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'
  ];
  final List<String> _statuses = ['Disponible', 'Utilisée', 'Expirée'];

  @override
  void initState() {
    super.initState();
    if (widget.bagId != null) {
      _loadBagData();
    }
  }

  Future<void> _loadBagData() async {
    final doc = await FirebaseFirestore.instance
        .collection('poches_de_sang')
        .doc(widget.bagId)
        .get();

    final data = doc.data() as Map<String, dynamic>;
    setState(() {
      _selectedBloodGroup = data['groupeSanguin'];
      _selectedStatus = data['statut'];
      _quantityController.text = data['quantite'].toString();
      final Timestamp expirationTimestamp = data['dateExpiration'];
      _selectedExpirationDate = expirationTimestamp.toDate();
    });
  }

  Future<void> _selectExpirationDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedExpirationDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(DateTime.now().year + 5),
    );
    if (picked != null) {
      setState(() {
        _selectedExpirationDate = picked;
      });
    }
  }

  Future<void> _saveBag() async {
    if (_formKey.currentState!.validate() && _selectedExpirationDate != null) {
      try {
        final bagData = {
          'groupeSanguin': _selectedBloodGroup,
          'statut': _selectedStatus,
          'quantite': int.tryParse(_quantityController.text) ?? 0,
          'dateExpiration': Timestamp.fromDate(_selectedExpirationDate!),
          'updatedAt': FieldValue.serverTimestamp(),
        };

        if (widget.bagId == null) {
          // Ajout d'une nouvelle poche
          await FirebaseFirestore.instance.collection('poches_de_sang').add(bagData);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Poche de sang ajoutée avec succès!')),
          );
        } else {
          // Modification d'une poche existante
          await FirebaseFirestore.instance
              .collection('poches_de_sang')
              .doc(widget.bagId)
              .update(bagData);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Poche de sang mise à jour avec succès!')),
          );
        }

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la sauvegarde: $e'),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs requis')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.bagId == null ? 'Ajouter une Poche de Sang' : 'Modifier la Poche de Sang',
        ),
        backgroundColor: Colors.red,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                value: _selectedBloodGroup,
                decoration: const InputDecoration(labelText: 'Groupe Sanguin'),
                items: _bloodGroups.map((String group) {
                  return DropdownMenuItem<String>(
                    value: group,
                    child: Text(group),
                  );
                }).toList(),
                onChanged: (newValue) {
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
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(labelText: 'Statut'),
                items: _statuses.map((String status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedStatus = newValue;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Veuillez sélectionner un statut';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(labelText: 'Quantité (ml)'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty || int.tryParse(value) == null) {
                    return 'Veuillez entrer une quantité valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(
                  _selectedExpirationDate == null
                      ? 'Sélectionnez la date d\'expiration'
                      : 'Date d\'expiration : ${_selectedExpirationDate!.day}/${_selectedExpirationDate!.month}/${_selectedExpirationDate!.year}',
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selectExpirationDate(context),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveBag,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  widget.bagId == null ? 'Ajouter la poche' : 'Sauvegarder les modifications',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}