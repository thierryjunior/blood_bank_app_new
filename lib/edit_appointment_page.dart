import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditAppointmentPage extends StatefulWidget {
  final Map<String, dynamic> appointmentData;
  final String appointmentId;

  const EditAppointmentPage({
    super.key,
    required this.appointmentData,
    required this.appointmentId,
  });

  @override
  _EditAppointmentPageState createState() => _EditAppointmentPageState();
}

class _EditAppointmentPageState extends State<EditAppointmentPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _donneurIdController;
  late TextEditingController _lieuCollecteController;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing data
    _donneurIdController =
        TextEditingController(text: widget.appointmentData['donneurId']);
    _lieuCollecteController =
        TextEditingController(text: widget.appointmentData['lieuCollecte']);

    // Initialize date and time
    final appointmentDateTime =
    (widget.appointmentData['appointmentDateTime'] as Timestamp).toDate();
    _selectedDate =
        DateTime(appointmentDateTime.year, appointmentDateTime.month, appointmentDateTime.day);
    _selectedTime =
        TimeOfDay.fromDateTime(appointmentDateTime);
  }

  Future<void> _updateAppointment() async {
    if (!_formKey.currentState!.validate()) return;

    // Combine date and time
    final updatedDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    await FirebaseFirestore.instance
        .collection('appointments')
        .doc(widget.appointmentId)
        .update({
      'donneurId': _donneurIdController.text,
      'lieuCollecte': _lieuCollecteController.text,
      'appointmentDateTime': updatedDateTime,
    });

    // Confirmation message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Rendez-vous mis à jour avec succès!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade50, // Fond rouge
      appBar: AppBar(
        title: const Text('Modifier le rendez-vous'),
        backgroundColor: Colors.red,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _donneurIdController,
                decoration: const InputDecoration(labelText: 'ID du donneur'),
                validator: (value) =>
                value == null || value.isEmpty ? 'Entrez un ID de donneur' : null,
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _lieuCollecteController,
                decoration: const InputDecoration(labelText: 'Lieu de la collecte'),
                validator: (value) =>
                value == null || value.isEmpty ? 'Entrez un lieu de collecte' : null,
              ),
              const SizedBox(height: 16.0),
              Row(
                children: [
                  Expanded(
                    child: Text('Date: ${_selectedDate.toLocal().toString().split(' ')[0]}'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(context),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: Text('Heure: ${_selectedTime.format(context)}'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.access_time),
                    onPressed: () => _selectTime(context),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: _updateAppointment,
                child: const Text('Mettre à jour le rendez-vous'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
