import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/utilisateur.dart';
import '../../services/auth_service.dart';
import '../../services/academique_service.dart';
import '../../utils/theme.dart';
import '../../models/modeles.dart';
import '../../widgets/stat_card.dart';


class DashboardEtudiant extends StatelessWidget {
  const DashboardEtudiant({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final etudiant = auth.utilisateur as Etudiant;
    final service = context.read<AcademiqueService>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Bonjour, ${etudiant.nom.split(' ').first}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => auth.seDeconnecter(),
            tooltip: 'Déconnexion',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => Future.delayed(const Duration(seconds: 1)),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Carte profil étudiant
            _ProfilCard(etudiant: etudiant),
            const SizedBox(height: 20),

            // Stats rapides
            const Text('Vue d\'ensemble', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FutureBuilder<List<Inscription>>(
                    future: service.getInscriptionsByEtudiant(etudiant.id),
                    builder: (context, snap) => StatCard(
                      titre: 'Cours inscrits',
                      valeur: '${snap.data?.length ?? 0}',
                      icone: Icons.book,
                      couleur: AppTheme.colorEtudiant,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FutureBuilder<List<Note>>(
                    future: service.getNotesByEtudiant(etudiant.id),
                    builder: (context, snap) {
                      final notes = snap.data ?? [];
                      final moy = notes.isEmpty
                          ? 0.0
                          : notes.map((n) => n.valeur).reduce((a, b) => a + b) / notes.length;
                      return StatCard(
                        titre: 'Moyenne générale',
                        valeur: notes.isEmpty ? '--' : moy.toStringAsFixed(1),
                        icone: Icons.bar_chart,
                        couleur: AppTheme.secondary,
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Menu principal
            const Text('Mes services', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _MenuCard(
                  titre: 'Mes notes',
                  icone: Icons.grade,
                  couleur: AppTheme.colorEtudiant,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotesScreen())),
                ),
                _MenuCard(
                  titre: 'Inscription',
                  icone: Icons.app_registration,
                  couleur: AppTheme.secondary,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InscriptionScreen())),
                ),
                _MenuCard(
                  titre: 'Emploi du temps',
                  icone: Icons.calendar_today,
                  couleur: AppTheme.accent,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmploiDuTempsScreen())),
                ),
                _MenuCard(
                  titre: 'Résultats',
                  icone: Icons.emoji_events,
                  couleur: AppTheme.colorAdmin,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ResultatsScreen())),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfilCard extends StatelessWidget {
  final Etudiant etudiant;
  const _ProfilCard({required this.etudiant});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.primaryLight]),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.white24,
              child: Text(
                etudiant.nom.isNotEmpty ? etudiant.nom[0] : '?',
                style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(etudiant.nom, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                  Text('${etudiant.filiere} — Année ${etudiant.annee}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  Text('Matricule : ${etudiant.matricule}', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
              child: const Text('Étudiant', style: TextStyle(color: Colors.white, fontSize: 12)),
            ),
          ],
        ),
      );
}

