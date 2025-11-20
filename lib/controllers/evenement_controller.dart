import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/evenement.dart';

class EvenementController with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<Evenement> _evenements = [];
  List<Evenement> _filteredEvenements = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedType = 'Tous';
  String _selectedSport = 'Tous';

  List<Evenement> get evenements => _filteredEvenements;
  bool get isLoading => _isLoading;
  String get selectedType => _selectedType;
  String get selectedSport => _selectedSport;

  final List<String> types = ['Tous', 'Entraînement', 'Compétition', 'Tournoi', 'Réunion'];
  final List<String> sports = ['Tous', 'Football', 'Basketball', 'Tennis', 'Randonnée', 'Natation'];

  EvenementController() {
    loadEvenements();
  }

  // Charger tous les événements
  Future<void> loadEvenements() async {
    _isLoading = true;
    notifyListeners();

    try {
      _evenements = await _firestoreService.getEvenements();
      _applyFilters();
    } catch (e) {
      print('❌ Erreur chargement événements: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Recherche et filtres
  void setSearchQuery(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
  }

  void setSelectedType(String type) {
    _selectedType = type;
    _applyFilters();
  }

  void setSelectedSport(String sport) {
    _selectedSport = sport;
    _applyFilters();
  }

  // Appliquer les filtres
  void _applyFilters() {
    _filteredEvenements = _evenements.where((evenement) {
      bool matchesSearch = evenement.titre.toLowerCase().contains(_searchQuery) ||
          evenement.description.toLowerCase().contains(_searchQuery) ||
          evenement.lieu.toLowerCase().contains(_searchQuery);
      
      bool matchesType = _selectedType == 'Tous' || 
          evenement.type == _selectedType;
      
      bool matchesSport = _selectedSport == 'Tous' || 
          evenement.sportsConcernes.contains(_selectedSport);
      
      return matchesSearch && matchesType && matchesSport;
    }).toList();
    
    notifyListeners();
  }

  // Créer un événement
  Future<bool> addEvenement(Evenement evenement) async {
    try {
      await _firestoreService.addEvenement(evenement);
      await loadEvenements();
      return true;
    } catch (e) {
      print('❌ Erreur ajout événement: $e');
      return false;
    }
  }

  // Mettre à jour un événement
  Future<bool> updateEvenement(Evenement evenement) async {
    try {
      await _firestoreService.updateEvenement(evenement);
      await loadEvenements();
      return true;
    } catch (e) {
      print('❌ Erreur mise à jour événement: $e');
      return false;
    }
  }

  // Ajouter un participant
  Future<bool> addParticipant(String evenementId, String membreId) async {
    try {
      await _firestoreService.addParticipantEvenement(evenementId, membreId);
      await loadEvenements();
      return true;
    } catch (e) {
      print('❌ Erreur ajout participant: $e');
      return false;
    }
  }

  // Retirer un participant
  Future<bool> removeParticipant(String evenementId, String membreId) async {
    try {
      await _firestoreService.removeParticipantEvenement(evenementId, membreId);
      await loadEvenements();
      return true;
    } catch (e) {
      print('❌ Erreur retrait participant: $e');
      return false;
    }
  }

  // Obtenir les événements à venir
  List<Evenement> getEvenementsAVenir() {
    return _evenements.where((e) => e.estAVenir).toList();
  }

  // Obtenir les événements en cours
  List<Evenement> getEvenementsEnCours() {
    return _evenements.where((e) => e.estEnCours).toList();
  }

  // Obtenir les événements passés
  List<Evenement> getEvenementsPasses() {
    return _evenements.where((e) => e.estPasse).toList();
  }

  // Obtenir les événements complets
  List<Evenement> getEvenementsComplets() {
    return _evenements.where((e) => e.estComplet).toList();
  }

  // Obtenir un événement par ID
  Evenement? getEvenementById(String id) {
    try {
      return _evenements.firstWhere((evenement) => evenement.id == id);
    } catch (e) {
      return null;
    }
  }

  // Vérifier si un membre participe à un événement
  bool isMembreInscrit(String evenementId, String membreId) {
    final evenement = getEvenementById(evenementId);
    return evenement?.participantsIds.contains(membreId) ?? false;
  }

  // Obtenir les événements d'un membre
  List<Evenement> getEvenementsByMembre(String membreId) {
    return _evenements.where((evenement) => 
      evenement.participantsIds.contains(membreId)
    ).toList();
  }

  // Annuler un événement
  Future<bool> annulerEvenement(String evenementId) async {
    try {
      final evenement = getEvenementById(evenementId);
      if (evenement != null) {
        final updatedEvenement = evenement.copyWith(statut: 'Annulé');
        return await updateEvenement(updatedEvenement);
      }
      return false;
    } catch (e) {
      print('❌ Erreur annulation événement: $e');
      return false;
    }
  }

  // Confirmer un événement
  Future<bool> confirmerEvenement(String evenementId) async {
    try {
      final evenement = getEvenementById(evenementId);
      if (evenement != null) {
        final updatedEvenement = evenement.copyWith(statut: 'Confirmé');
        return await updateEvenement(updatedEvenement);
      }
      return false;
    } catch (e) {
      print('❌ Erreur confirmation événement: $e');
      return false;
    }
  }

  // Stream pour les événements en temps réel
  Stream<List<Evenement>> getEvenementsStream() {
    return _firestoreService.getEvenementsStream();
  }

  // Réinitialiser les filtres
  void resetFilters() {
    _searchQuery = '';
    _selectedType = 'Tous';
    _selectedSport = 'Tous';
    _applyFilters();
  }

  // Statistiques
  Map<String, int> getStats() {
    return {
      'total': _evenements.length,
      'a_venir': getEvenementsAVenir().length,
      'en_cours': getEvenementsEnCours().length,
      'passes': getEvenementsPasses().length,
      'complets': getEvenementsComplets().length,
    };
  }
}