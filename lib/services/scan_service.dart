import 'package:flutter/material.dart';
import '../models/materiel.dart';
import '../models/emprunt.dart';

class ScanService {
  // Service de scan simulé (sans camera pour l'instant)

  // Scanner un QR code pour un matériel (simulation)
  Future<Materiel?> scanMateriel(BuildContext context) async {
    // Simulation d'un scan réussi après 2 secondes
    await Future.delayed(const Duration(seconds: 2));
    
    // Retourne un matériel simulé
    return Materiel(
      id: 'mat_001',
      nom: 'Ballon de Football',
      categorie: 'Équipement',
      description: 'Ballon de football professionnel taille 5',
      etat: 'Bon',
      disponible: true,
      imageUrl: '',
      sports: ['Football'],
      dateAcquisition: DateTime.now(),
      reference: 'BALL_FOOT_001',
    );
  }

  // Scanner un QR code pour un emprunt (simulation)
  Future<Emprunt?> scanEmprunt(BuildContext context) async {
    // Simulation de scan d'emprunt
    await Future.delayed(const Duration(seconds: 2));
    
    return Emprunt(
      id: 'emp_001',
      materielId: 'mat_001',
      membreId: 'user_001',
      dateEmprunt: DateTime.now(),
      dateRetourPrevue: DateTime.now().add(const Duration(days: 7)),
      statut: 'En cours',
    );
  }

  // Générer un code pour un matériel (simulation QR code)
  String generateMaterielCode(Materiel materiel) {
    return 'MAT-${materiel.id}-${materiel.reference}';
  }

  // Générer un code pour un emprunt (simulation QR code)
  String generateEmpruntCode(Emprunt emprunt) {
    return 'EMP-${emprunt.id}-${emprunt.materielId}';
  }

  // Valider un code scanné
  ScanResult validateCode(String code) {
    try {
      final parts = code.split('-');
      
      if (parts.length < 2) {
        return ScanResult(type: ScanType.invalid, data: null);
      }
      
      final type = parts[0];
      final id = parts[1];
      
      switch (type) {
        case 'MAT':
          return ScanResult(
            type: ScanType.materiel,
            data: {
              'id': id,
              'reference': parts.length > 2 ? parts[2] : '',
            },
          );
        case 'EMP':
          return ScanResult(
            type: ScanType.emprunt,
            data: {
              'id': id,
              'materielId': parts.length > 2 ? parts[2] : '',
            },
          );
        default:
          return ScanResult(type: ScanType.invalid, data: null);
      }
    } catch (e) {
      print('❌ Erreur validation code: $e');
      return ScanResult(type: ScanType.invalid, data: null);
    }
  }

  // Traiter un emprunt via code
  Future<bool> processEmpruntScan(String code, String membreId) async {
    final result = validateCode(code);
    
    if (result.type == ScanType.materiel && result.data != null) {
      final materielId = result.data!['id'];
      print('✅ Emprunt initié pour le matériel: $materielId');
      
      // Simulation de création d'emprunt
      await Future.delayed(const Duration(seconds: 1));
      return true;
    }
    
    return false;
  }

  // Traiter un retour via code
  Future<bool> processRetourScan(String code) async {
    final result = validateCode(code);
    
    if (result.type == ScanType.emprunt && result.data != null) {
      final empruntId = result.data!['id'];
      print('✅ Retour traité pour l\'emprunt: $empruntId');
      
      // Simulation de traitement de retour
      await Future.delayed(const Duration(seconds: 1));
      return true;
    }
    
    return false;
  }

  // Simuler un scan manuel (pour le développement)
  Future<String?> simulateManualScan(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        String scannedCode = '';
        
        return AlertDialog(
          title: const Text('Scanner un code'),
          content: TextField(
            onChanged: (value) => scannedCode = value,
            decoration: const InputDecoration(
              hintText: 'Entrez le code scanné',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(scannedCode),
              child: const Text('Valider'),
            ),
          ],
        );
      },
    );
    
    return result;
  }
}

class ScanResult {
  final ScanType type;
  final Map<String, String>? data;

  ScanResult({required this.type, required this.data});
}

enum ScanType {
  materiel,
  emprunt,
  invalid,
}