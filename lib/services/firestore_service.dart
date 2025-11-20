import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/materiel.dart';
import '../models/membre_sportif.dart';
import '../models/emprunt.dart';
import '../models/reservation.dart';
import '../models/evenement.dart'; // Corrigé le nom
import '../models/maintenance.dart';
import '../models/message.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // === COLLECTIONS REFERENCES ===
  CollectionReference get materielCollection => _firestore.collection('materiel');
  CollectionReference get membresCollection => _firestore.collection('membres');
  CollectionReference get empruntsCollection => _firestore.collection('emprunts');
  CollectionReference get reservationsCollection => _firestore.collection('reservations');
  CollectionReference get evenementsCollection => _firestore.collection('evenements');
  CollectionReference get maintenanceCollection => _firestore.collection('maintenance');
  CollectionReference get messagesCollection => _firestore.collection('messages');

  // === MATÉRIEL ===
  Future<void> addMateriel(Materiel materiel) async {
    try {
      await materielCollection.doc(materiel.id).set(materiel.toMap());
      print('✅ Matériel ajouté: ${materiel.nom}');
    } catch (e) {
      print('❌ Erreur ajout matériel: $e');
      throw e;
    }
  }

  Future<List<Materiel>> getMaterielList() async {
    try {
      QuerySnapshot snapshot = await materielCollection.get();
      return snapshot.docs.map((doc) {
        return Materiel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('❌ Erreur récupération matériel: $e');
      return [];
    }
  }

  Future<Materiel?> getMateriel(String id) async {
    try {
      DocumentSnapshot doc = await materielCollection.doc(id).get();
      if (doc.exists) {
        return Materiel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('❌ Erreur récupération matériel $id: $e');
      return null;
    }
  }

  Future<void> updateMateriel(Materiel materiel) async {
    try {
      await materielCollection.doc(materiel.id).update(materiel.toMap());
      print('✅ Matériel mis à jour: ${materiel.nom}');
    } catch (e) {
      print('❌ Erreur mise à jour matériel: $e');
      throw e;
    }
  }

  Future<void> deleteMateriel(String id) async {
    try {
      await materielCollection.doc(id).delete();
      print('✅ Matériel supprimé: $id');
    } catch (e) {
      print('❌ Erreur suppression matériel: $e');
      throw e;
    }
  }

  // === MEMBRES ===
  Future<void> addMembre(MembreSportif membre) async {
    try {
      await membresCollection.doc(membre.uid).set(membre.toMap());
      print('✅ Membre ajouté: ${membre.nom}');
    } catch (e) {
      print('❌ Erreur ajout membre: $e');
      throw e;
    }
  }

  Future<MembreSportif?> getMembre(String uid) async {
    try {
      DocumentSnapshot doc = await membresCollection.doc(uid).get();
      if (doc.exists) {
        return MembreSportif.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('❌ Erreur récupération membre $uid: $e');
      return null;
    }
  }

  Future<void> updateMembre(MembreSportif membre) async {
    try {
      await membresCollection.doc(membre.uid).update(membre.toMap());
      print('✅ Membre mis à jour: ${membre.nom}');
    } catch (e) {
      print('❌ Erreur mise à jour membre: $e');
      throw e;
    }
  }

  Future<List<MembreSportif>> getAllMembres() async {
    try {
      QuerySnapshot snapshot = await membresCollection.get();
      return snapshot.docs.map((doc) {
        return MembreSportif.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('❌ Erreur récupération membres: $e');
      return [];
    }
  }

  // === EMPRUNTS ===
  Future<void> addEmprunt(Emprunt emprunt) async {
    try {
      await empruntsCollection.doc(emprunt.id).set(emprunt.toMap());
      print('✅ Emprunt ajouté: ${emprunt.id}');
    } catch (e) {
      print('❌ Erreur ajout emprunt: $e');
      throw e;
    }
  }

  Future<List<Emprunt>> getEmpruntsByMembre(String membreId) async {
    try {
      QuerySnapshot snapshot = await empruntsCollection
          .where('membreId', isEqualTo: membreId)
          .orderBy('dateEmprunt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        return Emprunt.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('❌ Erreur récupération emprunts membre: $e');
      return [];
    }
  }

  Future<List<Emprunt>> getAllEmprunts() async {
    try {
      QuerySnapshot snapshot = await empruntsCollection
          .orderBy('dateEmprunt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        return Emprunt.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('❌ Erreur récupération emprunts: $e');
      return [];
    }
  }

  Future<void> updateEmprunt(Emprunt emprunt) async {
    try {
      await empruntsCollection.doc(emprunt.id).update(emprunt.toMap());
      print('✅ Emprunt mis à jour: ${emprunt.id}');
    } catch (e) {
      print('❌ Erreur mise à jour emprunt: $e');
      throw e;
    }
  }

  // === RÉSERVATIONS ===
  Future<void> addReservation(Reservation reservation) async {
    try {
      await reservationsCollection.doc(reservation.id).set(reservation.toMap());
      print('✅ Réservation ajoutée: ${reservation.id}');
    } catch (e) {
      print('❌ Erreur ajout réservation: $e');
      throw e;
    }
  }

  Future<List<Reservation>> getReservationsByMembre(String membreId) async {
    try {
      QuerySnapshot snapshot = await reservationsCollection
          .where('membreId', isEqualTo: membreId)
          .orderBy('dateReservation', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        return Reservation.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('❌ Erreur récupération réservations membre: $e');
      return [];
    }
  }

  Future<List<Reservation>> getReservationsByMateriel(String materielId) async {
    try {
      QuerySnapshot snapshot = await reservationsCollection
          .where('materielId', isEqualTo: materielId)
          .orderBy('dateDebutPrevue', descending: false)
          .get();
      
      return snapshot.docs.map((doc) {
        return Reservation.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('❌ Erreur récupération réservations matériel: $e');
      return [];
    }
  }

  Future<void> updateReservation(Reservation reservation) async {
    try {
      await reservationsCollection.doc(reservation.id).update(reservation.toMap());
      print('✅ Réservation mise à jour: ${reservation.id}');
    } catch (e) {
      print('❌ Erreur mise à jour réservation: $e');
      throw e;
    }
  }

  // === ÉVÉNEMENTS ===
  Future<void> addEvenement(Evenement evenement) async { // Type corrigé
    try {
      await evenementsCollection.doc(evenement.id).set(evenement.toMap());
      print('✅ Événement ajouté: ${evenement.titre}');
    } catch (e) {
      print('❌ Erreur ajout événement: $e');
      throw e;
    }
  }

  Future<List<Evenement>> getEvenements() async { // Type corrigé
    try {
      QuerySnapshot snapshot = await evenementsCollection
          .orderBy('dateDebut', descending: false)
          .get();
      
      return snapshot.docs.map((doc) {
        return Evenement.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('❌ Erreur récupération événements: $e');
      return [];
    }
  }

  Future<Evenement?> getEvenement(String id) async { // Type corrigé
    try {
      DocumentSnapshot doc = await evenementsCollection.doc(id).get();
      if (doc.exists) {
        return Evenement.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('❌ Erreur récupération événement $id: $e');
      return null;
    }
  }

  Future<void> updateEvenement(Evenement evenement) async { // Type corrigé
    try {
      await evenementsCollection.doc(evenement.id).update(evenement.toMap());
      print('✅ Événement mis à jour: ${evenement.titre}');
    } catch (e) {
      print('❌ Erreur mise à jour événement: $e');
      throw e;
    }
  }

  Future<void> addParticipantEvenement(String evenementId, String membreId) async {
    try {
      await evenementsCollection.doc(evenementId).update({
        'participantsIds': FieldValue.arrayUnion([membreId])
      });
      print('✅ Participant ajouté à l\'événement');
    } catch (e) {
      print('❌ Erreur ajout participant: $e');
      throw e;
    }
  }

  Future<void> removeParticipantEvenement(String evenementId, String membreId) async {
    try {
      await evenementsCollection.doc(evenementId).update({
        'participantsIds': FieldValue.arrayRemove([membreId])
      });
      print('✅ Participant retiré de l\'événement');
    } catch (e) {
      print('❌ Erreur retrait participant: $e');
      throw e;
    }
  }

  // === MAINTENANCE ===
  Future<void> addMaintenance(Maintenance maintenance) async {
    try {
      await maintenanceCollection.doc(maintenance.id).set(maintenance.toMap());
      print('✅ Maintenance ajoutée: ${maintenance.id}');
    } catch (e) {
      print('❌ Erreur ajout maintenance: $e');
      throw e;
    }
  }

  Future<List<Maintenance>> getMaintenances() async {
    try {
      QuerySnapshot snapshot = await maintenanceCollection
          .orderBy('dateDebut', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        return Maintenance.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('❌ Erreur récupération maintenances: $e');
      return [];
    }
  }

  Future<void> updateMaintenance(Maintenance maintenance) async {
    try {
      await maintenanceCollection.doc(maintenance.id).update(maintenance.toMap());
      print('✅ Maintenance mise à jour: ${maintenance.id}');
    } catch (e) {
      print('❌ Erreur mise à jour maintenance: $e');
      throw e;
    }
  }

  // === MESSAGES ===
  Future<void> addMessage(Message message) async {
    try {
      await messagesCollection.doc(message.id).set(message.toMap());
      print('✅ Message envoyé: ${message.id}');
    } catch (e) {
      print('❌ Erreur envoi message: $e');
      throw e;
    }
  }

  Future<List<Message>> getMessagesBetweenUsers(String user1Id, String user2Id) async {
    try {
      QuerySnapshot snapshot = await messagesCollection
          .where('expediteurId', whereIn: [user1Id, user2Id])
          .where('destinataireId', whereIn: [user1Id, user2Id])
          .orderBy('dateEnvoi', descending: false)
          .get();
      
      return snapshot.docs.map((doc) {
        return Message.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    } catch (e) {
      print('❌ Erreur récupération messages: $e');
      return [];
    }
  }

  // === STREAMS POUR TEMPS RÉEL ===
  Stream<List<Materiel>> getMaterielStream() {
    return materielCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Materiel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Stream<List<Emprunt>> getEmpruntsStreamByMembre(String membreId) {
    return empruntsCollection
        .where('membreId', isEqualTo: membreId)
        .orderBy('dateEmprunt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Emprunt.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Stream<List<Evenement>> getEvenementsStream() { // Type corrigé
    return evenementsCollection
        .orderBy('dateDebut', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Evenement.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Stream<List<Message>> getMessagesStream(String user1Id, String user2Id) {
    return messagesCollection
        .where('expediteurId', whereIn: [user1Id, user2Id])
        .where('destinataireId', whereIn: [user1Id, user2Id])
        .orderBy('dateEnvoi', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Message.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }
}