import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../services/scan_service.dart';
import '../models/materiel.dart';

class MaterielController with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final ScanService _scanService = ScanService();
  
  List<Materiel> _materiels = [];
  List<Materiel> _filteredMateriels = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedCategory = 'Tous';
  String _selectedSport = 'Tous';

  List<Materiel> get materiels => _filteredMateriels;
  List<Materiel> get allMateriels => _materiels;
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;
  String get selectedSport => _selectedSport;
  ScanService get scanService => _scanService;

  // Catégories et sports disponibles
  final List<String> categories = ['Tous', 'Équipement', 'Vêtement', 'Accessoire', 'Electronique'];
  final List<String> sports = ['Tous', 'Football', 'Basketball', 'Tennis', 'Randonnée', 'Natation'];

  MaterielController() {
    loadMateriels();
  }

  // Charger tous les matériels
  Future<void> loadMateriels() async {
    _isLoading = true;
    notifyListeners();

    try {
      _materiels = await _firestoreService.getMaterielList();
      _applyFilters();
    } catch (e) {
      print('❌ Erreur chargement matériels: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Stream pour les mises à jour en temps réel
  Stream<List<Materiel>> getMaterielStream() {
    return _firestoreService.getMaterielStream();
  }

  // Recherche
  void setSearchQuery(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void setSelectedSport(String sport) {
    _selectedSport = sport;
    _applyFilters();
  }

  // Appliquer les filtres
  void _applyFilters() {
    _filteredMateriels = _materiels.where((materiel) {
      bool matchesSearch = materiel.nom.toLowerCase().contains(_searchQuery) ||
          materiel.description.toLowerCase().contains(_searchQuery) ||
          materiel.reference.toLowerCase().contains(_searchQuery);
      
      bool matchesCategory = _selectedCategory == 'Tous' || 
          materiel.categorie == _selectedCategory;
      
      bool matchesSport = _selectedSport == 'Tous' || 
          materiel.sports.contains(_selectedSport);
      
      return matchesSearch && matchesCategory && matchesSport;
    }).toList();
    
    notifyListeners();
  }

  // Ajouter un matériel
  Future<bool> addMateriel(Materiel materiel) async {
    try {
      await _firestoreService.addMateriel(materiel);
      await loadMateriels();
      return true;
    } catch (e) {
      print('❌ Erreur ajout matériel: $e');
      return false;
    }
  }

  // Mettre à jour un matériel
  Future<bool> updateMateriel(Materiel materiel) async {
    try {
      await _firestoreService.updateMateriel(materiel);
      await loadMateriels();
      return true;
    } catch (e) {
      print('❌ Erreur mise à jour matériel: $e');
      return false;
    }
  }

  // Supprimer un matériel
  Future<bool> deleteMateriel(String id) async {
    try {
      await _firestoreService.deleteMateriel(id);
      await loadMateriels();
      return true;
    } catch (e) {
      print('❌ Erreur suppression matériel: $e');
      return false;
    }
  }

  // Obtenir un matériel par ID
  Materiel? getMaterielById(String id) {
    try {
      return _materiels.firstWhere((materiel) => materiel.id == id);
    } catch (e) {
      return null;
    }
  }

  // Obtenir les matériels par sport
  List<Materiel> getMaterielsBySport(String sport) {
    return _materiels.where((materiel) => materiel.sports.contains(sport)).toList();
  }

  // Obtenir les matériels disponibles
  List<Materiel> getMaterielsDisponibles() {
    return _materiels.where((materiel) => materiel.disponible && materiel.estEmpruntable).toList();
  }

  // Obtenir les matériels en maintenance
  List<Materiel> getMaterielsEnMaintenance() {
    return _materiels.where((materiel) => materiel.etat == 'En réparation').toList();
  }

  // Marquer un matériel comme indisponible
  Future<bool> markAsUnavailable(String materielId) async {
    try {
      final materiel = getMaterielById(materielId);
      if (materiel != null) {
        final updatedMateriel = materiel.copyWith(disponible: false);
        return await updateMateriel(updatedMateriel);
      }
      return false;
    } catch (e) {
      print('❌ Erreur marquer indisponible: $e');
      return false;
    }
  }

  // Marquer un matériel comme disponible
  Future<bool> markAsAvailable(String materielId) async {
    try {
      final materiel = getMaterielById(materielId);
      if (materiel != null) {
        final updatedMateriel = materiel.copyWith(disponible: true);
        return await updateMateriel(updatedMateriel);
      }
      return false;
    } catch (e) {
      print('❌ Erreur marquer disponible: $e');
      return false;
    }
  }

  // Réinitialiser les filtres
  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = 'Tous';
    _selectedSport = 'Tous';
    _applyFilters();
  }

  // Statistiques
  Map<String, int> getStats() {
    return {
      'total': _materiels.length,
      'disponibles': _materiels.where((m) => m.disponible).length,
      'en_maintenance': _materiels.where((m) => m.etat == 'En réparation').length,
      'par_categorie': _groupByCategory(),
    };
  }

  int _groupByCategory() {
    final categoriesCount = <String, int>{};
    for (var materiel in _materiels) {
      categoriesCount[materiel.categorie] = (categoriesCount[materiel.categorie] ?? 0) + 1;
    }
    return categoriesCount.length;
  }
}