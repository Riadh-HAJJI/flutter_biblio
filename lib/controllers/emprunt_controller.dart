import '../models/emprunt.dart';
import '../services/firestore_service.dart';

class EmpruntController {
  final FirestoreService _firestoreService = FirestoreService();

  Stream<List<Emprunt>> getEmpruntsEnCours() {
    return _firestoreService.getEmpruntsEnCours().map((snapshot) =>
        snapshot.docs.map((doc) => Emprunt.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList());
  }

  Future<void> emprunterLivre({
    required String livreId,
    required String livreTitre,
    required String emprunteur,
    required int dureeJours,
  }) async {
    final now = DateTime.now();
    final emprunt = Emprunt(
      livreId: livreId,
      livreTitre: livreTitre,
      emprunteur: emprunteur,
      dateEmprunt: now,
      dateRetourPrevue: now.add(Duration(days: dureeJours)),
    );

    final batch = _firestoreService.livresCollection.firestore.batch();
    
    // Ajouter l'emprunt
    final empruntRef = _firestoreService.empruntsCollection.doc();
    batch.set(empruntRef, emprunt.toMap());
    
    // Marquer le livre comme indisponible
    batch.update(_firestoreService.livresCollection.doc(livreId), {
      'estDisponible': false,
    });
    
    await batch.commit();
  }

  Future<void> rendreLivre(String empruntId, String livreId) async {
    await _firestoreService.rendreLivre(empruntId, livreId);
  }
}