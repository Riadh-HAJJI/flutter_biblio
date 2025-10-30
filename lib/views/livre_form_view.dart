import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io'; // Ajout pour File

import '../controllers/livre_controller.dart';
import '../models/livre.dart';

class LivreFormView extends StatefulWidget {
  final Livre? livre;

  const LivreFormView({Key? key, this.livre}) : super(key: key);

  @override
  _LivreFormViewState createState() => _LivreFormViewState();
}

class _LivreFormViewState extends State<LivreFormView> {
  final _formKey = GlobalKey<FormState>();
  final LivreController _controller = LivreController();
  final ImagePicker _imagePicker = ImagePicker(); // Ajouté
  
  // Contrôleurs pour les champs de texte
  final _titreController = TextEditingController();
  final _auteurController = TextEditingController();
  final _isbnController = TextEditingController();
  final _anneeController = TextEditingController();
  final _imageUrlController = TextEditingController();
  
  // Variables pour la gestion d'image
  XFile? _imageFile; // Fichier image sélectionné
  bool _estDisponible = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    
    // Pré-remplir les champs si on modifie un livre existant
    if (widget.livre != null) {
      _titreController.text = widget.livre!.titre;
      _auteurController.text = widget.livre!.auteur;
      _isbnController.text = widget.livre!.isbn;
      _anneeController.text = widget.livre!.anneePublication.toString();
      _imageUrlController.text = widget.livre!.imageUrl ?? '';
      _estDisponible = widget.livre!.estDisponible;
    }
  }

  @override
  void dispose() {
    _titreController.dispose();
    _auteurController.dispose();
    _isbnController.dispose();
    _anneeController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  // MÉTHODE POUR SÉLECTIONNER L'IMAGE
  Future<void> _selectImage() async {
    final action = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.photo_library),
              title: Text('Galerie'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: Icon(Icons.photo_camera),
              title: Text('Appareil photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (action != null) {
      try {
        final XFile? image = await _imagePicker.pickImage(
          source: action,
          maxWidth: 800,
          maxHeight: 800,
          imageQuality: 80,
        );
        
        if (image != null) {
          setState(() {
            _imageFile = image;
            _imageUrlController.clear(); // Effacer l'URL si fichier sélectionné
          });
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la sélection: $e')),
        );
      }
    }
  }

  Future<void> _sauvegarderLivre() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        String? imageUrlFinal = _imageUrlController.text.trim();
        
        // TODO: Upload l'image si fichier sélectionné
        if (_imageFile != null && imageUrlFinal.isEmpty) {
          // imageUrlFinal = await _uploadImage(_imageFile!);
          // Pour l'instant, on garde seulement l'URL
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Fonction upload image à implémenter')),
          );
        }

        final livre = Livre(
          id: widget.livre?.id,
          titre: _titreController.text.trim(),
          auteur: _auteurController.text.trim(),
          isbn: _isbnController.text.trim(),
          anneePublication: int.parse(_anneeController.text.trim()),
          estDisponible: _estDisponible,
          imageUrl: imageUrlFinal.isEmpty ? null : imageUrlFinal,
        );

        if (widget.livre == null) {
          await _controller.ajouterLivre(livre);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Livre ajouté avec succès!')),
          );
        } else {
          await _controller.modifierLivre(livre);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Livre modifié avec succès!')),
          );
        }

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.livre == null ? 'Ajouter un livre' : 'Modifier le livre'),
        actions: [
          if (widget.livre != null)
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: _showDeleteDialog,
            ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    _buildImagePreview(),
                    SizedBox(height: 20),
                    _buildTitreField(),
                    SizedBox(height: 16),
                    _buildAuteurField(),
                    SizedBox(height: 16),
                    _buildIsbnField(),
                    SizedBox(height: 16),
                    _buildAnneeField(),
                    SizedBox(height: 16),
                    _buildImageUrlField(),
                    SizedBox(height: 16),
                    _buildDisponibiliteSwitch(),
                    SizedBox(height: 30),
                    _buildSaveButton(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildImagePreview() {
    return GestureDetector(
      onTap: _selectImage,
      child: Center(
        child: Container(
          width: 120,
          height: 160,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: _getImageWidget(),
        ),
      ),
    );
  }

  Widget _getImageWidget() {
    // Afficher l'image sélectionnée depuis l'appareil
    if (_imageFile != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(_imageFile!.path),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildPlaceholder();
          },
        ),
      );
    }
    
    // Afficher l'image depuis l'URL
    final imageUrl = _imageUrlController.text.trim();
    if (imageUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildPlaceholder();
          },
        ),
      );
    }
    
    // Afficher le placeholder
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.photo_library, size: 40, color: Colors.grey),
        SizedBox(height: 8),
        Text('Cliquer pour ajouter\nune image', 
            style: TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center),
      ],
    );
  }

  Widget _buildImageUrlField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _imageUrlController,
          decoration: InputDecoration(
            labelText: 'URL de l\'image (optionnel)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.link),
            suffixIcon: _imageUrlController.text.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear),
                    onPressed: () {
                      setState(() {
                        _imageUrlController.clear();
                      });
                    },
                  )
                : null,
          ),
          onChanged: (value) {
            setState(() {
              if (value.isNotEmpty) _imageFile = null;
            });
          },
        ),
        SizedBox(height: 8),
        Text(
          'OU',
          style: TextStyle(color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _selectImage,
          icon: Icon(Icons.upload_file),
          label: Text('Sélectionner une image depuis l\'appareil'),
        ),
      ],
    );
  }

  Widget _buildTitreField() {
    return TextFormField(
      controller: _titreController,
      decoration: InputDecoration(
        labelText: 'Titre *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.title),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Veuillez saisir un titre';
        }
        return null;
      },
    );
  }

  Widget _buildAuteurField() {
    return TextFormField(
      controller: _auteurController,
      decoration: InputDecoration(
        labelText: 'Auteur *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Veuillez saisir un auteur';
        }
        return null;
      },
    );
  }

  Widget _buildIsbnField() {
    return TextFormField(
      controller: _isbnController,
      decoration: InputDecoration(
        labelText: 'ISBN *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.confirmation_number),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Veuillez saisir un ISBN';
        }
        return null;
      },
    );
  }

  Widget _buildAnneeField() {
    return TextFormField(
      controller: _anneeController,
      decoration: InputDecoration(
        labelText: 'Année de publication *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.calendar_today),
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Veuillez saisir une année';
        }
        final annee = int.tryParse(value);
        if (annee == null) {
          return 'Veuillez saisir une année valide';
        }
        if (annee < 1000 || annee > DateTime.now().year + 1) {
          return 'Année invalide';
        }
        return null;
      },
    );
  }

  Widget _buildDisponibiliteSwitch() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.inventory_2, color: Colors.blue),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                'Livre disponible',
                style: TextStyle(fontSize: 16),
              ),
            ),
            Switch(
              value: _estDisponible,
              onChanged: (value) {
                setState(() {
                  _estDisponible = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _sauvegarderLivre,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 16),
      ),
      child: _isLoading
          ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              widget.livre == null ? 'AJOUTER LE LIVRE' : 'MODIFIER LE LIVRE',
              style: TextStyle(fontSize: 16),
            ),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Supprimer le livre'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${widget.livre!.titre}" ? Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _controller.supprimerLivre(widget.livre!.id!);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Livre supprimé avec succès!')),
              );
              Navigator.pop(context);
            },
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}