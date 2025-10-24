import 'package:flutter/material.dart';
import 'package:blood_bank_app/features/donors/data/donor_model.dart';
import 'package:blood_bank_app/features/donors/data/donor_service.dart';
import 'package:blood_bank_app/widgets/donor_card.dart';

class DonorsPage extends StatefulWidget {
  const DonorsPage({super.key});

  @override
  State<DonorsPage> createState() => _DonorsPageState();
}

class _DonorsPageState extends State<DonorsPage> {
  final _service = DonorService();
  List<Donor> _donors = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDonors();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadDonors();
  }

  Future<void> _loadDonors() async {
    if (!_isLoading) {
      setState(() {
        _isLoading = true;
      });
    }
    final donors = await _service.getAll();
    if (mounted) {
      setState(() {
        _donors = donors;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Dons / Liste Générale'), // Titre ajusté
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _donors.isEmpty
              ? const Center(
                  child: Text(
                    'Aucun donneur enregistré. Ajoutez-en un !',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  itemCount: _donors.length,
                  itemBuilder: (context, index) {
                    final donor = _donors[index];
                    return DonorCard(
                        donor:
                            donor); // Utilisation du widget DonorCard compact
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/add_donor');
          _loadDonors();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
