class Emprunt {
  String? id;
  String livreId;
  String livreTitre;
  String emprunteur;
  DateTime dateEmprunt;
  DateTime dateRetourPrevue;
  DateTime? dateRetourEffective;
  bool estRendu;

  Emprunt({
    this.id,
    required this.livreId,
    required this.livreTitre,
    required this.emprunteur,
    required this.dateEmprunt,
    required this.dateRetourPrevue,
    this.dateRetourEffective,
    this.estRendu = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'livreId': livreId,
      'livreTitre': livreTitre,
      'emprunteur': emprunteur,
      'dateEmprunt': dateEmprunt.millisecondsSinceEpoch,
      'dateRetourPrevue': dateRetourPrevue.millisecondsSinceEpoch,
      'dateRetourEffective': dateRetourEffective?.millisecondsSinceEpoch,
      'estRendu': estRendu,
    };
  }

  factory Emprunt.fromMap(String id, Map<String, dynamic> map) {
    return Emprunt(
      id: id,
      livreId: map['livreId'] ?? '',
      livreTitre: map['livreTitre'] ?? '',
      emprunteur: map['emprunteur'] ?? '',
      dateEmprunt: DateTime.fromMillisecondsSinceEpoch(map['dateEmprunt']),
      dateRetourPrevue: DateTime.fromMillisecondsSinceEpoch(map['dateRetourPrevue']),
      dateRetourEffective: map['dateRetourEffective'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['dateRetourEffective'])
          : null,
      estRendu: map['estRendu'] ?? false,
    );
  }
}