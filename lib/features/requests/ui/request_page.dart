import 'package:flutter/material.dart';
import 'package:blood_bank_app/features/donors/data/donor_model.dart'; // Pour obtenir les infos du donneur
import 'package:blood_bank_app/features/donors/data/request_model.dart'; // Modèle de demande
import 'package:blood_bank_app/features/donors/data/request_service.dart'; // Service de demande
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class RequestPage extends StatefulWidget {
  final Donor donor; // Le donneur à qui on fait la demande
  const RequestPage({super.key, required this.donor});

  @override
  State<RequestPage> createState() => _RequestPageState();
}

class _RequestPageState extends State<RequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _requestService = RequestService();
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _plannedDateController = TextEditingController();

  RequestType _requestType = RequestType.urgent; // Type de demande par défaut
  String? _selectedRegion;
  String?
      _selectedVille; // La ville du donneur sera pré-remplie mais peut être modifiée si nécessaire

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
    // Pré-remplir la région et la ville du donneur s'ils existent
    _selectedRegion = widget.donor.region;
    _selectedVille = widget.donor.ville;
  }

  @override
  void dispose() {
    _messageController.dispose();
    _plannedDateController.dispose();
    super.dispose();
  }

  Future<void> _sendRequest() async {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Envoi de la demande..."),
          backgroundColor: Colors.blue,
        ),
      );

      // Pour l'exemple, l'ID du demandeur peut être un ID factice ou l'ID de l'utilisateur connecté
      final String requesterId =
          'currentUserId123'; // À remplacer par l'ID réel de l'utilisateur

      final newRequest = Request(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        requesterId: requesterId,
        donorId: widget.donor.id,
        donorName: '${widget.donor.prenom} ${widget.donor.nom}',
        bloodType: widget.donor.bloodType,
        rhesus: widget.donor.rhesus,
        region: _selectedRegion,
        ville: _selectedVille,
        type: _requestType,
        plannedDate: _requestType == RequestType.planned
            ? _plannedDateController.text
            : null,
        message: _messageController.text,
        requestDate: DateTime.now(),
      );

      try {
        await _requestService.addRequest(newRequest);
        Navigator.pop(context); // Retourne à la page de détails du donneur

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Demande de don envoyée avec succès! 🎉"),
            backgroundColor: Colors.green,
          ),
        );
        // Simuler une notification pour le donneur
        _showDonorNotification(context, newRequest.donorName);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors de l'envoi de la demande: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showDonorNotification(BuildContext context, String donorName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Notification Envoyée'),
        content: Text(
            'Une notification a été envoyée à $donorName pour votre demande.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Faire une demande de don'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Demande à ${widget.donor.prenom} ${widget.donor.nom} (${widget.donor.bloodType}${widget.donor.rhesus})',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
              ),
              const Divider(color: Colors.grey, height: 30),

              // Type de demande (Urgent / Planifié)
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
              // Message au donneur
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

              const SizedBox(height: 30),
              // Bouton d'envoi
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _sendRequest,
                  icon: const Icon(Icons.send),
                  label: const Text('ENVOYER LA DEMANDE'),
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
// TODO Implement this library.
