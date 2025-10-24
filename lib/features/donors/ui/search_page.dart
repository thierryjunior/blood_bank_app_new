import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:blood_bank_app/features/donors/data/donor_model.dart';
import 'package:blood_bank_app/features/donors/data/donor_service.dart';
import 'package:blood_bank_app/widgets/donor_card.dart';

enum SearchCriteria { id, region }

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _service = DonorService();
  List<Donor> _donors = []; // Contient tous les donneurs
  List<Donor> _filteredDonors = []; // Contient les donneurs filtrés/recherchés
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  bool _searchInitiated =
      false; // Nouvel indicateur pour savoir si une recherche a été lancée

  SearchCriteria _selectedCriteria = SearchCriteria.id;

  String? _selectedBloodTypeFilter;
  String? _selectedRhesusFilter;
  String? _selectedRegionFilter;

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
    _loadAllDonorsInBackground(); // Charge tous les donneurs mais ne les affiche pas
    _searchController.addListener(
        _onSearchQueryChanged); // Écoute les changements dans la barre de recherche
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Nous ne lançons pas de _filterDonors() ici pour que la liste reste vide au démarrage.
    // _loadAllDonorsInBackground() suffit.
  }

  // Charge tous les donneurs une seule fois au démarrage
  Future<void> _loadAllDonorsInBackground() async {
    final donors = await _service.getAll();
    if (mounted) {
      setState(() {
        _donors = donors;
        _isLoading = false;
        // _filteredDonors reste vide ici pour l'affichage initial
      });
    }
  }

  void _onSearchQueryChanged() {
    // Si la barre de recherche est vide et aucun filtre n'est appliqué, on ne lance pas la recherche
    if (_searchController.text.isEmpty &&
        _selectedBloodTypeFilter == null &&
        _selectedRhesusFilter == null &&
        _selectedRegionFilter == null) {
      setState(() {
        _searchInitiated = false;
        _filteredDonors =
            []; // Vide la liste filtrée si la recherche est annulée
      });
    } else {
      // Sinon, on lance la recherche/filtrage
      _searchInitiated = true; // Indique qu'une recherche a été lancée
      _filterDonors();
    }
  }

  void _filterDonors() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredDonors = _donors.where((donor) {
        bool matchesSearchQuery = false;
        if (query.isEmpty) {
          // Si la query est vide, elle ne filtre pas par texte
          matchesSearchQuery = true;
        } else if (_selectedCriteria == SearchCriteria.id) {
          matchesSearchQuery = donor.numeroId.toLowerCase().contains(query);
        } else {
          // SearchCriteria.region
          matchesSearchQuery =
              (donor.region?.toLowerCase().contains(query) ?? false) ||
                  (donor.ville?.toLowerCase().contains(query) ?? false);
        }

        bool matchesBloodType = (_selectedBloodTypeFilter == null ||
            donor.bloodType == _selectedBloodTypeFilter);
        bool matchesRhesus = (_selectedRhesusFilter == null ||
            donor.rhesus == _selectedRhesusFilter);
        bool matchesRegion = (_selectedRegionFilter == null ||
            donor.region == _selectedRegionFilter);

        return matchesSearchQuery &&
            matchesBloodType &&
            matchesRhesus &&
            matchesRegion;
      }).toList();
      _searchInitiated =
          true; // Confirme qu'un filtre ou une recherche a été appliquée
    });
  }

  void _showAdvancedFilters() {
    String? tempBloodType = _selectedBloodTypeFilter;
    String? tempRhesus = _selectedRhesusFilter;
    String? tempRegion = _selectedRegionFilter;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter modalSetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filtrer les donneurs',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                  ),
                  const Divider(),
                  const SizedBox(height: 15),
                  DropdownButtonFormField<String>(
                    value: tempBloodType,
                    items: [
                      const DropdownMenuItem(
                          value: null, child: Text('Tous les groupes')),
                      ..._bloodTypes
                          .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                    ],
                    decoration: const InputDecoration(
                      labelText: "Groupe Sanguin",
                      prefixIcon: FaIcon(FontAwesomeIcons.tint),
                    ),
                    onChanged: (v) {
                      modalSetState(() => tempBloodType = v);
                    },
                  ),
                  const SizedBox(height: 15),
                  DropdownButtonFormField<String>(
                    value: tempRhesus,
                    items: [
                      const DropdownMenuItem(
                          value: null, child: Text('Tous les Rhésus')),
                      ..._rhesusOptions
                          .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                    ],
                    decoration: const InputDecoration(
                      labelText: "Rhésus (+/-)",
                      prefixIcon: FaIcon(FontAwesomeIcons.plusMinus),
                    ),
                    onChanged: (v) {
                      modalSetState(() => tempRhesus = v);
                    },
                  ),
                  const SizedBox(height: 15),
                  DropdownButtonFormField<String>(
                    value: tempRegion,
                    items: [
                      const DropdownMenuItem(
                          value: null, child: Text('Toutes les régions')),
                      ..._regions
                          .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                    ],
                    decoration: const InputDecoration(
                      labelText: "Région",
                      prefixIcon: Icon(Icons.location_on),
                    ),
                    onChanged: (v) {
                      modalSetState(() => tempRegion = v);
                    },
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text('ANNULER'),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            modalSetState(() {
                              // Met à jour l'état local du modal
                              _selectedBloodTypeFilter = tempBloodType;
                              _selectedRhesusFilter = tempRhesus;
                              _selectedRegionFilter = tempRegion;
                            });
                            _filterDonors(); // Appliquer les nouveaux filtres
                            Navigator.pop(context); // Ferme le modal
                          },
                          child: const Text('APPLIQUER'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    ).then((_) {
      // S'assure que _filterDonors est appelée même si rien n'a changé
      // C'est important si l'utilisateur annule le filtre mais qu'il y avait du texte dans la barre de recherche
      _onSearchQueryChanged();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rechercher un donneur'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.white, size: 28),
            onPressed: _showAdvancedFilters,
            tooltip: 'Filtrer',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                SegmentedButton<SearchCriteria>(
                  segments: const [
                    ButtonSegment<SearchCriteria>(
                      value: SearchCriteria.id,
                      label: Text("Num d'identification"),
                      icon: Icon(Icons.credit_card),
                    ),
                    ButtonSegment<SearchCriteria>(
                      value: SearchCriteria.region,
                      label: Text("Région"),
                      icon: Icon(Icons.location_on),
                    ),
                  ],
                  selected: {_selectedCriteria},
                  onSelectionChanged: (Set<SearchCriteria> newSelection) {
                    setState(() {
                      _selectedCriteria = newSelection.first;
                      _searchInitiated =
                          false; // Réinitialise l'état de recherche
                      _filterDonors(); // Refiltrer lors du changement de critère
                    });
                  },
                  style: SegmentedButton.styleFrom(
                    backgroundColor:
                        Theme.of(context).primaryColor.withOpacity(0.05),
                    foregroundColor: Theme.of(context).primaryColor,
                    selectedForegroundColor: Colors.white,
                    selectedBackgroundColor: Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(
                          color: Theme.of(context).primaryColor, width: 1),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 15),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: _selectedCriteria == SearchCriteria.id
                        ? "Rechercher par numéro d'identification"
                        : "Rechercher par région ou ville",
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredDonors.isEmpty &&
                        !_searchInitiated // Changement crucial ici
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search,
                                size: 80, color: Colors.grey.shade300),
                            const SizedBox(height: 20),
                            Text(
                              'Lancez une recherche pour trouver des donneurs.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(color: Colors.grey.shade600),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Utilisez la barre de recherche ou les filtres avancés.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      )
                    : _filteredDonors.isEmpty &&
                            _searchInitiated // Si recherche lancée mais aucun résultat
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off,
                                    size: 80, color: Colors.grey.shade300),
                                const SizedBox(height: 20),
                                Text(
                                  'Aucun donneur trouvé avec ces critères de recherche.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: _filteredDonors.length,
                            itemBuilder: (context, index) {
                              final donor = _filteredDonors[index];
                              return DonorCard(donor: donor);
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
