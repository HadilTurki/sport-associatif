class Reservation {
  String id;
  String materielId;
  String membreId;
  DateTime dateReservation;
  DateTime dateDebutPrevue;
  DateTime dateFinPrevue;
  String statut; // En attente, Confirmée, Annulée, Expirée
  String? notes;
  DateTime? dateConfirmation;
  String? confirmePar; // ID de l'admin qui a confirmé
  String? raisonAnnulation;
  bool notificationEnvoyee;
  
  Reservation({
    required this.id,
    required this.materielId,
    required this.membreId,
    required this.dateReservation,
    required this.dateDebutPrevue,
    required this.dateFinPrevue,
    required this.statut,
    this.notes,
    this.dateConfirmation,
    this.confirmePar,
    this.raisonAnnulation,
    this.notificationEnvoyee = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'materielId': materielId,
      'membreId': membreId,
      'dateReservation': dateReservation.millisecondsSinceEpoch,
      'dateDebutPrevue': dateDebutPrevue.millisecondsSinceEpoch,
      'dateFinPrevue': dateFinPrevue.millisecondsSinceEpoch,
      'statut': statut,
      'notes': notes,
      'dateConfirmation': dateConfirmation?.millisecondsSinceEpoch,
      'confirmePar': confirmePar,
      'raisonAnnulation': raisonAnnulation,
      'notificationEnvoyee': notificationEnvoyee,
    };
  }

  factory Reservation.fromMap(String id, Map<String, dynamic> map) {
    return Reservation(
      id: id,
      materielId: map['materielId'] ?? '',
      membreId: map['membreId'] ?? '',
      dateReservation: DateTime.fromMillisecondsSinceEpoch(map['dateReservation']),
      dateDebutPrevue: DateTime.fromMillisecondsSinceEpoch(map['dateDebutPrevue']),
      dateFinPrevue: DateTime.fromMillisecondsSinceEpoch(map['dateFinPrevue']),
      statut: map['statut'] ?? 'En attente',
      notes: map['notes'],
      dateConfirmation: map['dateConfirmation'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dateConfirmation'])
          : null,
      confirmePar: map['confirmePar'],
      raisonAnnulation: map['raisonAnnulation'],
      notificationEnvoyee: map['notificationEnvoyee'] ?? false,
    );
  }

  // Propriétés calculées
  bool get estEnAttente => statut == 'En attente';
  bool get estConfirmee => statut == 'Confirmée';
  bool get estAnnulee => statut == 'Annulée';
  bool get estExpiree => statut == 'Expirée';
  bool get estActive => estConfirmee && dateDebutPrevue.isBefore(DateTime.now()) && dateFinPrevue.isAfter(DateTime.now());
  
  int get dureeReservationJours => dateFinPrevue.difference(dateDebutPrevue).inDays;
  
  bool get peutEtreConfirmee => estEnAttente && dateDebutPrevue.isAfter(DateTime.now());
  
  bool get peutEtreAnnulee => !estAnnulee && !estExpiree && (estEnAttente || (estConfirmee && dateDebutPrevue.isAfter(DateTime.now())));
  
  bool get estEnConflit {
    // Vérifie si la réservation chevauche avec la période actuelle
    final maintenant = DateTime.now();
    return dateDebutPrevue.isBefore(maintenant) && dateFinPrevue.isAfter(maintenant);
  }

  // Méthodes utilitaires
  void confirmer(String adminId) {
    if (peutEtreConfirmee) {
      statut = 'Confirmée';
      dateConfirmation = DateTime.now();
      confirmePar = adminId;
    }
  }

  void annuler(String raison) {
    if (peutEtreAnnulee) {
      statut = 'Annulée';
      raisonAnnulation = raison;
    }
  }

  void marquerCommeExpiree() {
    if (estEnAttente && dateDebutPrevue.isBefore(DateTime.now())) {
      statut = 'Expirée';
    }
  }

  bool chevaucheAvec(DateTime debut, DateTime fin) {
    return (dateDebutPrevue.isBefore(fin) && dateFinPrevue.isAfter(debut));
  }
}