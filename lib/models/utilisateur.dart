class Utilisateur {
  String uid;
  String email;
  String nom;
  String? telephone;
  RoleUtilisateur role;
  DateTime dateInscription;
  DateTime? dateDerniereConnexion;
  bool estActif;
  String? photoUrl;

  Utilisateur({
    required this.uid,
    required this.email,
    required this.nom,
    this.telephone,
    required this.role,
    required this.dateInscription,
    this.dateDerniereConnexion,
    this.estActif = true,
    this.photoUrl,
  });

  bool get estAdmin => role == RoleUtilisateur.admin;
  bool get estMembre => role == RoleUtilisateur.membre;

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'nom': nom,
      'telephone': telephone,
      'role': role.toString().split('.').last,
      'dateInscription': dateInscription.millisecondsSinceEpoch,
      'dateDerniereConnexion': dateDerniereConnexion?.millisecondsSinceEpoch,
      'estActif': estActif,
      'photoUrl': photoUrl,
    };
  }

  factory Utilisateur.fromMap(Map<String, dynamic> map) {
    return Utilisateur(
      uid: map['uid'],
      email: map['email'],
      nom: map['nom'],
      telephone: map['telephone'],
      role: RoleUtilisateur.fromString(map['role']),
      dateInscription: DateTime.fromMillisecondsSinceEpoch(map['dateInscription']),
      dateDerniereConnexion: map['dateDerniereConnexion'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['dateDerniereConnexion'])
          : null,
      estActif: map['estActif'] ?? true,
      photoUrl: map['photoUrl'],
    );
  }
}

enum RoleUtilisateur {
  membre,
  admin;

  static RoleUtilisateur fromString(String role) {
    switch (role) {
      case 'admin':
        return RoleUtilisateur.admin;
      case 'membre':
      default:
        return RoleUtilisateur.membre;
    }
  }

  String get displayName {
    switch (this) {
      case RoleUtilisateur.admin:
        return 'Administrateur';
      case RoleUtilisateur.membre:
        return 'Membre';
    }
  }
}