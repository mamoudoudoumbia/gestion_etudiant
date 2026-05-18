// ============================================================
// lib/services/academique_service.dart
// ============================================================
import '../models/modeles.dart';

class AcademiqueService {
  // === DONNÉES MOCK (remplacer par appels REST) ===
  Future<List<Inscription>> getInscriptionsByCours(String coursId) async {
  return [];
}

Future<List<Note>> getNotesByCours(String coursId) async {
  return [];
}

  final List<Cours> _cours = [
    Cours(id: 'c001', intitule: 'Algorithmique avancée', credits: 4, semestre: 'S3', enseignantId: 'p001', capaciteMax: 35, inscrits: 28),
    Cours(id: 'c002', intitule: 'Bases de données', credits: 3, semestre: 'S3', enseignantId: 'p001', capaciteMax: 40, inscrits: 40),
    Cours(id: 'c003', intitule: 'Développement mobile', credits: 4, semestre: 'S3', enseignantId: 'p002', capaciteMax: 30, inscrits: 22),
    Cours(id: 'c004', intitule: 'Réseaux informatiques', credits: 3, semestre: 'S4', enseignantId: 'p003', capaciteMax: 45, inscrits: 30),
    Cours(id: 'c005', intitule: 'Intelligence artificielle', credits: 4, semestre: 'S4', enseignantId: 'p002', capaciteMax: 35, inscrits: 18),
  ];

  final List<Note> _notes = [
    Note(id: 'n001', etudiantId: 'e001', coursId: 'c001', valeur: 14.5, type: 'examen', semestre: 'S3', dateCreation: DateTime(2024, 6, 15)),
    Note(id: 'n002', etudiantId: 'e001', coursId: 'c001', valeur: 12.0, type: 'partiel', semestre: 'S3', dateCreation: DateTime(2024, 4, 10)),
    Note(id: 'n003', etudiantId: 'e001', coursId: 'c003', valeur: 17.0, type: 'examen', semestre: 'S3', dateCreation: DateTime(2024, 6, 18)),
    Note(id: 'n004', etudiantId: 'e001', coursId: 'c003', valeur: 16.5, type: 'tp', semestre: 'S3', dateCreation: DateTime(2024, 5, 5)),
    Note(id: 'n005', etudiantId: 'e001', coursId: 'c004', valeur: 9.5, type: 'examen', semestre: 'S4', dateCreation: DateTime(2025, 1, 20)),
  ];

  final List<Inscription> _inscriptions = [
    Inscription(id: 'i001', etudiantId: 'e001', coursId: 'c001', dateInscription: DateTime(2024, 9, 1), statut: StatutInscription.validee),
    Inscription(id: 'i002', etudiantId: 'e001', coursId: 'c003', dateInscription: DateTime(2024, 9, 2), statut: StatutInscription.validee),
    Inscription(id: 'i003', etudiantId: 'e001', coursId: 'c004', dateInscription: DateTime(2025, 1, 5), statut: StatutInscription.validee),
  ];

  final List<Salle> _salles = [
    Salle(id: 's001', nom: 'Salle A101', capacite: 40, type: 'cours', batiment: 'Bâtiment A'),
    Salle(id: 's002', nom: 'Amphi 200', capacite: 200, type: 'amphi', batiment: 'Bâtiment Principal'),
    Salle(id: 's003', nom: 'Labo Info 1', capacite: 25, type: 'tp', batiment: 'Bâtiment B'),
    Salle(id: 's004', nom: 'Salle B205', capacite: 35, type: 'td', batiment: 'Bâtiment B'),
    Salle(id: 's005', nom: 'Salle C110', capacite: 50, type: 'cours', batiment: 'Bâtiment C'),
  ];

