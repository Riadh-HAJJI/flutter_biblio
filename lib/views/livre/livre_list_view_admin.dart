// livres_admin_view.dart
import 'package:flutter/material.dart';
import '../../controllers/livre_controller.dart';
import '../../models/livre.dart';
import '../livre_form_view.dart' show LivreFormView;

class LivreListViewAdmin extends StatefulWidget {
  @override
  _LivreListViewAdminState createState() => _LivreListViewAdminState();
}

class _LivreListViewAdminState extends State<LivreListViewAdmin> {
  final LivreController _controller = LivreController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gestion des Livres - Admin'),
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
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un livre...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Livre>>(
              stream: _controller.getLivres(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Erreur: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                var livres = snapshot.data ?? [];

                // Filtrer par recherche
                if (_searchQuery.isNotEmpty) {
                  livres = livres.where((livre) {
                    return livre.titre.toLowerCase().contains(_searchQuery) ||
                           livre.auteur.toLowerCase().contains(_searchQuery) ||
                           livre.isbn.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                if (livres.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.menu_book, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty 
                              ? 'Aucun livre dans la bibliothèque'
                              : 'Aucun livre trouvé',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: livres.length,
                  itemBuilder: (context, index) {
                    final livre = livres[index];
                    return _buildLivreItem(livre);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLivreItem(Livre livre) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Container(
          width: 50,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: Colors.grey[200],
          ),
          child: livre.imageUrl != null && livre.imageUrl!.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.network(
                    livre.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.book, color: Colors.grey[600]);
                    },
                  ),
                )
              : Icon(Icons.book, color: Colors.grey[600]),
        ),
        title: Text(
          livre.titre,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Auteur: ${livre.auteur}'),
            Text('ISBN: ${livre.isbn} • Année: ${livre.anneePublication}'),
            Row(
              children: [
                Icon(
                  livre.estDisponible ? Icons.check_circle : Icons.cancel,
                  size: 16,
                  color: livre.estDisponible ? Colors.green : Colors.red,
                ),
                SizedBox(width: 4),
                Text(
                  livre.estDisponible ? 'Disponible' : 'Indisponible',
                  style: TextStyle(
                    color: livre.estDisponible ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: Icon(Icons.more_vert),
          onSelected: (value) => _onLivreActionSelected(value, livre),
          itemBuilder: (BuildContext context) => [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Modifier'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'toggle',
              child: Row(
                children: [
                  Icon(
                    livre.estDisponible ? Icons.block : Icons.check_circle,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(livre.estDisponible ? 'Rendre indisponible' : 'Rendre disponible'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Supprimer', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
        onTap: () {
          _showLivreDetails(livre);
        },
      ),
    );
  }

  void _onLivreActionSelected(String action, Livre livre) {
    switch (action) {
      case 'edit':
        _modifierLivre(livre);
        break;
      case 'toggle':
        _toggleDisponibilite(livre);
        break;
      case 'delete':
        _supprimerLivre(livre);
        break;
    }
  }

  void _modifierLivre(Livre livre) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LivreFormView(livre: livre),
      ),
    );
  }

  Future<void> _toggleDisponibilite(Livre livre) async {
    try {
      final livreModifie = Livre(
        id: livre.id,
        titre: livre.titre,
        auteur: livre.auteur,
        isbn: livre.isbn,
        anneePublication: livre.anneePublication,
        estDisponible: !livre.estDisponible,
        imageUrl: livre.imageUrl,
      );
      
      await _controller.modifierLivre(livreModifie);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            livre.estDisponible 
                ? 'Livre marqué comme indisponible' 
                : 'Livre marqué comme disponible'
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _supprimerLivre(Livre livre) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer le livre'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${livre.titre}" ? Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _controller.supprimerLivre(livre.id!);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Livre supprimé avec succès!')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Erreur: $e')),
                );
              }
            },
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showLivreDetails(Livre livre) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Détails du livre'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (livre.imageUrl != null && livre.imageUrl!.isNotEmpty)
                Center(
                  child: Container(
                    width: 100,
                    height: 150,
                    child: Image.network(livre.imageUrl!, fit: BoxFit.cover),
                  ),
                ),
              SizedBox(height: 16),
              Text('Titre: ${livre.titre}', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Auteur: ${livre.auteur}'),
              Text('ISBN: ${livre.isbn}'),
              Text('Année: ${livre.anneePublication}'),
              SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    livre.estDisponible ? Icons.check_circle : Icons.cancel,
                    color: livre.estDisponible ? Colors.green : Colors.red,
                  ),
                  SizedBox(width: 4),
                  Text(
                    livre.estDisponible ? 'Disponible' : 'Indisponible',
                    style: TextStyle(
                      color: livre.estDisponible ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Fermer'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _modifierLivre(livre);
            },
            child: Text('Modifier'),
          ),
        ],
      ),
    );
  }
}