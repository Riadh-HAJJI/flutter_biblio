import 'package:flutter/material.dart';
import '../controllers/livre_controller.dart';
import '../models/livre.dart';
import 'emprunt_form_view.dart' show EmpruntFormView;
import 'livre_form_view.dart';

class LivreListView extends StatefulWidget {
  @override
  _LivreListViewState createState() => _LivreListViewState();
}

class _LivreListViewState extends State<LivreListView> {
  final LivreController _controller = LivreController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Catalogue des Livres'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => LivreFormView()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Livre>>(
        stream: _controller.getLivres(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final livres = snapshot.data ?? [];

          return ListView.builder(
            itemCount: livres.length,
            itemBuilder: (context, index) {
              final livre = livres[index];
              return ListTile(
                leading: Icon(
                  livre.estDisponible ? Icons.book : Icons.book_outlined,
                  color: livre.estDisponible ? Colors.green : Colors.red,
                ),
                title: Text(livre.titre),
                subtitle: Text('${livre.auteur} - ${livre.anneePublication}'),
                // Dans le ListTile builder, ajoutez ce bouton :
trailing: Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    if (livre.estDisponible)
      IconButton(
        icon: Icon(Icons.library_add, color: Colors.green),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EmpruntFormView(livrePreSelectionne: livre),
            ),
          );
        },
      ),
    if (!livre.estDisponible)
      Icon(Icons.do_not_disturb, color: Colors.red),
    IconButton(
      icon: Icon(Icons.delete, color: Colors.red),
      onPressed: () {
        _showDeleteDialog(livre);
      },
    ),
  ],
),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LivreFormView(livre: livre),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => LivreFormView()),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }

  void _showDeleteDialog(Livre livre) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer le livre'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${livre.titre}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              _controller.supprimerLivre(livre.id!);
              Navigator.pop(context);
            },
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}