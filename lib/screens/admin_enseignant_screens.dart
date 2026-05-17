// ============================================================
// lib/screens/enseignant/dashboard_enseignant.dart
// ============================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/utilisateur.dart';
import '../../models/modeles.dart';
import '../../services/auth_service.dart';
import '../../services/academique_service.dart';
import '../../utils/theme.dart';
import '../../widgets/stat_card.dart';

class DashboardEnseignant extends StatelessWidget {
  const DashboardEnseignant({super.key});

  @override
  Widget build(BuildContext context) {
    final enseignant = context.watch<AuthService>().utilisateur as Enseignant;
    final service = context.read<AcademiqueService>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Dr. ${enseignant.nom.split(' ').last}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthService>().seDeconnecter(),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profil
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppTheme.secondary, Color(0xFF00695C)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white24,
                  child: Text(enseignant.nom[0], style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(enseignant.nom, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(enseignant.grade, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    Text('Spécialité : ${enseignant.specialite}', style: const TextStyle(color: Colors.white60, fontSize: 12)),
                  ],
                )),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Stats
          FutureBuilder<List<Cours>>(
            future: service.getCoursByEnseignant(enseignant.id),
            builder: (context, snap) {
              final cours = snap.data ?? [];
              return Row(children: [
                Expanded(child: StatCard(titre: 'Mes cours', valeur: '${cours.length}', icone: Icons.book, couleur: AppTheme.secondary)),
                const SizedBox(width: 12),
                Expanded(child: StatCard(titre: 'Étudiants', valeur: '${cours.fold(0, (t, c) => t + c.inscrits)}', icone: Icons.group, couleur: AppTheme.colorEtudiant)),
              ]);
            },
          ),
          const SizedBox(height: 24),

          // Mes cours
          const Text('Mes cours', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 12),
          FutureBuilder<List<Cours>>(
            future: service.getCoursByEnseignant(enseignant.id),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              return Column(
                children: (snap.data ?? []).map((c) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFE0F2F1),
                      child: Icon(Icons.class_, color: AppTheme.secondary),
                    ),
                    title: Text(c.intitule, style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Text('${c.semestre} — ${c.inscrits}/${c.capaciteMax} étudiants — ${c.credits} crédits'),
                    trailing: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 12)),
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SaisieNotesScreen(cours: c))),
                      child: const Text('Notes', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                )).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ============================================================
// lib/screens/enseignant/saisie_notes_screen.dart
// ============================================================
class SaisieNotesScreen extends StatefulWidget {
  final Cours cours;
  const SaisieNotesScreen({super.key, required this.cours});
  @override
  State<SaisieNotesScreen> createState() => _SaisieNotesScreenState();
}

class _SaisieNotesScreenState extends State<SaisieNotesScreen> {
  final _noteCtrl = TextEditingController();
  String _type = 'examen';
  final _types = ['examen', 'partiel', 'tp', 'projet'];
  bool _saving = false;

  Future<void> _sauvegarder() async {
    final valeur = double.tryParse(_noteCtrl.text);
    if (valeur == null || valeur < 0 || valeur > 20) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Note invalide (0-20)'), backgroundColor: AppTheme.danger));
      return;
    }
    setState(() => _saving = true);
    final service = context.read<AcademiqueService>();
    await service.saisirNote(
      etudiantId: 'e001', // En prod, l'enseignant choisit l'étudiant
      coursId: widget.cours.id,
      valeur: valeur,
      type: _type,
      semestre: widget.cours.semestre,
    );
    setState(() => _saving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ Note enregistrée'), backgroundColor: AppTheme.success));
      _noteCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Notes — ${widget.cours.intitule}')),
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Saisir une note', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _type,
                    items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t.toUpperCase()))).toList(),
                    onChanged: (v) => setState(() => _type = v!),
                    decoration: const InputDecoration(labelText: "Type d'évaluation"),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _noteCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Note (sur 20)', suffixText: '/20'),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _sauvegarder,
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.secondary),
                      child: _saving ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2) : const Text('Enregistrer'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ============================================================
// lib/screens/admin/dashboard_admin.dart
// ============================================================
class DashboardAdmin extends StatelessWidget {
  const DashboardAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AuthService>().utilisateur as Admin;
    final service = context.read<AcademiqueService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration'),
        backgroundColor: AppTheme.colorAdmin,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthService>().seDeconnecter(),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profil
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [AppTheme.colorAdmin, AppTheme.colorAdmin.withOpacity(0.7)]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const CircleAvatar(radius: 28, backgroundColor: Colors.white24, child: Icon(Icons.admin_panel_settings, color: Colors.white, size: 28)),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(admin.nom, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                    Text('Service : ${admin.service}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    const Text('Accès complet', style: TextStyle(color: Colors.white60, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Stats
          FutureBuilder<List<Salle>>(
            future: service.getToutesSalles(),
            builder: (context, sSnap) => FutureBuilder<List<Cours>>(
              future: service.getTousCours(),
              builder: (context, cSnap) => Row(children: [
                Expanded(child: StatCard(titre: 'Cours actifs', valeur: '${cSnap.data?.length ?? 0}', icone: Icons.book, couleur: AppTheme.colorAdmin)),
                const SizedBox(width: 12),
                Expanded(child: StatCard(titre: 'Salles', valeur: '${sSnap.data?.length ?? 0}', icone: Icons.room, couleur: AppTheme.secondary)),
              ]),
            ),
          ),
          const SizedBox(height: 24),

          // Actions admin
          const Text('Gestion', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 12),
          _ActionTile(titre: 'Attribution des salles', sousTitre: 'Assigner des salles aux cours', icone: Icons.room_preferences, couleur: AppTheme.colorAdmin, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AttributionSallesScreen()))),
          const SizedBox(height: 8),
          _ActionTile(titre: 'Gestion des inscriptions', sousTitre: 'Valider ou annuler des inscriptions', icone: Icons.how_to_reg, couleur: AppTheme.secondary, onTap: () {}),
          const SizedBox(height: 8),
          _ActionTile(titre: 'Gestion des rôles', sousTitre: 'Attribuer les permissions', icone: Icons.manage_accounts, couleur: AppTheme.accent, onTap: () {}),

          // Liste salles
          const SizedBox(height: 24),
          const Text('Salles disponibles', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 12),
          FutureBuilder<List<Salle>>(
            future: service.getToutesSalles(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
              return Column(
                children: (snap.data ?? []).map((s) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.colorAdmin.withOpacity(0.1),
                      child: const Icon(Icons.room, color: AppTheme.colorAdmin, size: 20),
                    ),
                    title: Text(s.nom, style: const TextStyle(fontWeight: FontWeight.w500)),
                    subtitle: Text('${s.batiment} — ${s.type.toUpperCase()} — ${s.capacite} places'),
                    trailing: Chip(label: Text(s.type), backgroundColor: AppTheme.colorAdmin.withOpacity(0.1), labelStyle: const TextStyle(color: AppTheme.colorAdmin, fontSize: 11)),
                  ),
                )).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String titre, sousTitre;
  final IconData icone;
  final Color couleur;
  final VoidCallback onTap;
  const _ActionTile({required this.titre, required this.sousTitre, required this.icone, required this.couleur, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: couleur.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(12),
        color: couleur.withOpacity(0.04),
      ),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: couleur.withOpacity(0.15), borderRadius: BorderRadius.circular(10)), child: Icon(icone, color: couleur)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titre, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(sousTitre, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          ])),
          Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
        ],
      ),
    ),
  );
}

