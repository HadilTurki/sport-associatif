class MembreSportif {
  String uid;
  String nom;
  String email;
  String telephone;
  DateTime dateAdhesion;
  List<String> sportsPratiques;
  int nbEmpruntsEnCours;
  String niveau; // Débutant, Intermédiaire, Confirmé
  String statut; // Actif, Suspendu, En attente
  String role; // membre, admin, responsable
  String? photoUrl;
  List<String>? materielsFavoris;
  int? limiteEmprunts;
  
  MembreSportif({
    required this.uid,
    required this.nom,
    required this.email,
    required this.telephone,
    required this.dateAdhesion,
    required this.sportsPratiques,
    required this.nbEmpruntsEnCours,
    required this.niveau,
    required this.statut,
    required this.role,
    this.photoUrl,
    this.materielsFavoris,
    this.limiteEmprunts = 3,
  });

  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'email': email,
      'telephone': telephone,
      'dateAdhesion': dateAdhesion.millisecondsSinceEpoch,
      'sportsPratiques': sportsPratiques,
      'nbEmpruntsEnCours': nbEmpruntsEnCours,
      'niveau': niveau,
      'statut': statut,
      'role': role,
      'photoUrl': photoUrl,
      'materielsFavoris': materielsFavoris,
      'limiteEmprunts': limiteEmprunts,
    };
  }

  factory MembreSportif.fromMap(String uid, Map<String, dynamic> map) {
    return MembreSportif(
      uid: uid,
      nom: map['nom'] ?? '',
      email: map['email'] ?? '',
      telephone: map['telephone'] ?? '',
      dateAdhesion: map['dateAdhesion'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dateAdhesion'])
          : DateTime.now(),
      sportsPratiques: List<String>.from(map['sportsPratiques'] ?? []),
      nbEmpruntsEnCours: map['nbEmpruntsEnCours'] ?? 0,
      niveau: map['niveau'] ?? 'Débutant',
      statut: map['statut'] ?? 'En attente',
      role: map['role'] ?? 'membre',
      photoUrl: map['photoUrl'],
      materielsFavoris: List<String>.from(map['materielsFavoris'] ?? []),
      limiteEmprunts: map['limiteEmprunts'] ?? 3,
    );
  }

  // Propriétés calculées
  bool get estActif => statut == 'Actif';
  bool get estAdmin => role == 'admin';
  bool get estResponsable => role == 'responsable';
  bool get peutEmprunter => estActif && nbEmpruntsEnCours < (limiteEmprunts ?? 3);
  
  int get empruntsRestants => (limiteEmprunts ?? 3) - nbEmpruntsEnCours;

  // Méthodes utilitaires
  bool aFavori(String materielId) {
    return materielsFavoris?.contains(materielId) ?? false;
  }

  void ajouterFavori(String materielId) {
    materielsFavoris ??= [];
    if (!materielsFavoris!.contains(materielId)) {
      materielsFavoris!.add(materielId);
    }
  }

  void retirerFavori(String materielId) {
    materielsFavoris?.remove(materielId);
  }
  // Ajoutez cette méthode à la classe MembreSportif
MembreSportif copyWith({
  String? nom,
  String? telephone,
  List<String>? sportsPratiques,
  String? niveau,
  String? statut,
  String? role,
  String? photoUrl,
  int? nbEmpruntsEnCours,
}) {
  return MembreSportif(
    uid: uid,
    nom: nom ?? this.nom,
    email: email,
    telephone: telephone ?? this.telephone,
    dateAdhesion: dateAdhesion,
    sportsPratiques: sportsPratiques ?? this.sportsPratiques,
    nbEmpruntsEnCours: nbEmpruntsEnCours ?? this.nbEmpruntsEnCours,
    niveau: niveau ?? this.niveau,
    statut: statut ?? this.statut,
    role: role ?? this.role,
    photoUrl: photoUrl ?? this.photoUrl,
    materielsFavoris: materielsFavoris,
    limiteEmprunts: limiteEmprunts,
  );
}
}