class _MenuCard extends StatelessWidget {
  final String titre;
  final IconData icone;
  final Color couleur;
  final VoidCallback onTap;
  const _MenuCard({required this.titre, required this.icone, required this.couleur, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: couleur.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: couleur.withOpacity(0.2)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icone, size: 36, color: couleur),
              const SizedBox(height: 8),
              Text(titre, style: TextStyle(fontWeight: FontWeight.w600, color: couleur, fontSize: 13), textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}


class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String _semestreFiltre = 'Tous';
  final _semestres = ['Tous', 'S1', 'S2', 'S3', 'S4'];

  @override
  Widget build(BuildContext context) {
    final etudiant = context.read<AuthService>().utilisateur as Etudiant;
    final service = context.read<AcademiqueService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mes notes')),
      body: Column(
        children: [
          // Filtre semestre
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _semestres
                    .map((s) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(s),
                            selected: _semestreFiltre == s,
                            onSelected: (_) => setState(() => _semestreFiltre = s),
                            selectedColor: AppTheme.primary,
                            labelStyle: TextStyle(color: _semestreFiltre == s ? Colors.white : null),
                          ),
                        ))
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<List<Note>>(
              future: service.getNotesByEtudiant(etudiant.id),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final notes = snap.data ?? [];
                final filtrees = _semestreFiltre == 'Tous'
                    ? notes
                    : notes.where((n) => n.semestre == _semestreFiltre).toList();

                if (filtrees.isEmpty) {
                  return const Center(child: Text('Aucune note disponible.'));
                }

                final moy = filtrees.map((n) => n.valeur).reduce((a, b) => a + b) / filtrees.length;
                final resultatMock = ResultatAcademique(etudiantId: etudiant.id, semestre: _semestreFiltre, notes: filtrees);

                return Column(
                  children: [
                    // Carte de la moyenne du semestre filtré
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: getMentionColor(resultatMock.mention).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: getMentionColor(resultatMock.mention).withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Moyenne', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                                Text(moy.toStringAsFixed(2), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                              ],
                            ),
                            Chip(
                              label: Text(resultatMock.mention),
                              backgroundColor: getMentionColor(resultatMock.mention),
                              labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filtrees.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final note = filtrees[i];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: getMentionColor(note.mention).withOpacity(0.15),
                                child: Icon(getTypeIcon(note.type), color: getMentionColor(note.mention), size: 20),
                              ),
                              title: Text('Cours ${note.coursId}', style: const TextStyle(fontWeight: FontWeight.w500)),
                              subtitle: Text('${note.type.toUpperCase()} — ${note.semestre}', style: const TextStyle(fontSize: 12)),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    note.valeur.toStringAsFixed(1),
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: getMentionColor(note.mention)),
                                  ),
                                  Text('/20', style: TextStyle(color: Colors.grey[400], fontSize: 11)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// FONCTIONS UTILITAIRES / HELPERS COMPLÉMENTAIRES
// ============================================================

Color getMentionColor(String mention) {
  switch (mention.toLowerCase()) {
    case 'excellent':
    case 'très bien':
      return Colors.green[700] ?? Colors.green;
    case 'bien':
    case 'assez bien':
      return AppTheme.success;
    case 'passable':
      return AppTheme.accent;
    case 'ajourné':
    case 'insuffisant':
    default:
      return AppTheme.danger;
  }
}

IconData getTypeIcon(String type) {
  switch (type.toLowerCase()) {
    case 'examen':
    case 'final':
      return Icons.assignment;
    case 'cc':
    case 'devoir':
      return Icons.edit_note;
    case 'tp':
      return Icons.biotech;
    default:
      return Icons.grade;
  }
}


class InscriptionScreen extends StatefulWidget {
  const InscriptionScreen({super.key});
  @override
  State<InscriptionScreen> createState() => _InscriptionScreenState();
}

class _InscriptionScreenState extends State<InscriptionScreen> {
  Future<void> _inscrire(Cours cours) async {
    final etudiant = context.read<AuthService>().utilisateur as Etudiant;
    final service = context.read<AcademiqueService>();
    final inscription = await service.inscrireEtudiant(etudiant.id, cours.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(inscription != null ? '✓ Inscrit à ${cours.intitule}' : 'Cours complet !'),
      backgroundColor: inscription != null ? AppTheme.success : AppTheme.danger,
    ));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<AcademiqueService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Inscription aux cours')),
      body: FutureBuilder<List<Cours>>(
        future: service.getTousCours(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final cours = snap.data ?? [];
          if (cours.isEmpty) return const Center(child: Text('Aucun cours disponible actuellement.'));

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cours.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final c = cours[i];
              final ratio = c.capaciteMax > 0 ? (c.inscrits / c.capaciteMax) : 0.0;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(c.intitule, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15))),
                          Chip(
                            label: Text(c.semestre),
                            backgroundColor: AppTheme.primary.withOpacity(0.1),
                            labelStyle: const TextStyle(color: AppTheme.primary, fontSize: 11),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 14, color: AppTheme.accent),
                          Text(' ${c.credits} crédits', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                          const SizedBox(width: 12),
                          const Icon(Icons.people, size: 14, color: AppTheme.textSecondary),
                          Text(' ${c.inscrits}/${c.capaciteMax}', style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: ratio > 1 ? 1 : ratio,
                        backgroundColor: Colors.grey[200],
                        color: ratio >= 1 ? AppTheme.danger : ratio >= 0.8 ? AppTheme.accent : AppTheme.success,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: c.estDisponible ? () => _inscrire(c) : null,
                          style: ElevatedButton.styleFrom(backgroundColor: c.estDisponible ? AppTheme.primary : Colors.grey),
                          child: Text(c.estDisponible ? "S'inscrire" : 'Cours complet'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}// ============================================================


class EmploiDuTempsScreen extends StatelessWidget {
  const EmploiDuTempsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final etudiant = context.read<AuthService>().utilisateur as Etudiant;
    final service = context.read<AcademiqueService>();
    final jours = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi'];

    return Scaffold(
      appBar: AppBar(title: const Text('Emploi du temps')),
      body: FutureBuilder<List<CreneauHoraire>>(
        future: service.getEmploiDuTemps(etudiant.id),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final creneaux = snap.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: jours.length,
            itemBuilder: (_, i) {
              final jour = jours[i];
              final du = creneaux.where((c) => c.jourSemaine == jour).toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(jour, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primary, fontSize: 15)),
                  ),
                  if (du.isEmpty)
                    const Padding(
                        padding: EdgeInsets.only(left: 8, bottom: 16),
                        child: Text('Aucun cours', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)))
                  else
                    ...du.map((c) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const CircleAvatar(backgroundColor: Color(0xFFE3F2FD), child: Icon(Icons.access_time, color: AppTheme.primary, size: 20)),
                            title: Text('Cours ${c.coursId}', style: const TextStyle(fontWeight: FontWeight.w500)),
                            subtitle: Text('Salle ${c.salleId} — ${c.heureDebut} → ${c.heureFin}'),
                          ),
                        )),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
// ============================================================

class ResultatsScreen extends StatelessWidget {
  const ResultatsScreen({super.key});
  final _semestres = const ['S1', 'S2', 'S3', 'S4'];

  @override
  Widget build(BuildContext context) {
    final etudiant = context.read<AuthService>().utilisateur as Etudiant;
    final service = context.read<AcademiqueService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Résultats académiques')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _semestres.length,
        itemBuilder: (_, i) {
          final sem = _semestres[i];
          return FutureBuilder<ResultatAcademique>(
            future: service.getResultatAcademique(etudiant.id, sem),
            builder: (context, snap) {
              final res = snap.data;
              if (res == null || res.notes.isEmpty) return const SizedBox.shrink();
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Semestre $sem', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                          Chip(
                            label: Text(res.estAdmis ? 'Admis' : 'Ajourné'),
                            backgroundColor: res.estAdmis ? AppTheme.success : AppTheme.danger,
                            labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                          ),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Moyenne : ${res.moyenneGenerale.toStringAsFixed(2)}/20', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          Text(res.mention, style: TextStyle(color: getMentionColor(res.mention), fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}