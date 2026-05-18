// ============================================================
// lib/services/auth_service.dart
// EduGest CI — Authentification complète + users dynamiques
//
// CORRECTION : creerCompteEtudiant() ne connecte plus
// automatiquement l'utilisateur — la session est ouverte
// uniquement via finaliserInscription() après paiement validé.
// ============================================================
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/utilisateur.dart';

class AuthService extends ChangeNotifier {
  Utilisateur? _utilisateur;
  String? _token;
  bool _isLoading = false;

  final Map<String, Map<String, dynamic>> _runtimeUsers = {};

  Utilisateur? get utilisateur => _utilisateur;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get estConnecte => _utilisateur != null && _token != null;

  String? get role => _utilisateur?.role;
  bool get estEtudiant   => role == 'etudiant';
  bool get estEnseignant => role == 'enseignant';
  bool get estAdmin      => role == 'admin';

  static const _mdpDemo = 'password123';

  static const _mockUsers = {
    'ETU2024001': {
      'role': 'etudiant', 'token': 'jwt_etudiant_001', 'password': _mdpDemo,
      'data': {
        'id': 'e001', 'nom': 'Kouassi Ama', 'email': 'ama.kouassi@ecole.ci',
        'matricule': 'ETU2024001', 'filiere': 'Informatique', 'annee': 2,
        'classe_id': 'L2-INFO', 'classe_intitule': 'Licence 2 – Informatique',
      }
    },
    'ETU2024002': {
      'role': 'etudiant', 'token': 'jwt_etudiant_002', 'password': _mdpDemo,
      'data': {
        'id': 'e002', 'nom': 'Bamba Seydou', 'email': 'seydou.bamba@ecole.ci',
        'matricule': 'ETU2024002', 'filiere': 'Génie Civil', 'annee': 1,
        'classe_id': 'L1-GC', 'classe_intitule': 'Licence 1 – Génie Civil',
      }
    },
    'ETU2024003': {
      'role': 'etudiant', 'token': 'jwt_etudiant_003', 'password': _mdpDemo,
      'data': {
        'id': 'e003', 'nom': 'Diallo Fatou', 'email': 'fatou.diallo@ecole.ci',
        'matricule': 'ETU2024003', 'filiere': 'Informatique', 'annee': 1,
        'classe_id': 'L1-INFO', 'classe_intitule': 'Licence 1 – Informatique',
      }
    },
    'ETU2024004': {
      'role': 'etudiant', 'token': 'jwt_etudiant_004', 'password': _mdpDemo,
      'data': {
        'id': 'e004', 'nom': 'Koné Mamadou', 'email': 'mamadou.kone@ecole.ci',
        'matricule': 'ETU2024004', 'filiere': 'Informatique', 'annee': 1,
        'classe_id': 'L1-INFO', 'classe_intitule': 'Licence 1 – Informatique',
      }
    },
    'ENS2024001': {
      'role': 'enseignant', 'token': 'jwt_enseignant_001', 'password': _mdpDemo,
      'data': {
        'id': 'p001', 'nom': 'Dr. Konan Yves', 'email': 'yves.konan@ecole.ci',
        'grade': 'Maître de conférences', 'specialite': 'Algorithmique',
      }
    },
    'ENS2024002': {
      'role': 'enseignant', 'token': 'jwt_enseignant_002', 'password': _mdpDemo,
      'data': {
        'id': 'p002', 'nom': 'Mme. Traoré Adjoua', 'email': 'adjoua.traore@ecole.ci',
        'grade': 'Professeur', 'specialite': 'Mathématiques',
      }
    },
    'ENS2024003': {
      'role': 'enseignant', 'token': 'jwt_enseignant_003', 'password': _mdpDemo,
      'data': {
        'id': 'p003', 'nom': 'Dr. Ouattara Koffi', 'email': 'koffi.ouattara@ecole.ci',
        'grade': 'Maître-assistant', 'specialite': 'Réseaux',
      }
    },
    'AD001': {
      'role': 'admin', 'token': 'jwt_admin_001', 'password': _mdpDemo,
      'data': {
        'id': 'a001', 'nom': 'Mme. Diabaté Fatou', 'email': 'fatou.diabate@ecole.ci',
        'service': 'Scolarité',
      }
    },
    'AD002': {
      'role': 'admin', 'token': 'jwt_admin_002', 'password': _mdpDemo,
      'data': {
        'id': 'a002', 'nom': 'M. Coulibaly Ibrahim', 'email': 'ibrahim.coulibaly@ecole.ci',
        'service': 'Direction',
      }
    },
  };

