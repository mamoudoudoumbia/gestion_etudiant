// ============================================================
// lib/models/cours.dart
// ============================================================
class Cours {
  final String id;
  final String intitule;
  final int credits;
  final String semestre;
  final String enseignantId;
  final int capaciteMax;
  int inscrits;

  Cours({
    required this.id,
    required this.intitule,
    required this.credits,
    required this.semestre,
    required this.enseignantId,
    required this.capaciteMax,
    this.inscrits = 0,
  });

  bool get estDisponible => inscrits < capaciteMax;

  factory Cours.fromJson(Map<String, dynamic> json) => Cours(
        id: json['id'],
        intitule: json['intitule'],
        credits: json['credits'],
        semestre: json['semestre'],
        enseignantId: json['enseignant_id'],
        capaciteMax: json['capacite_max'],
        inscrits: json['inscrits'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'intitule': intitule,
        'credits': credits,
        'semestre': semestre,
        'enseignant_id': enseignantId,
        'capacite_max': capaciteMax,
        'inscrits': inscrits,
      };
}

// ============================================================
// lib/models/note.dart
// ============================================================
class Note {
  final String id;
  final String etudiantId;
  final String coursId;
  final double valeur;
  final String type; // 'partiel' | 'examen' | 'tp' | 'projet'
  final String semestre;
  final DateTime dateCreation;

  const Note({
    required this.id,
    required this.etudiantId,
    required this.coursId,
    required this.valeur,
    required this.type,
    required this.semestre,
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
        id: json['id'],
        etudiantId: json['etudiant_id'],
        coursId: json['cours_id'],
        valeur: (json['valeur'] as num).toDouble(),
        type: json['type'],
        semestre: json['semestre'],
        dateCreation: DateTime.parse(json['date_creation']),
      );
}

// ============================================================
// lib/models/inscription.dart
// ============================================================
enum StatutInscription { enAttente, validee, annulee }

class Inscription {
  final String id;
  final String etudiantId;
  final String coursId;
  final DateTime dateInscription;
  StatutInscription statut;

  Inscription({
    required this.id,
    required this.etudiantId,
    required this.coursId,
    required this.dateInscription,
    this.statut = StatutInscription.enAttente,
  });

  factory Inscription.fromJson(Map<String, dynamic> json) => Inscription(
        id: json['id'],
        etudiantId: json['etudiant_id'],
        coursId: json['cours_id'],
        dateInscription: DateTime.parse(json['date_inscription']),
        statut: StatutInscription.values.byName(json['statut'] ?? 'enAttente'),
      );
}

// ============================================================
// lib/models/salle.dart
// ============================================================
class Salle {
  final String id;
  final String nom;
  final int capacite;
  final String type; // 'cours' | 'td' | 'tp' | 'amphi'
  final String batiment;

  const Salle({
    required this.id,
    required this.nom,
    required this.capacite,
    required this.type,
    required this.batiment,
  });

  factory Salle.fromJson(Map<String, dynamic> json) => Salle(
        id: json['id'],
        nom: json['nom'],
        capacite: json['capacite'],
        type: json['type'],
        batiment: json['batiment'],
      );
}

// ============================================================
// lib/models/emploi_du_temps.dart
// ============================================================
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
    required this.id,
    required this.coursId,
    required this.salleId,
    required this.dateDebut,
    required this.dateFin,
    required this.jourSemaine,
    required this.heureDebut,
    required this.heureFin,
  });

  factory CreneauHoraire.fromJson(Map<String, dynamic> json) => CreneauHoraire(
        id: json['id'],
        coursId: json['cours_id'],
        salleId: json['salle_id'],
        dateDebut: DateTime.parse(json['date_debut']),
        dateFin: DateTime.parse(json['date_fin']),
        jourSemaine: json['jour_semaine'],
        heureDebut: json['heure_debut'],
        heureFin: json['heure_fin'],
      );
}

// ============================================================
// lib/models/resultat_academique.dart
// ============================================================
class ResultatAcademique {
  final String etudiantId;
  final String semestre;
  final List<Note> notes;

  const ResultatAcademique({
    required this.etudiantId,
    required this.semestre,
    required this.notes,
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
