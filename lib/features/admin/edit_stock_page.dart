import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class EditStockPage extends StatefulWidget {
  final Map<String, dynamic> stockData;
  final String stockId;

  const EditStockPage({
    super.key,
    required this.stockData,
    required this.stockId,
  });

  @override
  _EditStockPageState createState() => _EditStockPageState();
}

class _EditStockPageState extends State<EditStockPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _stockIdController;
  late TextEditingController _bloodGroupController;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing data
    _stockIdController =
        TextEditingController(text: widget.stockData['stockId']);
    _bloodGroupController =
        TextEditingController(text: widget.stockData['bloodGroup']);

    // Initialize date
    _selectedDate =
        (widget.stockData['expireDate'] as Timestamp).toDate();
  }

  Future<void> _updateStock() async {
    if (!_formKey.currentState!.validate()) return;

    // Combine date and time
    final updatedDate = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );

    await FirebaseFirestore.instance
        .collection('stocks')
        .doc(widget.stockId)
        .update({
      'stockId': _stockIdController.text,
      'bloodGroup': _bloodGroupController.text,
      'expireDate': updatedDate,
    });

    // Confirmation message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Stock mis à jour avec succès!'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade50,
      appBar: AppBar(
        title: const Text('Modifier le stock'),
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
                controller: _stockIdController,
                decoration: const InputDecoration(labelText: 'ID du stock'),
                validator: (value) =>
                value == null || value.isEmpty ? 'Entrez un ID de stock' : null,
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _bloodGroupController,
                decoration: const InputDecoration(labelText: 'Groupe sanguin'),
                validator: (value) =>
                value == null || value.isEmpty ? 'Entrez un groupe sanguin' : null,
              ),
              const SizedBox(height: 16.0),
              Row(
                children: [
                  Expanded(
                    child: Text('Date d\'expiration: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(context),
                  ),
                ],
              ),
              const SizedBox(height: 16.0),
              ElevatedButton(
                onPressed: _updateStock,
                child: const Text('Mettre à jour le stock'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// TODO Implement this library.