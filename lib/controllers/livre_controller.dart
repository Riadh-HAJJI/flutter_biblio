import '../models/livre.dart';
import '../services/firestore_service.dart';

class LivreController {
  final FirestoreService _firestoreService = FirestoreService();

  Stream<List<Livre>> getLivres() {
    return _firestoreService.getLivresStream().map((snapshot) =>
        snapshot.docs.map((doc) => Livre.fromMap(doc.id, doc.data() as Map<String, dynamic>)).toList());
  }

  Future<void> ajouterLivre(Livre livre) async {
    await _firestoreService.ajouterLivre(livre.toMap());
  }

  Future<void> modifierLivre(Livre livre) async {
    if (livre.id != null) {
      await _firestoreService.modifierLivre(livre.id!, livre.toMap());
    }
  }

  Future<void> supprimerLivre(String id) async {
    await _firestoreService.supprimerLivre(id);
  }
}