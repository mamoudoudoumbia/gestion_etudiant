// ============================================================
// lib/models/utilisateur.dart
// Enrichi : statut d'approbation, passwordHash, timestamps
// ============================================================
import 'package:uuid/uuid.dart';

// ── Énumérations ───────────────────────────────────────────
enum StatutCompte { enAttente, approuve, rejete }

extension StatutCompteX on StatutCompte {
  String get valeur => switch (this) {
        StatutCompte.enAttente => 'en_attente',
        StatutCompte.approuve  => 'approuve',
        StatutCompte.rejete    => 'rejete',
      };

  static StatutCompte fromString(String v) => switch (v) {
        'approuve' => StatutCompte.approuve,
        'rejete'   => StatutCompte.rejete,
        _          => StatutCompte.enAttente,
      };

  String get label => switch (this) {
        StatutCompte.enAttente => 'En attente',
        StatutCompte.approuve  => 'Approuvé',
        StatutCompte.rejete    => 'Rejeté',
      };

  bool get peutSeConnecter => this == StatutCompte.approuve;
}

// ── Classe de base ─────────────────────────────────────────
abstract class Utilisateur {
  final String id;
  final String nom;
  final String email;
  final String role;
  final String passwordHash;
  final StatutCompte statut;
  final DateTime createdAt;
  final DateTime? approvedAt;
  final String? approvedBy; // id de l'admin

  const Utilisateur({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    required this.passwordHash,
    this.statut    = StatutCompte.enAttente,
    required this.createdAt,
    this.approvedAt,
    this.approvedBy,
  });

  /// Génère un nouvel id UUID v4
  static String nouveauId() => const Uuid().v4();

  /// Champs communs sérialisés pour SQLite
  Map<String, dynamic> toBaseMap() => {
        'id':           id,
        'nom':          nom,
        'email':        email,
        'role':         role,
        'password_hash': passwordHash,
        'statut':       statut.valeur,
        'created_at':   createdAt.toIso8601String(),
        'approved_at':  approvedAt?.toIso8601String(),
        'approved_by':  approvedBy,
      };

  /// Copie avec un nouveau statut (retourne le bon sous-type)
  Utilisateur copyWithStatut({
    required StatutCompte statut,
    String? approvedBy,
    DateTime? approvedAt,
  });
}

// ── Étudiant ───────────────────────────────────────────────
class Etudiant extends Utilisateur {
  final String matricule;
  final String filiere;
  final int annee;

  const Etudiant({
    required super.id,
    required super.nom,
    required super.email,
    required super.passwordHash,
    super.statut,
    required super.createdAt,
    super.approvedAt,
    super.approvedBy,
    required this.matricule,
    required this.filiere,
    required this.annee,
  }) : super(role: 'etudiant');

  /// Crée un nouvel étudiant en attente d'approbation
  factory Etudiant.nouveau({
    required String nom,
    required String email,
    required String passwordHash,
    required String filiere,
    required int annee,
  }) =>
      Etudiant(
        id:           Utilisateur.nouveauId(),
        nom:          nom,
        email:        email,
        passwordHash: passwordHash,
        statut:       StatutCompte.enAttente,
        createdAt:    DateTime.now(),
        matricule:    _genMatricule(),
        filiere:      filiere,
        annee:        annee,
      );

  factory Etudiant.fromMap(Map<String, dynamic> m) => Etudiant(
        id:           m['id'] as String,
        nom:          m['nom'] as String,
        email:        m['email'] as String,
        passwordHash: m['password_hash'] as String,
        statut:       StatutCompteX.fromString(m['statut'] as String),
        createdAt:    DateTime.parse(m['created_at'] as String),
        approvedAt:   m['approved_at'] != null
            ? DateTime.parse(m['approved_at'] as String) : null,
        approvedBy:   m['approved_by'] as String?,
        matricule:    m['matricule'] as String,
        filiere:      m['filiere'] as String,
        annee:        m['annee'] as int,
      );

  // Rétrocompat JSON (pour migration depuis mock)
  factory Etudiant.fromJson(Map<String, dynamic> json) => Etudiant(
        id:           json['id'] as String,
        nom:          json['nom'] as String,
        email:        json['email'] as String,
        passwordHash: json['password_hash'] as String? ?? '',
        statut:       StatutCompteX.fromString(
            json['statut'] as String? ?? 'approuve'),
        createdAt:    json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
        matricule:    json['matricule'] as String,
        filiere:      json['filiere'] as String,
        annee:        json['annee'] as int,
      );

  @override
  Map<String, dynamic> toBaseMap() => {
        ...super.toBaseMap(),
        'matricule': matricule,
        'filiere':   filiere,
        'annee':     annee,
      };

