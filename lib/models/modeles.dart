// ============================================================
// lib/models/modeles.dart
// EduGest CI — Tous les modèles de données
// ============================================================

// ── CLASSE (ex: Licence 1 Informatique) ──────────────────────
class Classe {
  final String id;
  final String intitule;       // "Licence 1 – Informatique"
  final String filiere;        // "Informatique"
  final String niveau;         // "Licence 1"
  final String anneeAcademique;// "2025–2026"
  final int fraisScolarite;
  final int placesMax;
  int placesOccupees;

  Classe({
    required this.id,
    required this.intitule,
    required this.filiere,
    required this.niveau,
    required this.anneeAcademique,
    required this.fraisScolarite,
    required this.placesMax,
    this.placesOccupees = 0,
  });

  int get placesDisponibles => placesMax - placesOccupees;
  bool get estDisponible => placesOccupees < placesMax;

  // Nombre de cours rattachés à cette classe (calculé côté service)
  int nbCours = 0;

  factory Classe.fromJson(Map<String, dynamic> json) => Classe(
    id: json['id'],
    intitule: json['intitule'],
    filiere: json['filiere'],
    niveau: json['niveau'],
    anneeAcademique: json['annee_academique'],
    fraisScolarite: json['frais_scolarite'],
    placesMax: json['places_max'],
    placesOccupees: json['places_occupees'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'intitule': intitule, 'filiere': filiere,
    'niveau': niveau, 'annee_academique': anneeAcademique,
    'frais_scolarite': fraisScolarite, 'places_max': placesMax,
    'places_occupees': placesOccupees,
  };
}

// ── COURS (rattaché à une Classe) ────────────────────────────
class Cours {
  final String id;
  final String intitule;
  final int credits;
  final String semestre;
  final String enseignantId;
  final String? classeId;       // rattaché à une Classe
  final int capaciteMax;
  int inscrits;

  Cours({
    required this.id,
    required this.intitule,
    required this.credits,
    required this.semestre,
    required this.enseignantId,
    this.classeId,
    required this.capaciteMax,
    this.inscrits = 0,
  });

  bool get estDisponible => inscrits < capaciteMax;

  factory Cours.fromJson(Map<String, dynamic> json) => Cours(
    id: json['id'], intitule: json['intitule'], credits: json['credits'],
    semestre: json['semestre'], enseignantId: json['enseignant_id'],
    classeId: json['classe_id'] ?? '', capaciteMax: json['capacite_max'],
    inscrits: json['inscrits'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'intitule': intitule, 'credits': credits, 'semestre': semestre,
    'enseignant_id': enseignantId, 'classe_id': classeId,
    'capacite_max': capaciteMax, 'inscrits': inscrits,
  };
}

// ── NOTE ─────────────────────────────────────────────────────
class Note {
  final String id;
  final String etudiantId;
  final String coursId;
  final double valeur;
  final String type;      // 'examen' | 'partiel' | 'tp' | 'projet' | 'cc'
  final String semestre;
  final DateTime dateCreation;

  const Note({
    required this.id, required this.etudiantId, required this.coursId,
    required this.valeur, required this.type, required this.semestre,
    required this.dateCreation,
  });

  String get mention {
    if (valeur >= 16) return 'Très Bien';
    if (valeur >= 14) return 'Bien';
    if (valeur >= 12) return 'Assez Bien';
    if (valeur >= 10) return 'Passable';
    return 'Insuffisant';
  }

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'], etudiantId: json['etudiant_id'], coursId: json['cours_id'],
    valeur: (json['valeur'] as num).toDouble(), type: json['type'],
    semestre: json['semestre'], dateCreation: DateTime.parse(json['date_creation']),
  );
}

// ── INSCRIPTION (étudiant inscrit à un cours de sa classe) ───
enum StatutInscription { enAttente, validee, annulee }

class Inscription {
  final String id;
  final String etudiantId;
  final String coursId;
  final DateTime dateInscription;
  StatutInscription statut;

  Inscription({
    required this.id, required this.etudiantId, required this.coursId,
    required this.dateInscription, this.statut = StatutInscription.enAttente,
  });

  factory Inscription.fromJson(Map<String, dynamic> json) => Inscription(
    id: json['id'], etudiantId: json['etudiant_id'], coursId: json['cours_id'],
    dateInscription: DateTime.parse(json['date_inscription']),
    statut: StatutInscription.values.byName(json['statut'] ?? 'enAttente'),
  );
}

// ── INSCRIPTION CLASSE (étudiant inscrit à une classe) ───────
class InscriptionClasse {
  final String id;
  final String etudiantId;
  final String classeId;
  final DateTime dateInscription;
  final String referencesPaiement;
  StatutInscription statut;

  InscriptionClasse({
    required this.id, required this.etudiantId, required this.classeId,
    required this.dateInscription, required this.referencesPaiement,
    this.statut = StatutInscription.enAttente,
  });
}

// ── SALLE ────────────────────────────────────────────────────
class Salle {
  final String id;
  final String nom;
  final int capacite;
  final String type;      // 'cours' | 'td' | 'tp' | 'amphi'
  final String batiment;

  const Salle({
    required this.id, required this.nom, required this.capacite,
    required this.type, required this.batiment,
  });

  factory Salle.fromJson(Map<String, dynamic> json) => Salle(
    id: json['id'], nom: json['nom'], capacite: json['capacite'],
    type: json['type'], batiment: json['batiment'],
  );
}

// ── CRÉNEAU HORAIRE ──────────────────────────────────────────
class CreneauHoraire {
  final String id;
  final String coursId;
  final String salleId;
  final DateTime dateDebut;
  final DateTime dateFin;
  final String jourSemaine;
  final String heureDebut;
  final String heureFin;

  const CreneauHoraire({
    required this.id, required this.coursId, required this.salleId,
    required this.dateDebut, required this.dateFin,
    required this.jourSemaine, required this.heureDebut, required this.heureFin,
  });

  factory CreneauHoraire.fromJson(Map<String, dynamic> json) => CreneauHoraire(
    id: json['id'], coursId: json['cours_id'], salleId: json['salle_id'],
    dateDebut: DateTime.parse(json['date_debut']),
    dateFin: DateTime.parse(json['date_fin']),
    jourSemaine: json['jour_semaine'],
    heureDebut: json['heure_debut'], heureFin: json['heure_fin'],
  );
}

// ── RÉSULTAT ACADÉMIQUE ──────────────────────────────────────
class ResultatAcademique {
  final String etudiantId;
  final String semestre;
  final List<Note> notes;

  const ResultatAcademique({
    required this.etudiantId, required this.semestre, required this.notes,
  });

  double get moyenneGenerale {
    if (notes.isEmpty) return 0.0;
    return notes.map((n) => n.valeur).reduce((a, b) => a + b) / notes.length;
  }

  String get mention {
    final m = moyenneGenerale;
    if (m >= 16) return 'Très Bien';
    if (m >= 14) return 'Bien';
    if (m >= 12) return 'Assez Bien';
    if (m >= 10) return 'Passable';
    return 'Ajourné';
  }

  bool get estAdmis => moyenneGenerale >= 10.0;
}