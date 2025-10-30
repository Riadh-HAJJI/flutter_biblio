import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ProfileView extends StatefulWidget {
  @override
  _ProfileViewState createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _telephoneController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _chargerDonneesUtilisateur();
  }

  void _chargerDonneesUtilisateur() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final utilisateur = authProvider.utilisateurActuelValue; // CHANGEMENT: utiliser utilisateurActuelValue
    
    if (utilisateur != null) {
      _nomController.text = utilisateur.nom;
      _telephoneController.text = utilisateur.telephone ?? '';
    }
  }

  Future<void> _sauvegarderProfil() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      final success = await authProvider.mettreAJourProfil(
        nom: _nomController.text.trim(),
        telephone: _telephoneController.text.trim(),
      );

      if (success) {
        setState(() {
          _isEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Profil mis à jour avec succès!')),
        );
      }
    }
  }

  void _annulerEdition() {
    _chargerDonneesUtilisateur();
    setState(() {
      _isEditing = false;
    });
  }

  @override
  void dispose() {
    _nomController.dispose();
    _telephoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final utilisateur = authProvider.utilisateurActuelValue; // CHANGEMENT: utiliser utilisateurActuelValue

    if (utilisateur == null) {
      return Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: Text('Mon Profil'),
            floating: true,
            actions: [
              if (!_isEditing)
                IconButton(
                  icon: Icon(Icons.edit),
                  onPressed: () {
                    setState(() {
                      _isEditing = true;
                    });
                  },
                ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildProfileHeader(utilisateur),
                  SizedBox(height: 24),
                  _buildProfileForm(utilisateur),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(utilisateur) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blue[100],
              child: Icon(
                Icons.person,
                size: 40,
                color: Colors.blue,
              ),
            ),
            SizedBox(height: 16),
            Text(
              utilisateur.nom,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              utilisateur.email,
              style: TextStyle(
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 8),
            Chip(
              label: Text(
                utilisateur.role.displayName,
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: utilisateur.estAdmin ? Colors.red : Colors.blue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileForm(utilisateur) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informations Personnelles',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          TextFormField(
            controller: _nomController,
            decoration: InputDecoration(
              labelText: 'Nom complet',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
            enabled: _isEditing,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Veuillez saisir votre nom';
              }
              return null;
            },
          ),
          SizedBox(height: 16),
          TextFormField(
            controller: _telephoneController,
            decoration: InputDecoration(
              labelText: 'Téléphone',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.phone),
            ),
            enabled: _isEditing,
            keyboardType: TextInputType.phone,
          ),
          SizedBox(height: 16),
          TextFormField(
            initialValue: utilisateur.email,
            decoration: InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.email),
            ),
            enabled: false,
          ),
          SizedBox(height: 16),
          TextFormField(
            initialValue: 'Membre depuis ${_formatDate(utilisateur.dateInscription)}',
            decoration: InputDecoration(
              labelText: 'Date d\'inscription',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.calendar_today),
            ),
            enabled: false,
          ),
          if (_isEditing) ...[
            SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _annulerEdition,
                    child: Text('ANNULER'),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _sauvegarderProfil,
                    child: Text('SAUVEGARDER'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}