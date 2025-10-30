import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get livresCollection => _firestore.collection('livres');
  CollectionReference get empruntsCollection => _firestore.collection('emprunts');

  // CRUD pour les livres
  Future<void> ajouterLivre(Map<String, dynamic> livre) {
    return livresCollection.add(livre);
  }

  Future<void> modifierLivre(String id, Map<String, dynamic> livre) {
    return livresCollection.doc(id).update(livre);
  }

  Future<void> supprimerLivre(String id) {
    return livresCollection.doc(id).delete();
  }

  Stream<QuerySnapshot> getLivresStream() {
    return livresCollection.orderBy('titre').snapshots();
  }

  // CRUD pour les emprunts
  Future<void> ajouterEmprunt(Map<String, dynamic> emprunt) {
    return empruntsCollection.add(emprunt);
  }

  Future<void> rendreLivre(String empruntId, String livreId) {
    final batch = _firestore.batch();
    
    // Marquer l'emprunt comme rendu
    batch.update(empruntsCollection.doc(empruntId), {
      'estRendu': true,
      'dateRetourEffective': DateTime.now().millisecondsSinceEpoch,
    });
    
    // Remettre le livre comme disponible
    batch.update(livresCollection.doc(livreId), {
      'estDisponible': true,
    });
    
    return batch.commit();
  }

  Stream<QuerySnapshot> getEmpruntsEnCours() {
    return empruntsCollection
        .where('estRendu', isEqualTo: false)
        .orderBy('dateRetourPrevue')
        .snapshots();
  }
}