  Map<String, dynamic>? _trouverUser(String identifiant) {
    final mock = _mockUsers[identifiant];
    if (mock != null) return Map<String, dynamic>.from(mock);
    return _runtimeUsers[identifiant];
  }

  // ──────────────────────────────────────────────────────────
  // Connexion — fonctionne pour TOUS les utilisateurs
  // ──────────────────────────────────────────────────────────
  Future<bool> seConnecter(String identifiant, String motDePasse) async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 1));

      final id = identifiant.trim().toUpperCase();
      final userData = _trouverUser(id);

      if (userData == null || motDePasse != (userData['password'] as String)) {
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _token = userData['token'] as String;
      final data = Map<String, dynamic>.from(userData['data'] as Map);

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
  // ✅ CORRECTION PRINCIPALE
  // Créer un compte étudiant — SANS connexion automatique.
  // On enregistre le compte dans _runtimeUsers mais on NE
  // touche PAS à _utilisateur / _token / notifyListeners.
  // La session sera ouverte uniquement par finaliserInscription()
  // après que l'étudiant ait choisi sa classe et payé.
  // ──────────────────────────────────────────────────────────
  Future<String?> creerCompteEtudiant({
    required String nom,
    required String prenom,
    required String email,
    required String telephone,
    required String dateNaissance,
    required String lieuNaissance,
    required String password,
    // Ces champs sont vides à l'étape 1 — ils seront remplis
    // lors de mettreAJourClasse() et validerPaiement()
    required String classeId,
    required String classeIntitule,
    required String classeFiliere,
    required String referencesPaiement,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 1200));

      final ts = DateTime.now().millisecondsSinceEpoch;
      final matricule = 'ETU${DateTime.now().year}${(ts % 90000 + 10000)}';
      final id = 'e_$ts';

      final data = <String, dynamic>{
        'id': id,
        'nom': '${nom.toUpperCase()} $prenom',
        'email': email,
        'telephone': telephone,
        'date_naissance': dateNaissance,
        'lieu_naissance': lieuNaissance,
        'matricule': matricule,
        'filiere': '',
        'annee': 1,
        'classe_id': '',
        'classe_intitule': '',
        'statut': 'en_cours_inscription', // pas encore inscrit
      };

      _runtimeUsers[matricule] = {
        'role': 'etudiant',
        'token': 'jwt_etu_$matricule',
        'password': password,
        'data': data,
      };

      await _persisterRuntimeUsers();

      // ✅ PAS de _token, PAS de _utilisateur, PAS de _persisterSession
      // Le Consumer<AuthService> dans main.dart ne verra aucun changement
      // d'état de connexion → pas de redirection vers /etudiant.

      _isLoading = false;
      notifyListeners(); // uniquement pour isLoading = false
      return matricule;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // ──────────────────────────────────────────────────────────
  // ✅ NOUVELLE MÉTHODE
  // Finaliser l'inscription — appelée depuis _E5Fiche quand
  // l'étudiant clique sur "Accéder à mon espace étudiant".
  // C'est ici qu'on ouvre réellement la session.
  // ──────────────────────────────────────────────────────────
  Future<void> finaliserInscription(String matricule) async {
    final user = _runtimeUsers[matricule];
    if (user == null) return;

    _token = user['token'] as String;
    final data = Map<String, dynamic>.from(user['data'] as Map);
    _utilisateur = Etudiant.fromJson(data);
    await _persisterSession(data, 'etudiant');
    notifyListeners(); // ← c'est ici seulement qu'on déclenche la redirection
  }

  // ──────────────────────────────────────────────────────────
  // Mise à jour de la classe après étape 2 du flux inscription
  // ──────────────────────────────────────────────────────────
  Future<void> mettreAJourClasse({
    required String matricule,
    required String classeId,
    required String classeIntitule,
    required String classeFiliere,
  }) async {
    final user = _runtimeUsers[matricule];
    if (user == null) return;

    final data = Map<String, dynamic>.from(user['data'] as Map);
    final annee = classeId.startsWith('L')
        ? int.tryParse(classeId.substring(1, 2)) ?? 1
        : 1;

    data['classe_id']       = classeId;
    data['classe_intitule'] = classeIntitule;
    data['filiere']         = classeFiliere;
    data['annee']           = annee;

    _runtimeUsers[matricule] = {
      ...Map<String, dynamic>.from(user),
      'data': data,
    };

    await _persisterRuntimeUsers();
    // Pas de notifyListeners ici — l'utilisateur n'est pas encore connecté
  }

  // ──────────────────────────────────────────────────────────
  // Validation du paiement — finalise les données d'inscription
  // (ne connecte toujours pas — c'est finaliserInscription() qui le fait)
  // ──────────────────────────────────────────────────────────
  Future<void> validerPaiement({
    required String matricule,
    required String referencePaiement,
  }) async {
    final user = _runtimeUsers[matricule];
    if (user == null) return;

    final data = Map<String, dynamic>.from(user['data'] as Map);
    data['reference_paiement'] = referencePaiement;
    data['statut']             = 'inscrit';

    _runtimeUsers[matricule] = {
      ...Map<String, dynamic>.from(user),
      'data': data,
    };

    await _persisterRuntimeUsers();
    // Toujours pas de notifyListeners / session — on attend finaliserInscription()
  }

  // ──────────────────────────────────────────────────────────
  // Créer un compte enseignant (appelé par l'admin)
  // ──────────────────────────────────────────────────────────
  Future<String?> creerCompteEnseignant({
    required String nom,
    required String prenom,
    required String email,
    required String grade,
    required String specialite,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 900));

      final ts = DateTime.now().millisecondsSinceEpoch;
      final numero = (ts % 9000 + 1000).toString();
      final identifiant = 'ENS${DateTime.now().year}$numero';
      final id = 'p_$ts';

      final data = <String, dynamic>{
        'id': id,
        'nom': '${nom.toUpperCase()} $prenom',
        'email': email,
        'grade': grade,
        'specialite': specialite,
        'identifiant': identifiant,
      };

      _runtimeUsers[identifiant] = {
        'role': 'enseignant',
        'token': 'jwt_ens_$identifiant',
        'password': password,
        'data': data,
      };

      await _persisterRuntimeUsers();

      _isLoading = false;
      notifyListeners();
      return identifiant;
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
    final prefs = await SharedPreferences.getInstance();

    final runtimeStr = prefs.getString('runtime_users');
    if (runtimeStr != null) {
      try {
        final decoded = jsonDecode(runtimeStr) as Map<String, dynamic>;
        decoded.forEach((key, value) {
          _runtimeUsers[key] = Map<String, dynamic>.from(value as Map);
        });
      } catch (_) {}
    }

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
    await prefs.remove('token');
    await prefs.remove('user_data');
    await prefs.remove('user_role');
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

  Future<void> _persisterRuntimeUsers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('runtime_users', jsonEncode(_runtimeUsers));
  }

  // ──────────────────────────────────────────────────────────
  // Utilitaires admin
  // ──────────────────────────────────────────────────────────
  List<Map<String, dynamic>> getTousLesEtudiants() {
    final result = <Map<String, dynamic>>[];
    for (final entry in {..._mockUsers, ..._runtimeUsers}.entries) {
      if (entry.value['role'] == 'etudiant') {
        result.add(Map<String, dynamic>.from(entry.value['data'] as Map));
      }
    }
    return result;
  }

  List<Map<String, dynamic>> getTousLesEnseignants() {
    final result = <Map<String, dynamic>>[];
    for (final entry in {..._mockUsers, ..._runtimeUsers}.entries) {
      if (entry.value['role'] == 'enseignant') {
        result.add(Map<String, dynamic>.from(entry.value['data'] as Map));
      }
    }
    return result;
  }
}