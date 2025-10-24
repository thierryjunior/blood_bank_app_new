import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BloodStockPage extends StatelessWidget {
  const BloodStockPage({super.key});

  Future<void> _deleteStock(BuildContext context, String stockId) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: const Text('Êtes-vous sûr de vouloir supprimer cette poche de sang?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Annuler'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Supprimer'),
              onPressed: () async {
                try {
                  await FirebaseFirestore.instance.collection('poches_de_sang').doc(stockId).delete();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Poche de sang supprimée avec succès!')),
                  );
                  Navigator.of(context).pop();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur lors de la suppression: $e')),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Stocks de Sang'),
        backgroundColor: Colors.red,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('poches_de_sang').snapshots(),
        builder: (context, snapshot) {
          // Gérer l'état de chargement
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Gérer l'état d'erreur
          if (snapshot.hasError) {
            return Center(child: Text('Erreur de connexion : ${snapshot.error}'));
          }

          // Gérer le cas où il n'y a pas de données
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Aucun stock de sang trouvé.'));
          }

          final stocks = snapshot.data!.docs;

          return ListView.builder(
            itemCount: stocks.length,
            itemBuilder: (context, index) {
              final stock = stocks[index];
              final stockData = stock.data() as Map<String, dynamic>;

              final String bloodGroup = stockData['groupeSanguin'] as String? ?? 'Non spécifié';
              final String stockId = stock.id; // Utilisez directement l'ID du document Firestore
              final Timestamp? expiryDateTimestamp = stockData['date_expiration'] as Timestamp?;
              final String expiryDate = expiryDateTimestamp != null
                  ? DateFormat('yyyy-MM-dd').format(expiryDateTimestamp.toDate())
                  : 'Non spécifiée';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text('Groupe sanguin: $bloodGroup'),
                  subtitle: Text('ID du stock: $stockId\nExpire le: $expiryDate'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          // Naviguer vers la page de modification avec l'ID du document
                          Navigator.pushNamed(context, '/admin_edit_stock', arguments: stock.id);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteStock(context, stock.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Naviguer vers la page d'ajout
          Navigator.pushNamed(context, '/admin_add_stock');
        },
        backgroundColor: Colors.red,
        child: const Icon(Icons.add),
      ),
    );
  }
}