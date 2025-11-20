import 'package:flutter/material.dart';
import '../models/emprunt.dart';
import '../models/reservation.dart';
import '../models/evenement.dart';

class NotificationService {
  // Service de notification simplifié sans Firebase Messaging pour l'instant
  // On utilisera des notifications locales et des snackbars

  final BuildContext context;

  NotificationService(this.context);

  // === NOTIFICATIONS LOCALES SIMPLES ===

  // Afficher une notification de retard d'emprunt
  void showEmpruntRetardNotification(Emprunt emprunt) {
    _showSnackBar(
      '⏰ Retard d\'emprunt',
      'Votre emprunt est en retard. Merci de rapporter le matériel.',
      Colors.orange,
    );
  }

  // Afficher une notification de réservation confirmée
  void showReservationConfirmeeNotification(Reservation reservation) {
    _showSnackBar(
      '✅ Réservation confirmée',
      'Votre réservation a été confirmée. Récupérez le matériel aux dates prévues.',
      Colors.green,
    );
  }

  // Afficher un rappel d'événement
  void showRappelEvenementNotification(Evenement evenement) {
    _showSnackBar(
      '📅 Rappel événement',
      'L\'événement "${evenement.titre}" commence bientôt !',
      Colors.blue,
    );
  }

  // Afficher une notification de nouveau message
  void showNouveauMessageNotification(String expediteur, String message) {
    _showSnackBar(
      '💬 Nouveau message de $expediteur',
      message,
      Colors.purple,
    );
  }

  // Afficher une notification de maintenance
  void showMaintenanceNotification(String materielNom, DateTime date) {
    _showSnackBar(
      '🔧 Maintenance planifiée',
      'Le matériel "$materielNom" sera en maintenance le ${_formatDate(date)}',
      Colors.orange,
    );
  }

  // Afficher une notification de succès
  void showSuccessNotification(String titre, String message) {
    _showSnackBar(
      '✅ $titre',
      message,
      Colors.green,
    );
  }

  // Afficher une notification d'erreur
  void showErrorNotification(String titre, String message) {
    _showSnackBar(
      '❌ $titre',
      message,
      Colors.red,
    );
  }

  // Afficher une notification d'information
  void showInfoNotification(String titre, String message) {
    _showSnackBar(
      'ℹ️ $titre',
      message,
      Colors.blue,
    );
  }

  // Afficher une notification d'avertissement
  void showWarningNotification(String titre, String message) {
    _showSnackBar(
      '⚠️ $titre',
      message,
      Colors.orange,
    );
  }

  // Méthode privée pour afficher les snackbars
  void _showSnackBar(String titre, String message, Color couleur) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: couleur,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              titre,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  // Afficher une dialog de confirmation
  Future<bool> showConfirmationDialog(String titre, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(titre),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Confirmer'),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  // Afficher une dialog d'information
  void showInfoDialog(String titre, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(titre),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  // Afficher une dialog de chargement
  void showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(width: 20),
                Text(message),
              ],
            ),
          ),
        );
      },
    );
  }

  // Cacher la dialog de chargement
  void hideLoadingDialog() {
    Navigator.of(context).pop();
  }

  // Afficher un toast (snackbar simple)
  void showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Formater la date
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}