  @override
  Etudiant copyWithStatut({
    required StatutCompte statut,
    String? approvedBy,
    DateTime? approvedAt,
  }) =>
      Etudiant(
        id:           id,
        nom:          nom,
        email:        email,
        passwordHash: passwordHash,
        statut:       statut,
        createdAt:    createdAt,
        approvedAt:   approvedAt ?? this.approvedAt,
        approvedBy:   approvedBy ?? this.approvedBy,
        matricule:    matricule,
        filiere:      filiere,
        annee:        annee,
      );

  static String _genMatricule() {
    final year = DateTime.now().year;
    final rand = (1000 + DateTime.now().millisecondsSinceEpoch % 9000);
    return 'ETU$year$rand';
  }
}

// ── Enseignant ─────────────────────────────────────────────
class Enseignant extends Utilisateur {
  final String grade;
  final String specialite;

  const Enseignant({
    required super.id,
    required super.nom,
    required super.email,
    required super.passwordHash,
    super.statut,
    required super.createdAt,
    super.approvedAt,
    super.approvedBy,
    required this.grade,
    required this.specialite,
  }) : super(role: 'enseignant');

  factory Enseignant.nouveau({
    required String nom,
    required String email,
    required String passwordHash,
    required String grade,
    required String specialite,
  }) =>
      Enseignant(
        id:           Utilisateur.nouveauId(),
        nom:          nom,
        email:        email,
        passwordHash: passwordHash,
        statut:       StatutCompte.enAttente,
        createdAt:    DateTime.now(),
        grade:        grade,
        specialite:   specialite,
      );

  factory Enseignant.fromMap(Map<String, dynamic> m) => Enseignant(
        id:           m['id'] as String,
        nom:          m['nom'] as String,
        email:        m['email'] as String,
        passwordHash: m['password_hash'] as String,
        statut:       StatutCompteX.fromString(m['statut'] as String),
        createdAt:    DateTime.parse(m['created_at'] as String),
        approvedAt:   m['approved_at'] != null
            ? DateTime.parse(m['approved_at'] as String) : null,
        approvedBy:   m['approved_by'] as String?,
        grade:        m['grade'] as String,
        specialite:   m['specialite'] as String,
      );

  factory Enseignant.fromJson(Map<String, dynamic> json) => Enseignant(
        id:           json['id'] as String,
        nom:          json['nom'] as String,
        email:        json['email'] as String,
        passwordHash: json['password_hash'] as String? ?? '',
        statut:       StatutCompteX.fromString(
            json['statut'] as String? ?? 'approuve'),
        createdAt:    json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
        grade:        json['grade'] as String,
        specialite:   json['specialite'] as String,
      );

  @override
  Map<String, dynamic> toBaseMap() => {
        ...super.toBaseMap(),
        'grade':      grade,
        'specialite': specialite,
      };

  @override
  Enseignant copyWithStatut({
    required StatutCompte statut,
    String? approvedBy,
    DateTime? approvedAt,
  }) =>
      Enseignant(
        id:           id,
        nom:          nom,
        email:        email,
        passwordHash: passwordHash,
        statut:       statut,
        createdAt:    createdAt,
        approvedAt:   approvedAt ?? this.approvedAt,
        approvedBy:   approvedBy ?? this.approvedBy,
        grade:        grade,
        specialite:   specialite,
      );
}

// ── Admin ──────────────────────────────────────────────────
class Admin extends Utilisateur {
  final String service;

  const Admin({
    required super.id,
    required super.nom,
    required super.email,
    required super.passwordHash,
    super.statut = StatutCompte.approuve, // admin toujours approuvé
    required super.createdAt,
    super.approvedAt,
    super.approvedBy,
    required this.service,
  }) : super(role: 'admin');

  factory Admin.fromMap(Map<String, dynamic> m) => Admin(
        id:           m['id'] as String,
        nom:          m['nom'] as String,
        email:        m['email'] as String,
        passwordHash: m['password_hash'] as String,
        statut:       StatutCompte.approuve,
        createdAt:    DateTime.parse(m['created_at'] as String),
        service:      m['service'] as String,
      );

  factory Admin.fromJson(Map<String, dynamic> json) => Admin(
        id:           json['id'] as String,
        nom:          json['nom'] as String,
        email:        json['email'] as String,
        passwordHash: json['password_hash'] as String? ?? '',
        createdAt:    json['created_at'] != null
            ? DateTime.parse(json['created_at'] as String)
            : DateTime.now(),
        service:      json['service'] as String,
      );

  @override
  Map<String, dynamic> toBaseMap() => {
        ...super.toBaseMap(),
        'service': service,
      };

  @override
  Admin copyWithStatut({
    required StatutCompte statut,
    String? approvedBy,
    DateTime? approvedAt,
  }) =>
      Admin(
        id:           id,
        nom:          nom,
        email:        email,
        passwordHash: passwordHash,
        statut:       StatutCompte.approuve,
        createdAt:    createdAt,
        service:      service,
      );
}
