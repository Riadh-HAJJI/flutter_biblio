import 'package:flutter/material.dart';
import '../controllers/emprunt_controller.dart';
import '../models/emprunt.dart';

class EmpruntListView extends StatefulWidget {
  @override
  _EmpruntListViewState createState() => _EmpruntListViewState();
}

class _EmpruntListViewState extends State<EmpruntListView> {
  final EmpruntController _controller = EmpruntController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gestion des Emprunts'),
      ),
      body: StreamBuilder<List<Emprunt>>(
        stream: _controller.getEmpruntsEnCours(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final emprunts = snapshot.data ?? [];

          if (emprunts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Aucun emprunt en cours',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: emprunts.length,
            itemBuilder: (context, index) {
              final emprunt = emprunts[index];
              final isRetard = DateTime.now().isAfter(emprunt.dateRetourPrevue);
              
              return _buildEmpruntCard(emprunt, isRetard);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmpruntCard(Emprunt emprunt, bool isRetard) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.book, color: Colors.blue),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    emprunt.livreTitre,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            _buildInfoRow('Emprunteur', emprunt.emprunteur),
            _buildInfoRow('Date d\'emprunt', _formatDate(emprunt.dateEmprunt)),
            _buildInfoRow(
              'Retour prévu',
              _formatDate(emprunt.dateRetourPrevue),
              isRetard ? Colors.red : null,
            ),
            if (isRetard) ...[
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.warning, size: 16, color: Colors.red),
                    SizedBox(width: 4),
                    Text(
                      'Retard',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () => _showRetourDialog(emprunt),
                icon: Icon(Icons.check),
                label: Text('Marquer comme rendu'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, [Color? valueColor]) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label :',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontWeight: valueColor != null ? FontWeight.bold : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showRetourDialog(Emprunt emprunt) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Retour de livre'),
        content: Text('Confirmez-vous le retour du livre "${emprunt.livreTitre}" par ${emprunt.emprunteur} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _controller.rendreLivre(emprunt.id!, emprunt.livreId);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Livre marqué comme rendu avec succès!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: Text('Confirmer le retour'),
          ),
        ],
      ),
    );
  }
}