// ============================================================
// lib/screens/admin/attribution_salles_screen.dart
// ============================================================
class AttributionSallesScreen extends StatefulWidget {
  const AttributionSallesScreen({super.key});
  @override
  State<AttributionSallesScreen> createState() => _AttributionSallesScreenState();
}

class _AttributionSallesScreenState extends State<AttributionSallesScreen> {
  String? _coursSelectionne, _salleSelectionnee, _jour = 'Lundi';
  String _heureDebut = '08:00', _heureFin = '10:00';
  bool _saving = false;

  final _jours = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi'];
  final _heures = ['08:00', '10:00', '12:00', '14:00', '16:00', '18:00'];

  Future<void> _attribuer() async {
    if (_coursSelectionne == null || _salleSelectionnee == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sélectionnez un cours et une salle')));
      return;
    }
    setState(() => _saving = true);
    await context.read<AcademiqueService>().attribuerSalle(
      coursId: _coursSelectionne!,
      salleId: _salleSelectionnee!,
      jourSemaine: _jour!,
      heureDebut: _heureDebut,
      heureFin: _heureFin,
    );
    setState(() => _saving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ Salle attribuée'), backgroundColor: AppTheme.success));
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<AcademiqueService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Attribution des salles'), backgroundColor: AppTheme.colorAdmin),
      body: FutureBuilder<List<Cours>>(
        future: service.getTousCours(),
        builder: (ctx, cSnap) => FutureBuilder<List<Salle>>(
          future: service.getToutesSalles(),
          builder: (ctx, sSnap) {
            if (!cSnap.hasData || !sSnap.hasData) return const Center(child: CircularProgressIndicator());
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Nouvelle attribution', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _coursSelectionne,
                          hint: const Text('Sélectionner un cours'),
                          items: cSnap.data!.map((c) => DropdownMenuItem(value: c.id, child: Text(c.intitule, overflow: TextOverflow.ellipsis))).toList(),
                          onChanged: (v) => setState(() => _coursSelectionne = v),
                          decoration: const InputDecoration(labelText: 'Cours'),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _salleSelectionnee,
                          hint: const Text('Sélectionner une salle'),
                          items: sSnap.data!.map((s) => DropdownMenuItem(value: s.id, child: Text('${s.nom} (${s.capacite} places)'))).toList(),
                          onChanged: (v) => setState(() => _salleSelectionnee = v),
                          decoration: const InputDecoration(labelText: 'Salle'),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _jour,
                          items: _jours.map((j) => DropdownMenuItem(value: j, child: Text(j))).toList(),
                          onChanged: (v) => setState(() => _jour = v),
                          decoration: const InputDecoration(labelText: 'Jour'),
                        ),
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(child: DropdownButtonFormField<String>(
                            value: _heureDebut,
                            items: _heures.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(),
                            onChanged: (v) => setState(() => _heureDebut = v!),
                            decoration: const InputDecoration(labelText: 'Début'),
                          )),
                          const SizedBox(width: 12),
                          Expanded(child: DropdownButtonFormField<String>(
                            value: _heureFin,
                            items: _heures.map((h) => DropdownMenuItem(value: h, child: Text(h))).toList(),
                            onChanged: (v) => setState(() => _heureFin = v!),
                            decoration: const InputDecoration(labelText: 'Fin'),
                          )),
                        ]),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _saving ? null : _attribuer,
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.colorAdmin),
                            icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.check),
                            label: const Text('Attribuer la salle'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
