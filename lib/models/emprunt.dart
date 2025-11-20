class Emprunt {
  String id;
  String materielId;
  String membreId;
  DateTime dateEmprunt;
  DateTime dateRetourPrevue;
  DateTime? dateRetourEffective;
  String statut; // En attente, Validé, En cours, Retourné, En retard, Annulé
  String? notes;
  String? qrCodeEmprunt;
  bool prolongationDemandee;
  DateTime? dateProlongationDemandee;
  int? dureeProlongation; // en jours
  
  Emprunt({
    required this.id,
    required this.materielId,
    required this.membreId,
    required this.dateEmprunt,
    required this.dateRetourPrevue,
    this.dateRetourEffective,
    required this.statut,
    this.notes,
    this.qrCodeEmprunt,
    this.prolongationDemandee = false,
    this.dateProlongationDemandee,
    this.dureeProlongation,
  });

  Map<String, dynamic> toMap() {
    return {
      'materielId': materielId,
      'membreId': membreId,
      'dateEmprunt': dateEmprunt.millisecondsSinceEpoch,
      'dateRetourPrevue': dateRetourPrevue.millisecondsSinceEpoch,
      'dateRetourEffective': dateRetourEffective?.millisecondsSinceEpoch,
      'statut': statut,
      'notes': notes,
      'qrCodeEmprunt': qrCodeEmprunt,
      'prolongationDemandee': prolongationDemandee,
      'dateProlongationDemandee': dateProlongationDemandee?.millisecondsSinceEpoch,
      'dureeProlongation': dureeProlongation,
    };
  }

  factory Emprunt.fromMap(String id, Map<String, dynamic> map) {
    return Emprunt(
      id: id,
      materielId: map['materielId'] ?? '',
      membreId: map['membreId'] ?? '',
      dateEmprunt: DateTime.fromMillisecondsSinceEpoch(map['dateEmprunt']),
      dateRetourPrevue: DateTime.fromMillisecondsSinceEpoch(map['dateRetourPrevue']),
      dateRetourEffective: map['dateRetourEffective'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dateRetourEffective'])
          : null,
      statut: map['statut'] ?? 'En attente',
      notes: map['notes'],
      qrCodeEmprunt: map['qrCodeEmprunt'],
      prolongationDemandee: map['prolongationDemandee'] ?? false,
      dateProlongationDemandee: map['dateProlongationDemandee'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dateProlongationDemandee'])
          : null,
      dureeProlongation: map['dureeProlongation'],
    );
  }

  // Propriétés calculées
  bool get estEnRetard => dateRetourPrevue.isBefore(DateTime.now()) && statut == 'En cours';
  bool get estTermine => statut == 'Retourné';
  bool get estEnCours => statut == 'En cours';
  bool get estEnAttente => statut == 'En attente';
  
  int get dureeEffective {
    if (dateRetourEffective != null) {
      return dateRetourEffective!.difference(dateEmprunt).inDays;
    }
    return DateTime.now().difference(dateEmprunt).inDays;
  }

  int get joursRestants {
    final maintenant = DateTime.now();
    if (maintenant.isAfter(dateRetourPrevue)) {
      return 0;
    }
    return dateRetourPrevue.difference(maintenant).inDays;
  }

  bool get peutEtreProlonge {
    return estEnCours && 
           !prolongationDemandee && 
           joursRestants <= 2 && 
           !estEnRetard;
  }

  // Méthodes utilitaires
  void demanderProlongation(int jours) {
    if (peutEtreProlonge) {
      prolongationDemandee = true;
      dateProlongationDemandee = DateTime.now();
      dureeProlongation = jours;
    }
  }

  void approuverProlongation() {
    if (prolongationDemandee && dureeProlongation != null) {
      dateRetourPrevue = dateRetourPrevue.add(Duration(days: dureeProlongation!));
      prolongationDemandee = false;
      dureeProlongation = null;
    }
  }
}