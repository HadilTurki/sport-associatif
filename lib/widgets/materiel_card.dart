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

  Future<void> loadEvenements() async {
    _isLoading = true;
    notifyListeners();

    try {
      _evenements = await _firestoreService.getEvenements();
      _applyFilters();
    } catch (e) {
      print('Erreur chargement événements: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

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

  void _applyFilters() {
    _filteredEvenements = _evenements.where((evenement) {
      bool matchesSearch = evenement.titre.toLowerCase().contains(_searchQuery) ||
          evenement.description.toLowerCase().contains(_searchQuery);
      
      bool matchesType = _selectedType == 'Tous' || 
          evenement.type == _selectedType;
      
      bool matchesSport = _selectedSport == 'Tous' || 
          evenement.sportsConcernes.contains(_selectedSport);
      
      return matchesSearch && matchesType && matchesSport;
    }).toList();
    
    notifyListeners();
  }

  Future<bool> addEvenement(Evenement evenement) async {
    try {
      await _firestoreService.addEvenement(evenement);
      await loadEvenements();
      return true;
    } catch (e) {
      print('Erreur ajout événement: $e');
      return false;
    }
  }

  List<Evenement> getEvenementsAVenir() {
    return _evenements.where((e) => e.dateDebut.isAfter(DateTime.now())).toList();
  }

  List<Evenement> getEvenementsEnCours() {
    return _evenements.where((e) => 
        e.dateDebut.isBefore(DateTime.now()) && e.dateFin.isAfter(DateTime.now())).toList();
  }

  List<Evenement> getEvenementsPasses() {
    return _evenements.where((e) => e.dateFin.isBefore(DateTime.now())).toList();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedType = 'Tous';
    _selectedSport = 'Tous';
    _applyFilters();
  }
}