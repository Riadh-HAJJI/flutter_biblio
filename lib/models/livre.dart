class Livre {
  String? id;
  String titre;
  String auteur;
  String isbn;
  int anneePublication;
  bool estDisponible;
  String? imageUrl;

  Livre({
    this.id,
    required this.titre,
    required this.auteur,
    required this.isbn,
    required this.anneePublication,
    this.estDisponible = true,
    this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'titre': titre,
      'auteur': auteur,
      'isbn': isbn,
      'anneePublication': anneePublication,
      'estDisponible': estDisponible,
      'imageUrl': imageUrl,
    };
  }

  factory Livre.fromMap(String id, Map<String, dynamic> map) {
    return Livre(
      id: id,
      titre: map['titre'] ?? '',
      auteur: map['auteur'] ?? '',
      isbn: map['isbn'] ?? '',
      anneePublication: map['anneePublication'] ?? 0,
      estDisponible: map['estDisponible'] ?? true,
      imageUrl: map['imageUrl'],
    );
  }
}