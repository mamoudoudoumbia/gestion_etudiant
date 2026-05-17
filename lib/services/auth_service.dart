// ============================================================
// lib/services/auth_service.dart
// Authentification par identifiant (ETU... / ENS... / AD...)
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
  bool get estEtudiant   => role == 'etudiant';
  bool get estEnseignant => role == 'enseignant';
  bool get estAdmin      => role == 'admin';

  // ──────────────────────────────────────────────────────────
  // Comptes de démonstration
  // Clé = identifiant saisi dans le champ login
  // Mot de passe commun : password123
  //
  // Pour ajouter un compte, copie un bloc et change les valeurs.
  // En production, remplace tout ce bloc par un vrai appel API.
  // ──────────────────────────────────────────────────────────
  static const _motDePasseDemo = 'password123';

  static const _mockUsers = {

    // ── ÉTUDIANTS (préfixe ETU) ──────────────────────────
    'ETU2024001': {
      'role': 'etudiant',
      'token': 'jwt_etudiant_001',
      'data': {
        'id': 'e001',
        'nom': 'Kouassi Ama',
        'email': 'ama.kouassi@ecole.ci',
        'matricule': 'ETU2024001',
        'filiere': 'Informatique',
        'annee': 2,
      }
    },
    'ETU2024002': {
      'role': 'etudiant',
      'token': 'jwt_etudiant_002',
      'data': {
        'id': 'e002',
        'nom': 'Bamba Seydou',
        'email': 'seydou.bamba@ecole.ci',
        'matricule': 'ETU2024002',
        'filiere': 'Génie Civil',
        'annee': 1,
      }
    },

    // ── ENSEIGNANTS (préfixe ENS) ────────────────────────
    'ENS2024001': {
      'role': 'enseignant',
      'token': 'jwt_enseignant_001',
      'data': {
        'id': 'p001',
        'nom': 'Dr. Konan Yves',
        'email': 'yves.konan@ecole.ci',
        'grade': 'Maître de conférences',
        'specialite': 'Algorithmique',
      }
    },
    'ENS2024002': {
      'role': 'enseignant',
      'token': 'jwt_enseignant_002',
      'data': {
        'id': 'p002',
        'nom': 'Mme. Traoré Adjoua',
        'email': 'adjoua.traore@ecole.ci',
        'grade': 'Professeur',
        'specialite': 'Mathématiques',
      }
    },

    // ── ADMINISTRATEURS (tout autre préfixe, ex: AD) ─────
    'AD001': {
      'role': 'admin',
      'token': 'jwt_admin_001',
      'data': {
        'id': 'a001',
        'nom': 'Mme. Diabaté Fatou',
        'email': 'fatou.diabate@ecole.ci',
        'service': 'Scolarité',
      }
    },
    'AD002': {
      'role': 'admin',
      'token': 'jwt_admin_002',
      'data': {
        'id': 'a002',
        'nom': 'M. Coulibaly Ibrahim',
        'email': 'ibrahim.coulibaly@ecole.ci',
        'service': 'Direction',
      }
    },
  };

  // ──────────────────────────────────────────────────────────
  // Connexion
  // ──────────────────────────────────────────────────────────
  Future<bool> seConnecter(String identifiant, String motDePasse) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Simulation délai réseau
      await Future.delayed(const Duration(seconds: 1));

      // Recherche insensible à la casse
      final id = identifiant.trim().toUpperCase();
      final userData = _mockUsers[id];

      if (userData == null || motDePasse != _motDePasseDemo) {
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

  // ──────────────────────────────────────────────────────────
  // Restaurer la session au démarrage de l'app
  // ──────────────────────────────────────────────────────────
  Future<void> restaurerSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token  = prefs.getString('token');
    final role   = prefs.getString('user_role');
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

  // ──────────────────────────────────────────────────────────
  // Déconnexion
  // ──────────────────────────────────────────────────────────
  Future<void> seDeconnecter() async {
    _utilisateur = null;
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}