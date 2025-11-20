import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/emprunt.dart';

class EmpruntController with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  
  List<Emprunt> _emprunts = [];
  bool _isLoading = false;

  List<Emprunt> get emprunts => _emprunts;
  bool get isLoading => _isLoading;

  Future<void> loadEmprunts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _emprunts = await _firestoreService.getAllEmprunts();
    } catch (e) {
      print('Erreur chargement emprunts: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<List<Emprunt>> loadEmpruntsByMembre(String membreId) async {
    try {
      return await _firestoreService.getEmpruntsByMembre(membreId);
    } catch (e) {
      print('Erreur chargement emprunts membre: $e');
      return [];
    }
  }

  Future<bool> addEmprunt(Emprunt emprunt) async {
    try {
      await _firestoreService.addEmprunt(emprunt);
      await loadEmprunts();
      return true;
    } catch (e) {
      print('Erreur ajout emprunt: $e');
      return false;
    }
  }

  Future<bool> updateEmprunt(Emprunt emprunt) async {
    try {
      await _firestoreService.updateEmprunt(emprunt);
      await loadEmprunts();
      return true;
    } catch (e) {
      print('Erreur mise à jour emprunt: $e');
      return false;
    }
  }

  Stream<List<Emprunt>> getEmpruntsStreamByMembre(String membreId) {
    return _firestoreService.getEmpruntsStreamByMembre(membreId);
  }
}