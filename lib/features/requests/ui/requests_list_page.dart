import 'package:flutter/material.dart';
import 'package:blood_bank_app/features/donors/data/request_model.dart';
import 'package:blood_bank_app/features/donors/data/request_service.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:blood_bank_app/features/requests/ui/edit_request_page.dart'; // Import de la page d'édition

class RequestsListPage extends StatefulWidget {
  const RequestsListPage({super.key});

  @override
  State<RequestsListPage> createState() => _RequestsListPageState();
}

class _RequestsListPageState extends State<RequestsListPage> {
  final _requestService = RequestService();
  List<Request> _userRequests = [];
  bool _isLoading = true;

  // Placeholder pour l'ID de l'utilisateur connecté
  // Dans une vraie application, cet ID viendrait de votre système d'authentification
  final String _currentUserId = 'currentUserId123';

  @override
  void initState() {
    super.initState();
    _loadUserRequests();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUserRequests(); // Assure le rafraîchissement si on revient sur la page
  }

  Future<void> _loadUserRequests() async {
    if (!_isLoading) {
      // Empêche le double chargement
      setState(() {
        _isLoading = true;
      });
    }
    final requests =
        await _requestService.getRequestsByRequester(_currentUserId);
    if (mounted) {
      setState(() {
        _userRequests = requests;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteRequest(String requestId) async {
    final bool? confirm = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: const Text('Voulez-vous vraiment supprimer cette demande ?'),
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
        await _requestService.deleteRequest(requestId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demande supprimée avec succès !')),
        );
        _loadUserRequests(); // Rafraîchir la liste après suppression
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la suppression : $e')),
        );
      }
    }
  }

  Future<void> _editRequest(Request request) async {
    // Navigue vers la page d'édition et attend le résultat
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditRequestPage(request: request),
      ),
    );

    if (result == true) {
      // Si la demande a été modifiée
      _loadUserRequests(); // Rafraîchir la liste après modification
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Demandes de Don'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _userRequests.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox, size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 20),
                      Text(
                        'Vous n\'avez pas encore fait de demande de don.',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: Colors.grey.shade600),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      // Le bouton ici peut être un peu moins proéminent car le FAB le remplace
                      Text(
                        'Commencez par rechercher un donneur pour faire une demande.',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: Colors.grey.shade500),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: _userRequests.length,
                  itemBuilder: (context, index) {
                    final request = _userRequests[index];
                    return RequestCard(
                      request: request,
                      onEdit: () => _editRequest(request),
                      onDelete: () => _deleteRequest(request.id),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        // Nouveau bouton flottant
        onPressed: () async {
          // Navigue vers la page de recherche de donneurs
          // L'utilisateur pourra ensuite cliquer sur un donneur et faire une demande
          await Navigator.pushNamed(context, '/search_donors');
          _loadUserRequests(); // Rafraîchir la liste après potentielle nouvelle demande
        },
        icon:
            const Icon(FontAwesomeIcons.handHoldingMedical), // Icône pertinente
        label: const Text('Faire une demande'),
      ),
    );
  }
}

// Widget pour afficher une carte de demande de don (reste inchangé)
class RequestCard extends StatelessWidget {
  final Request request;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const RequestCard({
    super.key,
    required this.request,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (request.isAccepted) {
      statusColor = Colors.green;
      statusText = 'Acceptée';
      statusIcon = Icons.check_circle;
    } else if (request.isCancelled) {
      statusColor = Colors.red;
      statusText = 'Annulée';
      statusIcon = Icons.cancel;
    } else if (request.isCompleted) {
      statusColor = Colors.blue;
      statusText = 'Complétée';
      statusIcon = Icons.task_alt;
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
                content:
                    Text('Détails de votre demande à ${request.donorName}')),
          );
          // TODO: Naviguer vers une page de détails de la demande si nécessaire
        },
        child: Container(
          padding: const EdgeInsets.all(15.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: [Colors.white, statusColor.withOpacity(0.05)],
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
                child: FaIcon(statusIcon, color: statusColor, size: 24),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Demande à ${request.donorName}',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Type: ${request.type == RequestType.urgent ? 'Urgent' : 'Planifié'}',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.grey.shade700),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Groupe: ${request.bloodType}${request.rhesus}',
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
                    'Le ${request.requestDate.day}/${request.requestDate.month}/${request.requestDate.year}',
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
