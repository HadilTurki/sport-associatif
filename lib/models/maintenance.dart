class Maintenance {
  String id;
  String materielId;
  String technicienId;
  DateTime dateDebut;
  DateTime dateFinPrevue;
  DateTime? dateFinReelle;
  String type; // Réparation, Révision, Nettoyage, Contrôle, Calibration
  String description;
  double cout;
  String statut; // Planifiée, En cours, Terminée, Annulée
  String? notes;
  List<String> piecesUtilisees;
  String? rapportMaintenance;
  int? priorite; // 1: Haute, 2: Moyenne, 3: Basse
  
  Maintenance({
    required this.id,
    required this.materielId,
    required this.technicienId,
    required this.dateDebut,
    required this.dateFinPrevue,
    this.dateFinReelle,
    required this.type,
    required this.description,
    required this.cout,
    required this.statut,
    this.notes,
    required this.piecesUtilisees,
    this.rapportMaintenance,
    this.priorite = 2,
  });

  Map<String, dynamic> toMap() {
    return {
      'materielId': materielId,
      'technicienId': technicienId,
      'dateDebut': dateDebut.millisecondsSinceEpoch,
      'dateFinPrevue': dateFinPrevue.millisecondsSinceEpoch,
      'dateFinReelle': dateFinReelle?.millisecondsSinceEpoch,
      'type': type,
      'description': description,
      'cout': cout,
      'statut': statut,
      'notes': notes,
      'piecesUtilisees': piecesUtilisees,
      'rapportMaintenance': rapportMaintenance,
      'priorite': priorite,
    };
  }

  factory Maintenance.fromMap(String id, Map<String, dynamic> map) {
    return Maintenance(
      id: id,
      materielId: map['materielId'] ?? '',
      technicienId: map['technicienId'] ?? '',
      dateDebut: DateTime.fromMillisecondsSinceEpoch(map['dateDebut']),
      dateFinPrevue: DateTime.fromMillisecondsSinceEpoch(map['dateFinPrevue']),
      dateFinReelle: map['dateFinReelle'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dateFinReelle'])
          : null,
      type: map['type'] ?? 'Réparation',
      description: map['description'] ?? '',
      cout: map['cout']?.toDouble() ?? 0.0,
      statut: map['statut'] ?? 'Planifiée',
      notes: map['notes'],
      piecesUtilisees: List<String>.from(map['piecesUtilisees'] ?? []),
      rapportMaintenance: map['rapportMaintenance'],
      priorite: map['priorite'] ?? 2,
    );
  }

  // Propriétés calculées
  bool get estEnRetard => dateFinPrevue.isBefore(DateTime.now()) && statut != 'Terminée';
  bool get estEnCours => statut == 'En cours';
  bool get estTerminee => statut == 'Terminée';
  
  int get dureeEstimeeJours => dateFinPrevue.difference(dateDebut).inDays;
  int? get dureeReelleJours => dateFinReelle != null 
      ? dateFinReelle!.difference(dateDebut).inDays 
      : null;

  int get joursRetard {
    if (!estEnRetard) return 0;
    return DateTime.now().difference(dateFinPrevue).inDays;
  }

  String get niveauPriorite {
    switch (priorite) {
      case 1: return 'Haute';
      case 2: return 'Moyenne';
      case 3: return 'Basse';
      default: return 'Moyenne';
    }
  }

  // Méthodes utilitaires
  void demarrerMaintenance() {
    if (statut == 'Planifiée') {
      statut = 'En cours';
      dateDebut = DateTime.now();
    }
  }

  void terminerMaintenance(String rapport) {
    if (statut == 'En cours') {
      statut = 'Terminée';
      dateFinReelle = DateTime.now();
      rapportMaintenance = rapport;
    }
  }
}