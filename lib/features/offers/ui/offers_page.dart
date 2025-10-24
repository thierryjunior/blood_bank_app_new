import 'package:flutter/material.dart';
import 'package:blood_bank_app/features/donors/data/offer_model.dart';
import 'package:blood_bank_app/features/donors/data/offer_service.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:blood_bank_app/features/offers/ui/add_offer_page.dart';
import 'package:blood_bank_app/features/offers/ui/edit_offer_page.dart'; // Import de la nouvelle page d'édition

class OffersPage extends StatefulWidget {
  const OffersPage({super.key});

  @override
  State<OffersPage> createState() => _OffersPageState();
}

class _OffersPageState extends State<OffersPage> {
  final _offerService = OfferService();
  List<Offer> _offers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOffers();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadOffers();
  }

  Future<void> _loadOffers() async {
    if (!_isLoading) {
      setState(() {
        _isLoading = true;
      });
    }
    final offers = await _offerService.getAllOffers();
    if (mounted) {
      setState(() {
        _offers = offers;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteOffer(String offerId) async {
    final bool? confirm = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: const Text('Voulez-vous vraiment supprimer cette offre ?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('ANNULER'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('SUPPRIMER'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        await _offerService.deleteOffer(offerId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Offre supprimée avec succès !')),
        );
        _loadOffers(); // Rafraîchir la liste après suppression
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la suppression : $e')),
        );
      }
    }
  }

  Future<void> _editOffer(Offer offer) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditOfferPage(offer: offer),
      ),
    );

    if (result == true) {
      // Si l'offre a été modifiée
      _loadOffers(); // Rafraîchir la liste après modification
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Offres de Don'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline,
                color: Colors.white, size: 28),
            onPressed: () async {
              await Navigator.pushNamed(context, '/add_offer');
              _loadOffers(); // Rafraîchir la liste après ajout
            },
            tooltip: 'Proposer une nouvelle offre',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _offers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.volunteer_activism,
                          size: 80, color: Colors.red.shade200),
                      const SizedBox(height: 20),
                      Text(
                        'Aucune offre de don proposée.\nProposez-en une !',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: Colors.grey.shade600),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _offers.length,
                  itemBuilder: (context, index) {
                    final offer = _offers[index];
                    return OfferCard(
                      offer: offer,
                      onEdit: () => _editOffer(offer),
                      onDelete: () => _deleteOffer(offer.id),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.pushNamed(context, '/add_offer');
          _loadOffers();
        },
        icon: const Icon(Icons.add),
        label: const Text('Proposer une offre'),
      ),
    );
  }

  EditOfferPage({required Offer offer}) {}
}

// Widget pour afficher une carte d'offre de don (modifié pour inclure les actions)
class OfferCard extends StatelessWidget {
  final Offer offer;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const OfferCard({
    super.key,
    required this.offer,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    // TODO: Définir des règles plus précises pour le statut de l'offre
    // Par exemple, si la date de fin est passée, l'offre est "Expirée"
    if (offer.isAccepted) {
      statusColor = Colors.green;
      statusText = 'Acceptée';
      statusIcon = Icons.check_circle;
    } else {
      statusColor = Colors.orange;
      statusText = 'En attente';
      statusIcon = Icons.pending_actions;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Détails de l\'offre de ${offer.donorName}')),
          );
          // TODO: Navigue vers les détails de l'offre ou une page de gestion
        },
        child: Container(
          padding: const EdgeInsets.all(15.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: [
                Colors.white,
                statusColor.withOpacity(0.05)
              ], // Utilise la couleur du statut
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: FaIcon(FontAwesomeIcons.handHoldingHeart,
                    color: statusColor, size: 24),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Offre de ${offer.donorName}',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Groupe: ${offer.bloodType}${offer.rhesus}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.grey.shade700),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Du ${offer.startDate} au ${offer.endDate}',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: Colors.grey.shade600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    statusText,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Text(
                    'Publiée le ${offer.offerDate.day}/${offer.offerDate.month}/${offer.offerDate.year}',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey.shade500),
                  ),
                ],
              ),
              // Options d'édition/suppression
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'edit',
                    child: Text('Modifier'),
                  ),
                  const PopupMenuItem<String>(
                    value: 'delete',
                    child: Text('Supprimer'),
                  ),
                ],
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
