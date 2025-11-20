class Message {
  String id;
  String expediteurId;
  String destinataireId; // Pour les messages privés
  String? groupeId; // Pour les messages de groupe
  String contenu;
  DateTime dateEnvoi;
  String type; // texte, image, document, systeme
  String? urlFichier;
  String statut; // envoyé, livré, lu
  String? reponseA; // ID du message auquel on répond
  List<String>? piecesJointes;
  bool? estMessageSysteme;
  
  Message({
    required this.id,
    required this.expediteurId,
    required this.destinataireId,
    this.groupeId,
    required this.contenu,
    required this.dateEnvoi,
    required this.type,
    this.urlFichier,
    required this.statut,
    this.reponseA,
    this.piecesJointes,
    this.estMessageSysteme = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'expediteurId': expediteurId,
      'destinataireId': destinataireId,
      'groupeId': groupeId,
      'contenu': contenu,
      'dateEnvoi': dateEnvoi.millisecondsSinceEpoch,
      'type': type,
      'urlFichier': urlFichier,
      'statut': statut,
      'reponseA': reponseA,
      'piecesJointes': piecesJointes,
      'estMessageSysteme': estMessageSysteme,
    };
  }

  factory Message.fromMap(String id, Map<String, dynamic> map) {
    return Message(
      id: id,
      expediteurId: map['expediteurId'] ?? '',
      destinataireId: map['destinataireId'] ?? '',
      groupeId: map['groupeId'],
      contenu: map['contenu'] ?? '',
      dateEnvoi: DateTime.fromMillisecondsSinceEpoch(map['dateEnvoi']),
      type: map['type'] ?? 'texte',
      urlFichier: map['urlFichier'],
      statut: map['statut'] ?? 'envoyé',
      reponseA: map['reponseA'],
      piecesJointes: List<String>.from(map['piecesJointes'] ?? []),
      estMessageSysteme: map['estMessageSysteme'] ?? false,
    );
  }

  // Propriétés calculées
  bool get estMessagePrive => groupeId == null;
  bool get estMessageGroupe => groupeId != null;
  bool get estLu => statut == 'lu';
  bool get estLivre => statut == 'livré';
  bool get estEnvoye => statut == 'envoyé';
  bool get estUneReponse => reponseA != null;
  
  String get heureEnvoi {
    final now = DateTime.now();
    final difference = now.difference(dateEnvoi);
    
    if (difference.inMinutes < 1) return 'À l\'instant';
    if (difference.inMinutes < 60) return 'Il y a ${difference.inMinutes} min';
    if (difference.inHours < 24) return 'Il y a ${difference.inHours} h';
    if (difference.inDays < 7) return 'Il y a ${difference.inDays} j';
    
    return 'Le ${dateEnvoi.day}/${dateEnvoi.month}/${dateEnvoi.year}';
  }

  bool get contientPieceJointe => piecesJointes != null && piecesJointes!.isNotEmpty;

  // Méthodes utilitaires
  void marquerCommeLu() {
    if (!estLu) {
      statut = 'lu';
    }
  }

  void marquerCommeLivre() {
    if (!estLivre && !estLu) {
      statut = 'livré';
    }
  }

  bool estExpire() {
    // Un message système peut expirer après un certain temps
    if (estMessageSysteme == true) {
      final expiration = dateEnvoi.add(const Duration(days: 30));
      return DateTime.now().isAfter(expiration);
    }
    return false;
  }

  String get typeIcon {
    switch (type) {
      case 'image': return '🖼️';
      case 'document': return '📎';
      case 'systeme': return '⚙️';
      default: return '💬';
    }
  }
}