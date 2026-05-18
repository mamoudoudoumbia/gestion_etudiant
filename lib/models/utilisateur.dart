// ============================================================
// lib/models/utilisateur.dart
// EduGest CI — Modèles utilisateurs
// ============================================================

abstract class Utilisateur {
  final String id;
  final String nom;
  final String email;
  final String role;

  const Utilisateur({
    required this.id, required this.nom,
    required this.email, required this.role,
  });
}

// ── ÉTUDIANT ─────────────────────────────────────────────────
class Etudiant extends Utilisateur {
  final String matricule;
  final String filiere;
  final int annee;
  final String classeId;      // ID de la classe à laquelle il est inscrit
  final String classeIntitule;// Ex: "Licence 2 – Informatique" (pour affichage rapide)

  const Etudiant({
    required super.id, required super.nom, required super.email,
    required this.matricule, required this.filiere, required this.annee,
    required this.classeId, this.classeIntitule = '',
  }) : super(role: 'etudiant');

  factory Etudiant.fromJson(Map<String, dynamic> json) => Etudiant(
    id: json['id'], nom: json['nom'], email: json['email'] ?? '',
    matricule: json['matricule'], filiere: json['filiere'],
    annee: json['annee'], classeId: json['classe_id'] ?? '',
    classeIntitule: json['classe_intitule'] ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'nom': nom, 'email': email, 'matricule': matricule,
    'filiere': filiere, 'annee': annee, 'classe_id': classeId,
    'classe_intitule': classeIntitule,
  };
}

// ── ENSEIGNANT ───────────────────────────────────────────────
class Enseignant extends Utilisateur {
  final String grade;
  final String specialite;

  const Enseignant({
    required super.id, required super.nom, required super.email,
    required this.grade, required this.specialite,
  }) : super(role: 'enseignant');

  factory Enseignant.fromJson(Map<String, dynamic> json) => Enseignant(
    id: json['id'], nom: json['nom'], email: json['email'] ?? '',
    grade: json['grade'], specialite: json['specialite'],
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'nom': nom, 'email': email,
    'grade': grade, 'specialite': specialite,
  };
}

// ── ADMINISTRATEUR ───────────────────────────────────────────
class Admin extends Utilisateur {
  final String service;

  const Admin({
    required super.id, required super.nom, required super.email,
    required this.service,
  }) : super(role: 'admin');

  factory Admin.fromJson(Map<String, dynamic> json) => Admin(
    id: json['id'], nom: json['nom'], email: json['email'] ?? '',
    service: json['service'],
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'nom': nom, 'email': email, 'service': service,
  };
}