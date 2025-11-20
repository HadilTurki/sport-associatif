import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Uploader un fichier
  Future<String> uploadFile(File file, String path) async {
    try {
      print('📤 Upload du fichier: $path');
      Reference ref = _storage.ref().child(path);
      UploadTask uploadTask = ref.putFile(file);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();
      print('✅ Fichier uploadé: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      print('❌ Erreur upload fichier: $e');
      throw e;
    }
  }

  // Supprimer un fichier
  Future<void> deleteFile(String url) async {
    try {
      Reference ref = _storage.refFromURL(url);
      await ref.delete();
      print('✅ Fichier supprimé: $url');
    } catch (e) {
      print('❌ Erreur suppression fichier: $e');
      throw e;
    }
  }

  // Uploader une image de profil
  Future<String> uploadProfileImage(File image, String userId) async {
    String path = 'profile_images/$userId-${DateTime.now().millisecondsSinceEpoch}.jpg';
    return await uploadFile(image, path);
  }

  // Uploader une image de matériel
  Future<String> uploadMaterielImage(File image, String materielId) async {
    String path = 'materiel_images/$materielId-${DateTime.now().millisecondsSinceEpoch}.jpg';
    return await uploadFile(image, path);
  }

  // Uploader une image d'événement
  Future<String> uploadEvenementImage(File image, String evenementId) async {
    String path = 'evenement_images/$evenementId-${DateTime.now().millisecondsSinceEpoch}.jpg';
    return await uploadFile(image, path);
  }

  // Uploader un document
  Future<String> uploadDocument(File file, String fileName) async {
    String path = 'documents/$fileName-${DateTime.now().millisecondsSinceEpoch}';
    return await uploadFile(file, path);
  }

  // Obtenir l'URL d'un fichier sans upload
  Future<String> getFileUrl(String path) async {
    try {
      return await _storage.ref().child(path).getDownloadURL();
    } catch (e) {
      print('❌ Erreur récupération URL: $e');
      throw e;
    }
  }

  // Lister les fichiers d'un dossier
  Future<List<String>> listFiles(String path) async {
    try {
      ListResult result = await _storage.ref().child(path).listAll();
      List<String> urls = [];
      
      for (var item in result.items) {
        String url = await item.getDownloadURL();
        urls.add(url);
      }
      
      return urls;
    } catch (e) {
      print('❌ Erreur liste fichiers: $e');
      return [];
    }
  }
}