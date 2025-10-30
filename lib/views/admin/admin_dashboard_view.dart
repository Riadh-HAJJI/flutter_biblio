import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../controllers/livre_controller.dart';
import '../../models/livre.dart';
import '../livre/livre_list_view_admin.dart';
import '../livre_form_view.dart' show LivreFormView;

class AdminDashboardView extends StatefulWidget {
  @override
  _AdminDashboardViewState createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<AdminDashboardView> {
  final LivreController _livreController = LivreController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _chargerStatistiques,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              title: Text('Tableau de Bord Admin'),
              floating: true,
              actions: [
                IconButton(
                  icon: Icon(Icons.refresh),
                  onPressed: _chargerStatistiques,
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Aperçu Général'),
                    SizedBox(height: 16),
                    _buildReactiveStatsGrid(),
                    SizedBox(height: 24),
                    _buildSectionTitle('Actions Rapides'),
                    SizedBox(height: 16),
                    _buildQuickActions(),
                    SizedBox(height: 24),
                    _buildSectionTitle('Derniers Livres Ajoutés'),
                    SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            _buildDerniersLivresList(),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Derniers Emprunts'),
                    SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            _buildDerniersEmpruntsList(),
          ],
        ),
      ),
    );
  }

  // NOUVELLE MÉTHODE : Liste des derniers livres
  Widget _buildDerniersLivresList() {
    return StreamBuilder<List<Livre>>(
      stream: _livreController.getLivres(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Erreur: ${snapshot.error}'),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final livres = snapshot.data ?? [];

        if (livres.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: _buildEmptyState(
                icon: Icons.menu_book,
                message: 'Aucun livre dans la bibliothèque',
              ),
            ),
          );
        }

        // Prendre les 5 derniers livres (vous pouvez ajouter un champ dateCreation dans votre modèle Livre)
        final derniersLivres = livres.take(5).toList();

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final livre = derniersLivres[index];
              return _buildLivreItem(livre);
            },
            childCount: derniersLivres.length,
          ),
        );
      },
    );
  }

  // MÉTHODE POUR AFFICHER UN LIVRE AVEC OPTIONS ADMIN
  Widget _buildLivreItem(Livre livre) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: _buildLivreImage(livre),
        title: Text(
          livre.titre,
          style: TextStyle(fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Auteur: ${livre.auteur}'),
            Text('ISBN: ${livre.isbn}'),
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
                    fontSize: 12,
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

  Widget _buildLivreImage(Livre livre) {
    return Container(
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
    );
  }

  // ACTIONS SUR LES LIVRES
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
      
      await _livreController.modifierLivre(livreModifie);
      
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
                await _livreController.supprimerLivre(livre.id!);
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

  // STATISTIQUES (adaptées à votre structure)
  Widget _buildReactiveStatsGrid() {
    return StreamBuilder<List<Livre>>(
      stream: _livreController.getLivres(),
      builder: (context, livresSnapshot) {
        final totalLivres = livresSnapshot.hasData ? livresSnapshot.data!.length : 0;
        final livresDisponibles = livresSnapshot.hasData 
            ? livresSnapshot.data!.where((livre) => livre.estDisponible).length
            : 0;

        return StreamBuilder<QuerySnapshot>(
          stream: _firestore.collection('utilisateurs')
              .where('role', isEqualTo: 'membre')
              .snapshots(),
          builder: (context, membresSnapshot) {
            final totalMembres = membresSnapshot.hasData ? membresSnapshot.data!.docs.length : 0;

            return StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('emprunts')
                  .where('estRendu', isEqualTo: false)
                  .snapshots(),
              builder: (context, empruntsSnapshot) {
                final empruntsEnCours = empruntsSnapshot.hasData ? empruntsSnapshot.data!.docs.length : 0;
                
                final retards = empruntsSnapshot.hasData 
                    ? empruntsSnapshot.data!.docs.where((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final dateRetour = data['dateRetourPrevue'] as int?;
                        if (dateRetour == null) return false;
                        return DateTime.now().millisecondsSinceEpoch > dateRetour;
                      }).length
                    : 0;

                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                  children: [
                    _buildStatCard(
                      title: 'Livres Total',
                      value: totalLivres.toString(),
                      icon: Icons.menu_book,
                      color: Colors.blue,
                      isLoading: !livresSnapshot.hasData,
                    ),
                    _buildStatCard(
                      title: 'Membres',
                      value: totalMembres.toString(),
                      icon: Icons.people,
                      color: Colors.green,
                      isLoading: !membresSnapshot.hasData,
                    ),
                    _buildStatCard(
                      title: 'Emprunts Actifs',
                      value: empruntsEnCours.toString(),
                      icon: Icons.library_books,
                      color: Colors.orange,
                      isLoading: !empruntsSnapshot.hasData,
                    ),
                    _buildStatCard(
                      title: 'Retards',
                      value: retards.toString(),
                      icon: Icons.warning,
                      color: Colors.red,
                      isLoading: !empruntsSnapshot.hasData,
                    ),
                    _buildStatCard(
                      title: 'Disponibles',
                      value: livresDisponibles.toString(),
                      icon: Icons.inventory_2,
                      color: Colors.purple,
                      isLoading: !livresSnapshot.hasData,
                    ),
                    _buildStatCard(
                      title: 'Taux Occupation',
                      value: totalLivres > 0 
                          ? '${((totalLivres - livresDisponibles) / totalLivres * 100).toStringAsFixed(1)}%'
                          : '0%',
                      icon: Icons.analytics,
                      color: Colors.teal,
                      isLoading: !livresSnapshot.hasData,
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    bool isLoading = false,
  }) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            SizedBox(height: 8),
            isLoading
                ? SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
            SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildActionChip(
          icon: Icons.add,
          label: 'Ajouter Livre',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => LivreFormView()),
            );
          },
        ),
        _buildActionChip(
          icon: Icons.menu_book,
          label: 'Voir Tous les Livres',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => LivreListViewAdmin()),
            );
          },
        ),
        _buildActionChip(
          icon: Icons.assignment,
          label: 'Rapports',
          onTap: () {
            _showRapportsDialog();
          },
        ),
      ],
    );
  }

  Widget _buildActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ActionChip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
      onPressed: onTap,
      backgroundColor: Colors.blue[50],
    );
  }

  // GARDER LES AUTRES MÉTHODES EXISTANTES
  Widget _buildDerniersEmpruntsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('emprunts')
          .where('estRendu', isEqualTo: false)
          .orderBy('dateEmprunt', descending: true)
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Erreur: ${snapshot.error}'),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final emprunts = snapshot.data!.docs;

        if (emprunts.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: _buildEmptyState(
                icon: Icons.library_books,
                message: 'Aucun emprunt en cours',
              ),
            ),
          );
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final emprunt = emprunts[index];
              final data = emprunt.data() as Map<String, dynamic>;
              
              return _buildEmpruntItem(data, emprunt.id);
            },
            childCount: emprunts.length,
          ),
        );
      },
    );
  }

  Widget _buildEmpruntItem(Map<String, dynamic> data, String empruntId) {
    final dateRetour = data['dateRetourPrevue'] != null 
        ? DateTime.fromMillisecondsSinceEpoch(data['dateRetourPrevue'] as int)
        : DateTime.now().add(Duration(days: 7));
    final isRetard = DateTime.now().isAfter(dateRetour);
    
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Icon(
          isRetard ? Icons.warning : Icons.library_books,
          color: isRetard ? Colors.red : Colors.blue,
        ),
        title: Text(
          data['livreTitre'] ?? 'Titre inconnu',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Emprunteur: ${data['emprunteur'] ?? 'Inconnu'}'),
            Text('Retour: ${_formatDate(dateRetour)}'),
            if (isRetard)
              Text(
                'EN RETARD',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        trailing: Icon(Icons.chevron_right),
        onTap: () {
          // Voir les détails de l'emprunt
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.grey[800],
      ),
    );
  }

  Widget _buildEmptyState({required IconData icon, required String message}) {
    return Container(
      padding: EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _chargerStatistiques() async {
    setState(() {});
  }

  void _showRapportsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Générer un Rapport'),
        content: Text('Fonctionnalité à implémenter'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Fermer'),
          ),
        ],
      ),
    );
  }
}