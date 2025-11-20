import 'package:flutter/material.dart';

class AuthController with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(Duration(seconds: 2));
    
    // Simulation de connexion
    if (email.isNotEmpty && password.isNotEmpty) {
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = "Email ou mot de passe invalide";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(Duration(seconds: 2));
    
    // Simulation d'inscription
    if (email.isNotEmpty && password.length >= 6) {
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _errorMessage = "Le mot de passe doit contenir au moins 6 caractères";
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}