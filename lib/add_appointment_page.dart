import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AddAppointmentPage extends StatefulWidget {
  const AddAppointmentPage({super.key});

  @override
  State<AddAppointmentPage> createState() => _AddAppointmentPageState();
}

class _AddAppointmentPageState extends State<AddAppointmentPage> {
  final _formKey = GlobalKey<FormState>();
  final _donneurIdController = TextEditingController();
  final _lieuCollecteController = TextEditingController();
  final _dateController = TextEditingController(); // Nouveau contrôleur
  final _timeController = TextEditingController(); // Nouveau contrôleur

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void dispose() {
    _donneurIdController.dispose();
    _lieuCollecteController.dispose();
    _dateController.dispose(); // Libérer le contrôleur
    _timeController.dispose(); // Libérer le contrôleur
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
        _dateController.text = DateFormat('dd/MM/yyyy').format(_selectedDate!); // Mettre à jour le contrôleur
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (pickedTime != null && pickedTime != _selectedTime) {
      setState(() {
        _selectedTime = pickedTime;
        _timeController.text = _selectedTime!.format(context); // Mettre à jour le contrôleur
      });
    }
  }

  Future<void> _addAppointment() async {
    if (_formKey.currentState!.validate()) {
      // Validation du formulaire
      if (_selectedDate == null || _selectedTime == null) {
        // Affiche un message d'erreur si la date ou l'heure ne sont pas sélectionnées
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez sélectionner une date et une heure')),
        );
        return;
      }

      // Combine la date et l'heure sélectionnées
      final appointmentDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        _selectedTime!.hour,
        _selectedTime!.minute,
      );

      try {
        await FirebaseFirestore.instance.collection('appointments').add({
          'donneurId': _donneurIdController.text.trim(),
          'lieuCollecte': _lieuCollecteController.text.trim(),
          'appointmentDateTime': appointmentDateTime,
          'status': 'upcoming',
        });
        // Affiche un message de succès
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rendez-vous ajouté avec succès!')),
        );
        // Retourne à la page précédente
        Navigator.pop(context);
      } catch (e) {
        // Affiche un message d'erreur en cas de problème
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Une erreur est survenue lors de l\'ajout du rendez-vous: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter un Rendez-vous'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _donneurIdController,
                decoration: const InputDecoration(
                  labelText: 'ID du donneur',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer l\'ID du donneur';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lieuCollecteController,
                decoration: const InputDecoration(
                  labelText: 'Lieu de la collecte',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Veuillez entrer le lieu de la collecte';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _selectDate(context),
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: _dateController, // Utilisez le contrôleur
                    decoration: const InputDecoration(
                      labelText: 'Sélectionnez une date',
                      suffixIcon: Icon(Icons.calendar_today),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (_selectedDate == null) {
                        return 'Veuillez sélectionner une date';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _selectTime(context),
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: _timeController, // Utilisez le contrôleur
                    decoration: const InputDecoration(
                      labelText: 'Sélectionnez une heure',
                      suffixIcon: Icon(Icons.access_time),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (_selectedTime == null) {
                        return 'Veuillez sélectionner une heure';
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _addAppointment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Ajouter le rendez-vous',
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
