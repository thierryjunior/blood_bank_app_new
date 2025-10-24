import 'package:flutter/material.dart';
import 'package:blood_bank_app/features/donors/data/offer_model.dart';
import 'package:blood_bank_app/features/donors/data/offer_service.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class EditOfferPage extends StatefulWidget {
  final Offer offer; // L'offre existante à modifier
  const EditOfferPage({super.key, required this.offer});

  @override
  State<EditOfferPage> createState() => _EditOfferPageState();
}

class _EditOfferPageState extends State<EditOfferPage> {
  final _formKey = GlobalKey<FormState>();
  final _offerService = OfferService();

  late TextEditingController
      _startDateController; // Utilisez 'late' et initialisez dans initState
  late TextEditingController
      _endDateController; // Utilisez 'late' et initialisez dans initState
  late TextEditingController
      _messageController; // Utilisez 'late' et initialisez dans initState

  String? _selectedBloodType;
  String? _selectedRhesus;
  String? _selectedRegion;
  String? _selectedVille;

  final List<String> _bloodTypes = ['O', 'A', 'B', 'AB'];
  final List<String> _rhesusOptions = ['+', '-'];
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
    // Initialiser les contrôleurs et les variables avec les données existantes de l'offre
    // Utilisez ?? '' pour gérer les valeurs nulles et éviter les erreurs d'initialisation
    _startDateController = TextEditingController(text: widget.offer.startDate);
    _endDateController = TextEditingController(text: widget.offer.endDate);
    _messageController =
        TextEditingController(text: widget.offer.message ?? '');

    _selectedBloodType = widget.offer.bloodType;
    _selectedRhesus = widget.offer.rhesus;
    _selectedRegion = widget.offer.region;
    _selectedVille = widget.offer
        .ville; // Ne pas utiliser TextEditingController ici car c'est un Dropdown
  }

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _updateOffer() async {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Mise à jour de l'offre..."),
          backgroundColor: Colors.blue,
        ),
      );

      final updatedOffer = Offer(
        id: widget.offer.id,
        donorId: widget.offer.donorId,
        donorName: widget.offer.donorName,
        bloodType: _selectedBloodType!,
        rhesus: _selectedRhesus!,
        region: _selectedRegion,
        ville: _selectedVille,
        startDate: _startDateController.text,
        endDate: _endDateController.text,
        message:
            _messageController.text.isEmpty ? null : _messageController.text,
        offerDate: widget.offer.offerDate,
        isAccepted: widget.offer.isAccepted,
      );

      try {
        await _offerService.updateOffer(updatedOffer);
        Navigator.pop(context,
            true); // Retourne true pour indiquer un succès de modification

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Offre de don mise à jour avec succès! 🎉"),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Erreur lors de la mise à jour de l'offre: $e"),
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
        title: const Text('Modifier une offre de don'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Détails de votre offre',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
              ),
              const Divider(color: Colors.grey, height: 30),

              // Groupe sanguin et Rhésus
              DropdownButtonFormField<String>(
                value: _selectedBloodType,
                items: _bloodTypes
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                decoration: const InputDecoration(
                  labelText: "Groupe sanguin*",
                  prefixIcon: FaIcon(FontAwesomeIcons.tint),
                ),
                validator: (v) => v == null ? "Champ requis" : null,
                onChanged: (v) {
                  setState(() => _selectedBloodType = v);
                },
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _selectedRhesus,
                items: _rhesusOptions
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                decoration: const InputDecoration(
                  labelText: "Rhésus (+/-)*",
                  prefixIcon: FaIcon(FontAwesomeIcons.plusMinus),
                ),
                validator: (v) => v == null ? "Champ requis" : null,
                onChanged: (v) {
                  setState(() => _selectedRhesus = v);
                },
              ),
              const SizedBox(height: 20),

              // Période de disponibilité
              Text(
                'Période de disponibilité',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _startDateController,
                decoration: const InputDecoration(
                  labelText: "Date de début (JJ/MM/AAAA)*",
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
                              onSurface: Colors.black),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (pickedDate != null) {
                    setState(() {
                      _startDateController.text =
                          "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                    });
                  }
                },
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _endDateController,
                decoration: const InputDecoration(
                  labelText: "Date de fin (JJ/MM/AAAA)*",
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
                              onSurface: Colors.black),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (pickedDate != null) {
                    setState(() {
                      _endDateController.text =
                          "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                    });
                  }
                },
                validator: (v) {
                  if (v == null || v.isEmpty) return "Champ requis";
                  try {
                    final startDate = _startDateController.text
                        .split('/')
                        .map(int.parse)
                        .toList();
                    final endDate = v.split('/').map(int.parse).toList();
                    final startDateTime =
                        DateTime(startDate[2], startDate[1], startDate[0]);
                    final endDateTime =
                        DateTime(endDate[2], endDate[1], endDate[0]);
                    if (endDateTime.isBefore(startDateTime)) {
                      return "La date de fin ne peut pas être antérieure à la date de début.";
                    }
                  } catch (e) {
                    return "Format de date invalide (JJ/MM/AAAA)";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Localisation de l'offre
              Text(
                'Lieu de l\'offre',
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
                  labelText: "Région*",
                  prefixIcon: Icon(Icons.location_on),
                ),
                onChanged: (v) {
                  setState(() => _selectedRegion = v);
                },
                validator: (v) => v == null ? "Champ requis" : null,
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
              const SizedBox(height: 20),

              // Message additionnel
              Text(
                'Message (optionnel)',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _messageController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Message additionnel",
                  hintText: "Ex: 'Disponible le matin seulement'",
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.message),
                ),
              ),

              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _updateOffer,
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
// TODO Implement this library.
