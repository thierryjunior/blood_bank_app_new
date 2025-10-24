import 'package:flutter/material.dart';
import 'package:blood_bank_app/features/donors/data/donor_model.dart';
import 'package:blood_bank_app/features/donors/data/donor_service.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AddDonorPage extends StatefulWidget {
  final Function(Donor) onAdd;

  const AddDonorPage({super.key, required this.onAdd});

  @override
  State<AddDonorPage> createState() => _AddDonorPageState();
}

class _AddDonorPageState extends State<AddDonorPage> {
  final _formKey = GlobalKey<FormState>();
  final _service = DonorService();

  final _numeroIdCtrl = TextEditingController();
  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _dateNaissanceCtrl = TextEditingController();
  final _telephoneCtrl = TextEditingController();
  final _professionCtrl = TextEditingController();
  final _villeCtrl = TextEditingController();
  final _dernierDonCtrl = TextEditingController();

  String? _genre;
  String? _bloodType;
  String? _rhesus;
  String? _region;

  final List<String> _genders = ['Masculin', 'Féminin'];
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
  void dispose() {
    _numeroIdCtrl.dispose();
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _dateNaissanceCtrl.dispose();
    _telephoneCtrl.dispose();
    _professionCtrl.dispose();
    _villeCtrl.dispose();
    _dernierDonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un donneur"),
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        // Ajout du comportement de masquage du clavier (optionnel)
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _numeroIdCtrl,
                decoration: const InputDecoration(
                  labelText: "Numéro d'identification*",
                  prefixIcon: Icon(Icons.credit_card),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _nomCtrl,
                decoration: const InputDecoration(
                  labelText: "Nom*",
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _prenomCtrl,
                decoration: const InputDecoration(
                  labelText: "Prénom*",
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _dateNaissanceCtrl,
                decoration: const InputDecoration(
                  labelText: "Date de naissance*",
                  hintText: "JJ/MM/AAAA",
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                keyboardType: TextInputType.datetime,
                onTap: () async {
                  FocusScope.of(context).requestFocus(new FocusNode());
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (pickedDate != null) {
                    setState(() {
                      _dateNaissanceCtrl.text =
                          "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                    });
                  }
                },
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _region,
                items: _regions
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                decoration: const InputDecoration(
                  labelText: "Région*",
                  prefixIcon: Icon(Icons.location_on),
                ),
                onChanged: (v) {
                  setState(() => _region = v);
                },
                validator: (v) => v == null ? "Champ requis" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _villeCtrl,
                decoration: const InputDecoration(
                  labelText: "Ville*",
                  prefixIcon: Icon(Icons.location_city),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _genre,
                items: _genders
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                decoration: const InputDecoration(
                  labelText: "Genre*",
                  prefixIcon: FaIcon(FontAwesomeIcons.venusMars),
                ),
                onChanged: (v) {
                  setState(() => _genre = v);
                },
                validator: (v) => v == null ? "Champ requis" : null,
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _bloodType,
                items: _bloodTypes
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                decoration: const InputDecoration(
                  labelText: "Groupe sanguin*",
                  prefixIcon: FaIcon(FontAwesomeIcons.tint),
                ),
                validator: (v) => v == null ? "Champ requis" : null,
                onChanged: (v) {
                  setState(() => _bloodType = v);
                },
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _rhesus,
                items: _rhesusOptions
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                decoration: const InputDecoration(
                  labelText: "Rhésus (+/-)*",
                  prefixIcon: FaIcon(FontAwesomeIcons.plusMinus),
                ),
                onChanged: (v) {
                  setState(() => _rhesus = v);
                },
                validator: (v) => v == null ? "Champ requis" : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _professionCtrl,
                decoration: const InputDecoration(
                  labelText: "Profession",
                  prefixIcon: Icon(Icons.work),
                ),
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _telephoneCtrl,
                decoration: const InputDecoration(
                  labelText: "Téléphone (facultatif)",
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _dernierDonCtrl,
                decoration: const InputDecoration(
                  labelText: "Dernier don (JJ/MM/AAAA)",
                  hintText: "JJ/MM/AAAA",
                  prefixIcon: Icon(Icons.event),
                ),
                keyboardType: TextInputType.datetime,
                onTap: () async {
                  FocusScope.of(context).requestFocus(new FocusNode());
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (pickedDate != null) {
                    setState(() {
                      _dernierDonCtrl.text =
                          "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              // LE BOUTON D'ENREGISTREMENT EST ICI :
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Enregistrement en cours..."),
                          backgroundColor: Colors.blue,
                        ),
                      );

                      final newDonor = Donor(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        numeroId: _numeroIdCtrl.text,
                        nom: _nomCtrl.text,
                        prenom: _prenomCtrl.text,
                        dateNaissance: _dateNaissanceCtrl.text,
                        region: _region!,
                        ville: _villeCtrl.text,
                        genre: _genre!,
                        bloodType: _bloodType!,
                        rhesus: _rhesus!,
                        profession: _professionCtrl.text.isEmpty
                            ? null
                            : _professionCtrl.text,
                        telephone: _telephoneCtrl.text.isEmpty
                            ? null
                            : _telephoneCtrl.text,
                        dernierDon: _dernierDonCtrl.text.isEmpty
                            ? null
                            : _dernierDonCtrl.text,
                      );

                      try {
                        await _service.addDonor(newDonor);
                        widget.onAdd(newDonor);
                        Navigator.pop(context);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Donneur enregistré avec succès! 🎉"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text("Erreur lors de l'enregistrement: $e"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text("ENREGISTRER"),
                ),
              ),
              // AJOUTER UN ESPACE DE DÉFILEMENT SUPPLÉMENTAIRE ICI :
              const SizedBox(
                  height: 80), // Crée de l'espace pour faire défiler le bouton
            ],
          ),
        ),
      ),
    );
  }
}