  final List<CreneauHoraire> _emploiDuTemps = [
    CreneauHoraire(id: 'h001', coursId: 'c001', salleId: 's001', dateDebut: DateTime(2025, 2, 3), dateFin: DateTime(2025, 2, 3), jourSemaine: 'Lundi', heureDebut: '08:00', heureFin: '10:00'),
    CreneauHoraire(id: 'h002', coursId: 'c003', salleId: 's003', dateDebut: DateTime(2025, 2, 4), dateFin: DateTime(2025, 2, 4), jourSemaine: 'Mardi', heureDebut: '10:00', heureFin: '12:00'),
    CreneauHoraire(id: 'h003', coursId: 'c004', salleId: 's002', dateDebut: DateTime(2025, 2, 5), dateFin: DateTime(2025, 2, 5), jourSemaine: 'Mercredi', heureDebut: '14:00', heureFin: '16:00'),
  ];

  // === MÉTHODES ===

  /// Notes d'un étudiant
  Future<List<Note>> getNotesByEtudiant(String etudiantId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _notes.where((n) => n.etudiantId == etudiantId).toList();
  }

  /// Notes filtrées par semestre
  Future<List<Note>> getNotesBySemestre(String etudiantId, String semestre) async {
    final notes = await getNotesByEtudiant(etudiantId);
    return notes.where((n) => n.semestre == semestre).toList();
  }

  /// Résultat académique complet
  Future<ResultatAcademique> getResultatAcademique(String etudiantId, String semestre) async {
    final notes = await getNotesBySemestre(etudiantId, semestre);
    return ResultatAcademique(etudiantId: etudiantId, semestre: semestre, notes: notes);
  }

  /// Cours disponibles
  Future<List<Cours>> getCoursDisponibles() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _cours.where((c) => c.estDisponible).toList();
  }

  /// Tous les cours
  Future<List<Cours>> getTousCours() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_cours);
  }

  /// Cours d'un enseignant
  Future<List<Cours>> getCoursByEnseignant(String enseignantId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _cours.where((c) => c.enseignantId == enseignantId).toList();
  }

  /// Inscriptions d'un étudiant
  Future<List<Inscription>> getInscriptionsByEtudiant(String etudiantId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _inscriptions.where((i) => i.etudiantId == etudiantId).toList();
  }

  /// Inscrire un étudiant à un cours
  Future<Inscription?> inscrireEtudiant(String etudiantId, String coursId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final cours = _cours.firstWhere((c) => c.id == coursId);
    if (!cours.estDisponible) return null;

    final inscription = Inscription(
      id: 'i${DateTime.now().millisecondsSinceEpoch}',
      etudiantId: etudiantId,
      coursId: coursId,
      dateInscription: DateTime.now(),
      statut: StatutInscription.enAttente,
    );
    _inscriptions.add(inscription);
    cours.inscrits++;
    return inscription;
  }

  /// Saisir une note
  Future<Note> saisirNote({
    required String etudiantId,
    required String coursId,
    required double valeur,
    required String type,
    required String semestre,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final note = Note(
      id: 'n${DateTime.now().millisecondsSinceEpoch}',
      etudiantId: etudiantId,
      coursId: coursId,
      valeur: valeur,
      type: type,
      semestre: semestre,
      dateCreation: DateTime.now(),
    );
    _notes.add(note);
    return note;
  }

  /// Toutes les salles
  Future<List<Salle>> getToutesSalles() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(_salles);
  }

  /// Emploi du temps d'un étudiant
  Future<List<CreneauHoraire>> getEmploiDuTemps(String etudiantId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final inscriptions = await getInscriptionsByEtudiant(etudiantId);
    final coursIds = inscriptions.map((i) => i.coursId).toSet();
    return _emploiDuTemps.where((h) => coursIds.contains(h.coursId)).toList();
  }

  /// Attribuer une salle à un cours
  Future<CreneauHoraire> attribuerSalle({
    required String coursId,
    required String salleId,
    required String jourSemaine,
    required String heureDebut,
    required String heureFin,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final creneau = CreneauHoraire(
      id: 'h${DateTime.now().millisecondsSinceEpoch}',
      coursId: coursId,
      salleId: salleId,
      dateDebut: DateTime.now(),
      dateFin: DateTime.now(),
      jourSemaine: jourSemaine,
      heureDebut: heureDebut,
      heureFin: heureFin,
    );
    _emploiDuTemps.add(creneau);
    return creneau;
  }
}
