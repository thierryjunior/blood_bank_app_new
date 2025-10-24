import 'package:flutter/material.dart';
import 'package:blood_bank_app/features/donors/data/request_model.dart';
import 'package:blood_bank_app/features/donors/data/request_service.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class EditRequestPage extends StatefulWidget {
  final Request request; // La demande existante à modifier
  const EditRequestPage({super.key, required this.request});

  @override
  State<EditRequestPage> createState() => _EditRequestPageState();
}

class _EditRequestPageState extends State<EditRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _requestService = RequestService();

  late TextEditingController _messageController;
  late TextEditingController _plannedDateController;

  RequestType _requestType = RequestType.urgent;
  String? _selectedRegion;
  String? _selectedVille;

  final List<String> _regions = [
    'Boucle du Mouhoun',
    'Cascades',
    'Centre',
    'Centre-Est',
    'Centre-Nord',
    'Centre-Ouest',
    'Centre-Sud',
    'Est',
    'Hauts-Bassins',
    'Nord',
    'Plateau-Central',
    'Sahel',
    'Sud-Ouest'
  ];

  @override
  void initState() {
    super.initState();
    // Initialiser les contrôleurs et les variables avec les données existantes de la demande
    // Utilisez ?? '' pour gérer les valeurs nulles et éviter les erreurs d'initialisation
    _messageController = TextEditingController(text: widget.request.message);
    _plannedDateController =
        TextEditingController(text: widget.request.plannedDate ?? '');

    _requestType = widget.request.type;
    _selectedRegion = widget.request.region;
    _selectedVille = widget.request.ville;
  }

  @override
  void dispose() {
    _messageController.dispose();
    _plannedDateController.dispose();
    super.dispose();
  }

  Future<void> _updateRequest() async {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Mise à jour de la demande..."),
          backgroundColor: Colors.blue,
        ),
      );

      final updatedRequest = Request(
        id: widget.request.id,
        requesterId: widget.request.requesterId,
        donorId: widget.request.donorId,
        donorName: widget.request.donorName,
        bloodType: widget.request.bloodType,
        rhesus: widget.request.rhesus,
        region: _selectedRegion,
        ville: _selectedVille,
        type: _requestType,
        plannedDate: _requestType == RequestType.planned
            ? _plannedDateController.text
            : null,
        message: _messageController.text,
        requestDate: widget.request.requestDate,
        isAccepted: widget.request.isAccepted,
        isCompleted: widget.request.isCompleted,
        isCancelled: widget.request.isCancelled,
      );

      try {
        await _requestService.updateRequest(updatedRequest);
        Navigator.pop(context,
            true); // Retourne true pour indiquer un succès de modification

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Demande de don mise à jour avec succès! 🎉"),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors de la mise à jour de la demande: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier une demande de don'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Modification de la demande à ${widget.request.donorName} (${widget.request.bloodType}${widget.request.rhesus})',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
              ),
              const Divider(color: Colors.grey, height: 30),

              Text(
                'Type de demande',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  Expanded(
                    child: RadioListTile<RequestType>(
                      title: const Text('Urgent'),
                      value: RequestType.urgent,
                      groupValue: _requestType,
                      onChanged: (RequestType? value) {
                        setState(() {
                          _requestType = value!;
                        });
                      },
                      activeColor: Theme.of(context).primaryColor,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<RequestType>(
                      title: const Text('Planifié'),
                      value: RequestType.planned,
                      groupValue: _requestType,
                      onChanged: (RequestType? value) {
                        setState(() {
                          _requestType = value!;
                        });
                      },
                      activeColor: Theme.of(context).primaryColor,
                    ),
                  ),
                ],
              ),
              if (_requestType == RequestType.planned) ...[
                const SizedBox(height: 15),
                TextFormField(
                  controller: _plannedDateController,
                  decoration: const InputDecoration(
                    labelText: "Date prévue (JJ/MM/AAAA)*",
                    hintText: "JJ/MM/AAAA",
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  keyboardType: TextInputType.datetime,
                  onTap: () async {
                    FocusScope.of(context).requestFocus(new FocusNode());
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: ColorScheme.light(
                              primary: Theme.of(context).primaryColor,
                              onPrimary: Colors.white,
                              onSurface: Colors.black,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (pickedDate != null) {
                      setState(() {
                        _plannedDateController.text =
                            "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                      });
                    }
                  },
                  validator: (v) =>
                      v == null || v.isEmpty ? "Champ requis" : null,
                ),
              ],

              const SizedBox(height: 20),
              Text(
                'Votre message',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _messageController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: "Message au donneur*",
                  hintText: "Précisez votre besoin, le lieu, etc.",
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.message),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ requis" : null,
              ),

              // Ajout des champs Région et Ville si vous voulez qu'ils soient modifiables
              const SizedBox(height: 20),
              Text(
                'Lieu de la demande',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _selectedRegion,
                items: _regions
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                decoration: const InputDecoration(
                  labelText: "Région", // Pas requis, donc pas d'étoile
                  prefixIcon: Icon(Icons.location_on),
                ),
                onChanged: (v) {
                  setState(() => _selectedRegion = v);
                },
                // Pas de validator si ce n'est pas un champ requis
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: TextEditingController(
                    text: _selectedVille ?? ''), // Gérer le null ici aussi
                decoration: const InputDecoration(
                  labelText: "Ville",
                  prefixIcon: Icon(Icons.location_city),
                ),
                onChanged: (v) {
                  setState(() => _selectedVille = v);
                },
              ),

              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _updateRequest,
                  icon: const Icon(Icons.save),
                  label: const Text('ENREGISTRER LES MODIFICATIONS'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
