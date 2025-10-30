import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/utilisateur.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream de l'utilisateur actuel
  Stream<Utilisateur?> get utilisateurActuel {
    return _auth.authStateChanges().asyncMap((user) {
      if (user != null) {
        return _getUtilisateurFromFirestore(user.uid);
      }
      return null;
    });
  }

  // Récupérer l'utilisateur depuis Firestore
  Future<Utilisateur?> _getUtilisateurFromFirestore(String uid) async {
    try {
      final doc = await _firestore.collection('utilisateurs').doc(uid).get();
      if (doc.exists) {
        return Utilisateur.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      print('Erreur récupération utilisateur: $e');
      return null;
    }
  }

  // Inscription simplifiée sans vérification d'email préalable
  Future<Utilisateur?> inscrire({
    required String email,
    required String password,
    required String nom,
    required String telephone,
    RoleUtilisateur role = RoleUtilisateur.membre,
  }) async {
    try {
      // Créer directement l'utilisateur - Firebase gérera l'erreur si l'email existe
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Créer le profil utilisateur dans Firestore
      final utilisateur = Utilisateur(
        uid: userCredential.user!.uid,
        email: email,
        nom: nom,
        telephone: telephone,
        role: role,
        dateInscription: DateTime.now(),
        dateDerniereConnexion: DateTime.now(),
      );

      await _firestore
          .collection('utilisateurs')
          .doc(userCredential.user!.uid)
          .set(utilisateur.toMap());

      return utilisateur;
    } on FirebaseAuthException catch (e) {
      // Gérer les erreurs spécifiques à Firebase Auth
      print('Erreur Firebase Auth: ${e.code} - ${e.message}');
      rethrow;
    } catch (e) {
      print('Erreur inscription: $e');
      rethrow;
    }
  }

  // Connexion
  Future<Utilisateur?> connecter({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Mettre à jour la date de dernière connexion
      await _firestore
          .collection('utilisateurs')
          .doc(userCredential.user!.uid)
          .update({
        'dateDerniereConnexion': DateTime.now().millisecondsSinceEpoch,
      });

      return await _getUtilisateurFromFirestore(userCredential.user!.uid);
    } catch (e) {
      print('Erreur connexion: $e');
      rethrow;
    }
  }

  // Déconnexion
  Future<void> deconnecter() async {
    await _auth.signOut();
  }

  // Réinitialiser le mot de passe
  Future<void> reinitialiserMotDePasse(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // Mettre à jour le profil
  Future<void> mettreAJourProfil({
    required String uid,
    String? nom,
    String? telephone,
    String? photoUrl,
  }) async {
    final updateData = <String, dynamic>{};
    
    if (nom != null) updateData['nom'] = nom;
    if (telephone != null) updateData['telephone'] = telephone;
    if (photoUrl != null) updateData['photoUrl'] = photoUrl;

    await _firestore
        .collection('utilisateurs')
        .doc(uid)
        .update(updateData);
  }

  // Changer le rôle d'un utilisateur (admin seulement)
  Future<void> changerRoleUtilisateur({
    required String uid,
    required RoleUtilisateur nouveauRole,
  }) async {
    await _firestore
        .collection('utilisateurs')
        .doc(uid)
        .update({
          'role': nouveauRole.toString().split('.').last,
        });
  }

  // Vérifier si un utilisateur existe dans Firestore (alternative)
  Future<bool> verifierUtilisateurExiste(String email) async {
    try {
      final query = await _firestore
          .collection('utilisateurs')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      
      return query.docs.isNotEmpty;
    } catch (e) {
      print('Erreur vérification utilisateur: $e');
      return false;
    }
  }
}