// ============================================================
// lib/services/auth_service.dart
// ============================================================
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/utilisateur.dart';

class AuthService extends ChangeNotifier {
  Utilisateur? _utilisateur;
  String? _token;
  bool _isLoading = false;

  Utilisateur? get utilisateur => _utilisateur;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get estConnecte => _utilisateur != null && _token != null;

  String? get role => _utilisateur?.role;
  bool get estEtudiant => role == 'etudiant';
  bool get estEnseignant => role == 'enseignant';
  bool get estAdmin => role == 'admin';

  /// Connexion — en production, remplacer par un vrai appel API
  Future<bool> seConnecter(String email, String motDePasse) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulation délai réseau
      await Future.delayed(const Duration(seconds: 1));

      // Données de démonstration — à remplacer par une vraie API REST
      final mockUsers = {
        'etudiant@ecole.ci': {
          'role': 'etudiant',
          'token': 'jwt_etudiant_mock',
          'data': {
            'id': 'e001',
            'nom': 'Kouassi Ama',
            'email': 'etudiant@ecole.ci',
            'matricule': 'ETU2024001',
            'filiere': 'Informatique',
            'annee': 2,
          }
        },
        'enseignant@ecole.ci': {
          'role': 'enseignant',
          'token': 'jwt_enseignant_mock',
          'data': {
            'id': 'p001',
            'nom': 'Dr. Konan Yves',
            'email': 'enseignant@ecole.ci',
            'grade': 'Maître de conférences',
            'specialite': 'Algorithmique',
          }
        },
        'admin@ecole.ci': {
          'role': 'admin',
          'token': 'jwt_admin_mock',
          'data': {
            'id': 'a001',
            'nom': 'Mme. Diabaté Fatou',
            'email': 'admin@ecole.ci',
            'service': 'Scolarité',
          }
        },
      };

      final userData = mockUsers[email];
      if (userData == null || motDePasse != 'password123') {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _token = userData['token'] as String;
      final data = userData['data'] as Map<String, dynamic>;

      switch (userData['role']) {
        case 'etudiant':
          _utilisateur = Etudiant.fromJson(data);
          break;
        case 'enseignant':
          _utilisateur = Enseignant.fromJson(data);
          break;
        case 'admin':
          _utilisateur = Admin.fromJson(data);
          break;
      }

      // Persister la session
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
      await prefs.setString('user_data', jsonEncode(data));
      await prefs.setString('user_role', userData['role'] as String);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Restaurer la session depuis le stockage local
  Future<void> restaurerSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final role = prefs.getString('user_role');
    final dataStr = prefs.getString('user_data');

    if (token != null && role != null && dataStr != null) {
      _token = token;
      final data = jsonDecode(dataStr) as Map<String, dynamic>;
      switch (role) {
        case 'etudiant':
          _utilisateur = Etudiant.fromJson(data);
          break;
        case 'enseignant':
          _utilisateur = Enseignant.fromJson(data);
          break;
        case 'admin':
          _utilisateur = Admin.fromJson(data);
          break;
      }
      notifyListeners();
    }
  }

  /// Déconnexion
  Future<void> seDeconnecter() async {
    _utilisateur = null;
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
