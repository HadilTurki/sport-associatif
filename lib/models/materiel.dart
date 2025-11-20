class Materiel {
  String id;
  String nom;
  String categorie; // Équipement, Vêtement, Accessoire, Electronique
  String description;
  String etat; // Neuf, Bon, Usé, En réparation
  bool disponible;
  String imageUrl;
  List<String> sports; // [football, tennis, randonnée]
  DateTime dateAcquisition;
  String reference;
  double? prix;
  String? qrCode;
  int? dureeEmpruntMax; // en jours
  
  Materiel({
    required this.id,
    required this.nom,
    required this.categorie,
    required this.description,
    required this.etat,
    required this.disponible,
    required this.imageUrl,
    required this.sports,
    required this.dateAcquisition,
    required this.reference,
    this.prix,
    this.qrCode,
    this.dureeEmpruntMax = 7,
  });

  // Convertir en Map pour Firebase
  Map<String, dynamic> toMap() {
    return {
      'nom': nom,
      'categorie': categorie,
      'description': description,
      'etat': etat,
      'disponible': disponible,
      'imageUrl': imageUrl,
      'sports': sports,
      'dateAcquisition': dateAcquisition.millisecondsSinceEpoch,
      'reference': reference,
      'prix': prix,
      'qrCode': qrCode,
      'dureeEmpruntMax': dureeEmpruntMax,
    };
  }

  // Créer depuis Firebase
  factory Materiel.fromMap(String id, Map<String, dynamic> map) {
    return Materiel(
      id: id,
      nom: map['nom'] ?? '',
      categorie: map['categorie'] ?? 'Équipement',
      description: map['description'] ?? '',
      etat: map['etat'] ?? 'Bon',
      disponible: map['disponible'] ?? true,
      imageUrl: map['imageUrl'] ?? '',
      sports: List<String>.from(map['sports'] ?? []),
      dateAcquisition: map['dateAcquisition'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['dateAcquisition'])
          : DateTime.now(),
      reference: map['reference'] ?? '',
      prix: map['prix']?.toDouble(),
      qrCode: map['qrCode'],
      dureeEmpruntMax: map['dureeEmpruntMax'] ?? 7,
    );
  }

  // Copier avec modifications
  Materiel copyWith({
    String? id,
    String? nom,
    String? categorie,
    String? description,
    String? etat,
    bool? disponible,
    String? imageUrl,
    List<String>? sports,
    DateTime? dateAcquisition,
    String? reference,
    double? prix,
    String? qrCode,
    int? dureeEmpruntMax,
  }) {
    return Materiel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      categorie: categorie ?? this.categorie,
      description: description ?? this.description,
      etat: etat ?? this.etat,
      disponible: disponible ?? this.disponible,
      imageUrl: imageUrl ?? this.imageUrl,
      sports: sports ?? this.sports,
      dateAcquisition: dateAcquisition ?? this.dateAcquisition,
      reference: reference ?? this.reference,
      prix: prix ?? this.prix,
      qrCode: qrCode ?? this.qrCode,
      dureeEmpruntMax: dureeEmpruntMax ?? this.dureeEmpruntMax,
    );
  }

  // Méthodes utilitaires
  bool get estEmpruntable => disponible && etat != 'En réparation';
  
  String get etatEmoji {
    switch (etat) {
      case 'Neuf': return '🆕';
      case 'Bon': return '✅';
      case 'Usé': return '⚠️';
      case 'En réparation': return '🔧';
      default: return '❓';
    }
  }
}