// ============================================================
// lib/services/auth_service.dart
// EduGest CI — Authentification complète
//
// FLUX :
//  - Étudiant existant : matricule (ETU...) + password → session
//  - Nouvel étudiant   : créer compte via login_screen → matricule auto-généré
//  - Enseignant        : identifiant ENS... + password
//  - Admin             : identifiant AD... + password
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
  // Mot de passe commun : password123
  // ──────────────────────────────────────────────────────────
  static const _mdpDemo = 'password123';

  static const _mockUsers = {

    // ── ÉTUDIANTS ────────────────────────────────────────
    // Déjà inscrits à une classe (classeId renseigné)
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
        'classe_id': 'L2-INFO',
        'classe_intitule': 'Licence 2 – Informatique',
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
        'classe_id': 'L1-GC',
        'classe_intitule': 'Licence 1 – Génie Civil',
      }
    },
    'ETU2024003': {
      'role': 'etudiant',
      'token': 'jwt_etudiant_003',
      'data': {
        'id': 'e003',
        'nom': 'Diallo Fatou',
        'email': 'fatou.diallo@ecole.ci',
        'matricule': 'ETU2024003',
        'filiere': 'Informatique',
        'annee': 1,
        'classe_id': 'L1-INFO',
        'classe_intitule': 'Licence 1 – Informatique',
      }
    },
    'ETU2024004': {
      'role': 'etudiant',
      'token': 'jwt_etudiant_004',
      'data': {
        'id': 'e004',
        'nom': 'Koné Mamadou',
        'email': 'mamadou.kone@ecole.ci',
        'matricule': 'ETU2024004',
        'filiere': 'Informatique',
        'annee': 1,
        'classe_id': 'L1-INFO',
        'classe_intitule': 'Licence 1 – Informatique',
      }
    },

    // ── ENSEIGNANTS ──────────────────────────────────────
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
    'ENS2024003': {
      'role': 'enseignant',
      'token': 'jwt_enseignant_003',
      'data': {
        'id': 'p003',
        'nom': 'Dr. Ouattara Koffi',
        'email': 'koffi.ouattara@ecole.ci',
        'grade': 'Maître-assistant',
        'specialite': 'Réseaux',
      }
    },

    // ── ADMINISTRATEURS ──────────────────────────────────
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
  // Connexion (étudiant existant ou enseignant/admin)
  // ──────────────────────────────────────────────────────────
  Future<bool> seConnecter(String identifiant, String motDePasse) async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));

      final id = identifiant.trim().toUpperCase();
      final userData = _mockUsers[id];

      if (userData == null || motDePasse != _mdpDemo) {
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

      await _persisterSession(data, userData['role'] as String);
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
  // Créer un compte (nouvel étudiant — appelé depuis login_screen)
  // Simule la création et retourne le matricule généré
  // ──────────────────────────────────────────────────────────
  Future<String?> creerCompteEtudiant({
    required String nom,
    required String prenom,
    required String email,
    required String telephone,
    required String dateNaissance,
    required String lieuNaissance,
    required String password,
    required String classeId,
    required String classeIntitule,
    required String classeFiliere,
    required String referencesPaiement,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 1200));

      // Génération du matricule
      final matricule = 'ETU${DateTime.now().year}${(100 + DateTime.now().millisecond % 900)}';
      final id = 'e_${DateTime.now().millisecondsSinceEpoch}';

      // Calcul de l'année selon le niveau
      final annee = classeId.startsWith('L') ? int.tryParse(classeId.substring(1, 2)) ?? 1 : 1;

      final data = {
        'id': id,
        'nom': '${nom.toUpperCase()} $prenom',
        'email': email,
        'matricule': matricule,
        'filiere': classeFiliere,
        'annee': annee,
        'classe_id': classeId,
        'classe_intitule': classeIntitule,
      };

      _token = 'jwt_nouveau_$matricule';
      _utilisateur = Etudiant.fromJson(data);

      await _persisterSession(data, 'etudiant');
      _isLoading = false;
      notifyListeners();
      return matricule;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // ──────────────────────────────────────────────────────────
  // Restaurer la session au démarrage
  // ──────────────────────────────────────────────────────────
  Future<void> restaurerSession() async {
    final prefs   = await SharedPreferences.getInstance();
    final token   = prefs.getString('token');
    final role    = prefs.getString('user_role');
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

  // ──────────────────────────────────────────────────────────
  // Persistance locale
  // ──────────────────────────────────────────────────────────
  Future<void> _persisterSession(Map<String, dynamic> data, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', _token!);
    await prefs.setString('user_data', jsonEncode(data));
    await prefs.setString('user_role', role);
  }
}