import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';
import '../models/utilisateur.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  Utilisateur? _utilisateurActuel;
  bool _isLoading = false;
  String? _errorMessage;

  // CHANGEMENT : Retourner un Stream au lieu d'une valeur simple
  Stream<Utilisateur?> get utilisateurActuel => _authService.utilisateurActuel;
  
  // Garder le getter simple pour un accès direct si besoin
  Utilisateur? get utilisateurActuelValue => _utilisateurActuel;
  
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get estConnecte => _utilisateurActuel != null;
  bool get estAdmin => _utilisateurActuel?.estAdmin ?? false;
  bool get estMembre => _utilisateurActuel?.estMembre ?? false;

  AuthProvider() {
    // Écouter les changements d'authentification et mettre à jour l'état local
    _authService.utilisateurActuel.listen((utilisateur) {
      _utilisateurActuel = utilisateur;
      notifyListeners();
    });
  }

  // Inscription
  Future<bool> inscrire({
    required String email,
    required String password,
    required String nom,
    required String telephone,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      final utilisateur = await _authService.inscrire(
        email: email,
        password: password,
        nom: nom,
        telephone: telephone,
      );

      _utilisateurActuel = utilisateur;
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setLoading(false);
      _setError(_getErrorMessage(e));
      return false;
    }
  }

  // Connexion
  Future<bool> connecter({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      final utilisateur = await _authService.connecter(
        email: email,
        password: password,
      );

      _utilisateurActuel = utilisateur;
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setLoading(false);
      _setError(_getErrorMessage(e));
      return false;
    }
  }

  // Déconnexion
  Future<void> deconnecter() async {
    try {
      _setLoading(true);
      await _authService.deconnecter();
      _utilisateurActuel = null;
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setLoading(false);
      _setError(_getErrorMessage(e));
    }
  }

  // Réinitialiser le mot de passe
  Future<bool> reinitialiserMotDePasse(String email) async {
    try {
      _setLoading(true);
      _setError(null);
      
      await _authService.reinitialiserMotDePasse(email);
      
      _setLoading(false);
      return true;
    } catch (e) {
      _setLoading(false);
      _setError(_getErrorMessage(e));
      return false;
    }
  }

  // Mettre à jour le profil
  Future<bool> mettreAJourProfil({
    String? nom,
    String? telephone,
    String? photoUrl,
  }) async {
    try {
      if (_utilisateurActuel == null) return false;

      _setLoading(true);
      _setError(null);

      await _authService.mettreAJourProfil(
        uid: _utilisateurActuel!.uid,
        nom: nom,
        telephone: telephone,
        photoUrl: photoUrl,
      );

      // Mettre à jour localement
      if (nom != null) {
        _utilisateurActuel = _utilisateurActuel!.copyWith(nom: nom);
      }
      if (telephone != null) {
        _utilisateurActuel = _utilisateurActuel!.copyWith(telephone: telephone);
      }
      if (photoUrl != null) {
        _utilisateurActuel = _utilisateurActuel!.copyWith(photoUrl: photoUrl);
      }

      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setLoading(false);
      _setError(_getErrorMessage(e));
      return false;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  String _getErrorMessage(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'Cette adresse email est déjà utilisée.';
        case 'invalid-email':
          return 'Adresse email invalide.';
        case 'operation-not-allowed':
          return 'Opération non autorisée.';
        case 'weak-password':
          return 'Le mot de passe est trop faible.';
        case 'user-disabled':
          return 'Ce compte a été désactivé.';
        case 'user-not-found':
          return 'Aucun compte trouvé avec cette adresse email.';
        case 'wrong-password':
          return 'Mot de passe incorrect.';
        case 'too-many-requests':
          return 'Trop de tentatives. Veuillez réessayer plus tard.';
        default:
          return 'Une erreur est survenue: ${error.message}';
      }
    }
    return error.toString();
  }

  void clearError() {
    _setError(null);
  }
}

// Extension pour copier l'utilisateur
extension UtilisateurCopyWith on Utilisateur {
  Utilisateur copyWith({
    String? nom,
    String? telephone,
    String? photoUrl,
  }) {
    return Utilisateur(
      uid: uid,
      email: email,
      nom: nom ?? this.nom,
      telephone: telephone ?? this.telephone,
      role: role,
      dateInscription: dateInscription,
      dateDerniereConnexion: dateDerniereConnexion,
      estActif: estActif,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}