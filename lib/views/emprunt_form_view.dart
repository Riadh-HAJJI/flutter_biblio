import 'package:flutter/material.dart';
import '../controllers/emprunt_controller.dart';
import '../controllers/livre_controller.dart';
import '../models/livre.dart';

class EmpruntFormView extends StatefulWidget {
  final Livre? livrePreSelectionne;

  const EmpruntFormView({Key? key, this.livrePreSelectionne}) : super(key: key);

  @override
  _EmpruntFormViewState createState() => _EmpruntFormViewState();
}

class _EmpruntFormViewState extends State<EmpruntFormView> {
  final _formKey = GlobalKey<FormState>();
  final EmpruntController _empruntController = EmpruntController();
  final LivreController _livreController = LivreController();
  
  final _emprunteurController = TextEditingController();
  final _dureeController = TextEditingController(text: '14'); // 14 jours par défaut
  
  Livre? _livreSelectionne;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _livreSelectionne = widget.livrePreSelectionne;
  }

  Future<void> _creerEmprunt() async {
    if (_formKey.currentState!.validate() && _livreSelectionne != null) {
      setState(() {
        _isLoading = true;
      });

      try {
        await _empruntController.emprunterLivre(
          livreId: _livreSelectionne!.id!,
          livreTitre: _livreSelectionne!.titre,
          emprunteur: _emprunteurController.text.trim(),
          dureeJours: int.parse(_dureeController.text.trim()),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Emprunt créé avec succès!'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showLivreSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Sélectionner un livre'),
        content: Container(
          width: double.maxFinite,
          height: 400,
          child: StreamBuilder<List<Livre>>(
            stream: _livreController.getLivres(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text('Erreur: ${snapshot.error}'));
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              final livres = snapshot.data ?? [];
              final livresDisponibles = livres.where((l) => l.estDisponible).toList();

              if (livresDisponibles.isEmpty) {
                return Center(
                  child: Text('Aucun livre disponible'),
                );
              }

              return ListView.builder(
                itemCount: livresDisponibles.length,
                itemBuilder: (context, index) {
                  final livre = livresDisponibles[index];
                  return ListTile(
                    leading: Icon(Icons.book, color: Colors.green),
                    title: Text(livre.titre),
                    subtitle: Text('${livre.auteur} - ${livre.anneePublication}'),
                    onTap: () {
                      setState(() {
                        _livreSelectionne = livre;
                      });
                      Navigator.pop(context);
                    },
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Nouvel Emprunt'),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    _buildLivreSelection(),
                    SizedBox(height: 20),
                    _buildEmprunteurField(),
                    SizedBox(height: 16),
                    _buildDureeField(),
                    SizedBox(height: 30),
                    _buildInfoEmprunt(),
                    SizedBox(height: 30),
                    _buildCreateButton(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildLivreSelection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Livre à emprunter *',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            SizedBox(height: 12),
            if (_livreSelectionne != null)
              _buildLivreInfo()
            else
              _buildAucunLivreSelectionne(),
            SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _showLivreSelectionDialog,
              icon: Icon(Icons.search),
              label: Text('CHOISIR UN LIVRE'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLivreInfo() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        border: Border.all(color: Colors.green),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.book, color: Colors.green),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _livreSelectionne!.titre,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '${_livreSelectionne!.auteur} - ${_livreSelectionne!.anneePublication}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                SizedBox(height: 4),
                Text(
                  'ISBN: ${_livreSelectionne!.isbn}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          Icon(Icons.check_circle, color: Colors.green),
        ],
      ),
    );
  }

  Widget _buildAucunLivreSelectionne() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        border: Border.all(color: Colors.orange),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: Colors.orange),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Aucun livre sélectionné',
              style: TextStyle(color: Colors.orange[800]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmprunteurField() {
    return TextFormField(
      controller: _emprunteurController,
      decoration: InputDecoration(
        labelText: 'Nom de l\'emprunteur *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person),
        hintText: 'Ex: Jean Dupont',
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Veuillez saisir le nom de l\'emprunteur';
        }
        return null;
      },
    );
  }

  Widget _buildDureeField() {
    return TextFormField(
      controller: _dureeController,
      decoration: InputDecoration(
        labelText: 'Durée de l\'emprunt (jours) *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.calendar_today),
        suffixText: 'jours',
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Veuillez saisir une durée';
        }
        final duree = int.tryParse(value);
        if (duree == null || duree <= 0) {
          return 'Durée invalide';
        }
        if (duree > 365) {
          return 'Durée trop longue (max 365 jours)';
        }
        return null;
      },
    );
  }

  Widget _buildInfoEmprunt() {
    if (_livreSelectionne == null || _dureeController.text.isEmpty) {
      return SizedBox();
    }

    final duree = int.tryParse(_dureeController.text) ?? 0;
    final dateRetour = DateTime.now().add(Duration(days: duree));

    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Récapitulatif de l\'emprunt',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            SizedBox(height: 12),
            _buildRecapRow('Livre', _livreSelectionne!.titre),
            _buildRecapRow('Emprunteur', _emprunteurController.text),
            _buildRecapRow('Date d\'emprunt', _formatDate(DateTime.now())),
            _buildRecapRow('Date de retour prévue', _formatDate(dateRetour)),
            _buildRecapRow('Durée', '$duree jours'),
          ],
        ),
      ),
    );
  }

  Widget _buildRecapRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 150,
            child: Text(
              '$label :',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildCreateButton() {
    final isFormValide = _livreSelectionne != null && 
                        _emprunteurController.text.isNotEmpty && 
                        _dureeController.text.isNotEmpty;

    return ElevatedButton(
      onPressed: isFormValide && !_isLoading ? _creerEmprunt : null,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 16),
        backgroundColor: isFormValide ? Colors.green : Colors.grey,
      ),
      child: _isLoading
          ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              'CRÉER L\'EMPRUNT',
              style: TextStyle(fontSize: 16, color: Colors.white),
            ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}