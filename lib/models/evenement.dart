class Evenement {
  String id;
  String titre;
  String description;
  DateTime dateDebut;
  DateTime dateFin;
  String lieu;
  String type; // Entraînement, Compétition, Tournoi, Réunion, Social
  List<String> sportsConcernes;
  int placesMax;
  List<String> participantsIds;
  String organisateurId;
  String statut; // Planifié, Confirmé, En cours, Terminé, Annulé
  String? imageUrl;
  double? prixParticipation;
  String niveauRequis; // Tous, Débutant, Intermédiaire, Confirmé
  String? informationsComplementaires;
  bool inscriptionRequise;
  DateTime? dateLimiteInscription;
  
  Evenement({
    required this.id,
    required this.titre,
    required this.description,
    required this.dateDebut,
    required this.dateFin,
    required this.lieu,
    required this.type,
    required this.sportsConcernes,
    required this.placesMax,
    required this.participantsIds,
    required this.organisateurId,
    required this.statut,
    this.imageUrl,
    this.prixParticipation,
    required this.niveauRequis,
    this.informationsComplementaires,
    this.inscriptionRequise = true,
    this.dateLimiteInscription,
  });

  Map<String, dynamic> toMap() {
    return {
      'titre': titre,
      'description': description,
      'dateDebut': dateDebut.millisecondsSinceEpoch,
      'dateFin': dateFin.millisecondsSinceEpoch,
      'lieu': lieu,
      'type': type,
      'sportsConcernes': sportsConcernes,
      'placesMax': placesMax,
      'participantsIds': participantsIds,
      'organisateurId': organisateurId,
      'statut': statut,
      'imageUrl': imageUrl,
      'prixParticipation': prixParticipation,
      'niveauRequis': niveauRequis,
      'informationsComplementaires': informationsComplementaires,
      'inscriptionRequise': inscriptionRequise,
      'dateLimiteInscription': dateLimiteInscription?.millisecondsSinceEpoch,
    };
  }

  factory Evenement.fromMap(String id, Map<String, dynamic> map) {
    return Evenement(
      id: id,
      titre: map['titre'] ?? '',
      description: map['description'] ?? '',
      dateDebut: DateTime.fromMillisecondsSinceEpoch(map['dateDebut']),
      dateFin: DateTime.fromMillisecondsSinceEpoch(map['dateFin']),
      lieu: map['lieu'] ?? '',
      type: map['type'] ?? 'Entraînement',
      sportsConcernes: List<String>.from(map['sportsConcernes'] ?? []),
      placesMax: map['placesMax'] ?? 0,
      participantsIds: List<String>.from(map['participantsIds'] ?? []),
      organisateurId: map['organisateurId'] ?? '',
      statut: map['statut'] ?? 'Planifié',
      imageUrl: map['imageUrl'],
      prixParticipation: map['prixParticipation']?.toDouble(),
      niveauRequis: map['niveauRequis'] ?? 'Tous',
      informationsComplementaires: map['informationsComplementaires'],
      inscriptionRequise: map['inscriptionRequise'] ?? true,
      dateLimiteInscription: map['dateLimiteInscription'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dateLimiteInscription'])
          : null,
    );
  }

  // Propriétés calculées
  int get placesRestantes => placesMax - participantsIds.length;
  bool get estComplet => participantsIds.length >= placesMax;
  bool get estPasse => dateFin.isBefore(DateTime.now());
  bool get estEnCours => DateTime.now().isAfter(dateDebut) && DateTime.now().isBefore(dateFin);
  bool get estAVenir => dateDebut.isAfter(DateTime.now());
  bool get inscriptionsOuvertes {
    if (!inscriptionRequise) return true;
    if (dateLimiteInscription != null) {
      return DateTime.now().isBefore(dateLimiteInscription!);
    }
    return estAVenir && !estComplet;
  }

  // Méthodes utilitaires
  bool peutParticiper(String membreId) {
    return !participantsIds.contains(membreId) && 
           !estComplet && 
           !estPasse && 
           inscriptionsOuvertes;
  }

  bool ajouterParticipant(String membreId) {
    if (peutParticiper(membreId)) {
      participantsIds.add(membreId);
      return true;
    }
    return false;
  }

  bool retirerParticipant(String membreId) {
    return participantsIds.remove(membreId);
  }

  String get duree {
    final duree = dateFin.difference(dateDebut);
    if (duree.inDays > 0) {
      return '${duree.inDays} jour${duree.inDays > 1 ? 's' : ''}';
    } else if (duree.inHours > 0) {
      return '${duree.inHours} heure${duree.inHours > 1 ? 's' : ''}';
    } else {
      return '${duree.inMinutes} minute${duree.inMinutes > 1 ? 's' : ''}';
    }
  }
}