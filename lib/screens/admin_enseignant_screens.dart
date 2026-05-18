// ============================================================
// lib/screens/enseignant/dashboard_enseignant.dart
// EduGest CI — Dashboard Enseignant · Soft Light
// ============================================================
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../../models/utilisateur.dart';
import '../../models/modeles.dart';
import '../../services/auth_service.dart';
import '../../services/academique_service.dart';

// ── PALETTE SOFT LIGHT (cohérente avec dashboard étudiant) ───
abstract class _D {
  static const bg      = Color(0xFFF5F6FA);
  static const surface = Color(0xFFFFFFFF);
  static const card    = Color(0xFFFFFFFF);
  static const border  = Color(0xFFE4E7F2);
  static const border2 = Color(0xFFCDD2E8);

  static const textPri = Color(0xFF1A1F36);
  static const textSec = Color(0xFF6B7299);
  static const textMut = Color(0xFFAAB0CC);

  // Teal — couleur identité enseignant
  static const teal    = Color(0xFF0D9488);
  static const tealLt  = Color(0xFFCCFBF1);
  static const tealSt  = Color(0xFF5EEAD4);

  static const indigo  = Color(0xFF6366F1);
  static const indigoLt= Color(0xFFE0E1FD);

  static const green   = Color(0xFF10B981);
  static const greenLt = Color(0xFFD1FAF0);

  static const amber   = Color(0xFFF59E0B);
  static const amberLt = Color(0xFFFEF3C7);

  static const red     = Color(0xFFEF4444);
  static const redLt   = Color(0xFFFEE2E2);
  static const redSt   = Color(0xFFFCA5A5);

  static const sky     = Color(0xFF0EA5E9);
  static const skyLt   = Color(0xFFE0F2FE);

  // Admin — violet
  static const violet  = Color(0xFF7C3AED);
  static const violetLt= Color(0xFFEDE9FE);
  static const violetSt= Color(0xFFC4B5FD);
}

TextStyle _h({double size = 16, FontWeight w = FontWeight.w700, Color c = _D.textPri}) =>
    GoogleFonts.nunito(fontSize: size, fontWeight: w, color: c);

TextStyle _t({double size = 13, FontWeight w = FontWeight.w400, Color c = _D.textSec, double ls = 0}) =>
    GoogleFonts.nunito(fontSize: size, fontWeight: w, color: c, letterSpacing: ls);

// ── APPBAR SOFT RÉUTILISABLE ─────────────────────────────────
class _SoftAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Color? accent;
  const _SoftAppBar({required this.title, this.actions, this.accent});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    backgroundColor: _D.surface,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    centerTitle: false,
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(height: 1, color: _D.border),
    ),
    leading: Navigator.canPop(context)
        ? GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _D.bg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _D.border),
              ),
              child: Center(child: FaIcon(FontAwesomeIcons.chevronLeft, size: 13, color: _D.textSec)),
            ),
          )
        : null,
    title: Text(title, style: _h(size: 16, w: FontWeight.w800)),
    actions: actions,
  );
}

class _Badge extends StatelessWidget {
  final String label;
  final Color bg, fg;
  const _Badge({required this.label, required this.bg, required this.fg});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: _t(size: 10, w: FontWeight.w700, c: fg)),
  );
}

// ═══════════════════════════════════════════════════════════════
// DASHBOARD ENSEIGNANT
// ═══════════════════════════════════════════════════════════════
class DashboardEnseignant extends StatefulWidget {
  const DashboardEnseignant({super.key});
  @override
  State<DashboardEnseignant> createState() => _DashboardEnseignantState();
}

class _DashboardEnseignantState extends State<DashboardEnseignant>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fade  = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();
  }

  @override
  void dispose() { _anim.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth       = context.watch<AuthService>();
    final enseignant = auth.utilisateur as Enseignant;
    final service    = context.read<AcademiqueService>();

    return Scaffold(
      backgroundColor: _D.bg,
      body: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Header ──────────────────────────────────
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 16, 16, 20),
                  color: _D.surface,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 46, height: 46,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: _D.tealLt),
                            child: Center(
                              child: Text(
                                enseignant.nom.isNotEmpty ? enseignant.nom[0].toUpperCase() : '?',
                                style: _h(size: 20, w: FontWeight.w800, c: _D.teal),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Espace enseignant', style: _t(size: 11, c: _D.textMut, w: FontWeight.w600)),
                                Text(enseignant.nom, style: _h(size: 15, w: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    _Badge(label: enseignant.grade, bg: _D.tealLt, fg: _D.teal),
                                    const SizedBox(width: 6),
                                    _Badge(label: enseignant.specialite, bg: _D.indigoLt, fg: _D.indigo),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: auth.seDeconnecter,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: _D.bg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: _D.border),
                              ),
                              child: const FaIcon(FontAwesomeIcons.arrowRightFromBracket, size: 15, color: _D.textSec),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: Container(height: 1, color: _D.border)),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([

                    // ── Stats ────────────────────────────
                    FutureBuilder<List<Cours>>(
                      future: service.getCoursByEnseignant(enseignant.id),
                      builder: (_, snap) {
                        final cours = snap.data ?? [];
                        final totalEtudiants = cours.fold(0, (t, c) => t + c.inscrits);
                        final loading = snap.connectionState == ConnectionState.waiting;
                        return Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                value: loading ? '--' : '${cours.length}',
                                label: 'Mes cours',
                                icon: FontAwesomeIcons.bookOpen,
                                color: _D.teal,
                                light: _D.tealLt,
                                loading: loading,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatCard(
                                value: loading ? '--' : '$totalEtudiants',
                                label: 'Étudiants',
                                icon: FontAwesomeIcons.userGroup,
                                color: _D.indigo,
                                light: _D.indigoLt,
                                loading: loading,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatCard(
                                value: '2024',
                                label: 'Année',
                                icon: FontAwesomeIcons.calendarDays,
                                color: _D.amber,
                                light: _D.amberLt,
                                loading: false,
                              ),
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 28),

                    // ── Mes cours ────────────────────────
                    Row(
                      children: [
                        const Text('📚', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 6),
                        Text('Mes cours', style: _h(size: 15, w: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    FutureBuilder<List<Cours>>(
                      future: service.getCoursByEnseignant(enseignant.id),
                      builder: (_, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(24),
                              child: CircularProgressIndicator(color: _D.teal),
                            ),
                          );
                        }
                        final cours = snap.data ?? [];
                        if (cours.isEmpty) {
                          return Center(child: Text('Aucun cours assigné.', style: _t(size: 13, c: _D.textMut)));
                        }
                        return Column(
                          children: cours.map((c) => _CoursCard(
                            cours: c,
                            onNotes: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => SaisieNotesScreen(cours: c)),
                            ),
                          )).toList(),
                        );
                      },
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── STAT CARD ────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color, light;
  final bool loading;
  const _StatCard({required this.value, required this.label, required this.icon, required this.color, required this.light, required this.loading});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: _D.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _D.border),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: light, borderRadius: BorderRadius.circular(9)),
          child: Center(child: FaIcon(icon, size: 14, color: color)),
        ),
        const SizedBox(height: 10),
        loading
            ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: color))
            : Text(value, style: _h(size: 20, w: FontWeight.w800, c: _D.textPri)),
        const SizedBox(height: 2),
        Text(label, style: _t(size: 10, w: FontWeight.w600, c: _D.textMut)),
      ],
    ),
  );
}

// ── COURS CARD ───────────────────────────────────────────────
class _CoursCard extends StatelessWidget {
  final Cours cours;
  final VoidCallback onNotes;
  const _CoursCard({required this.cours, required this.onNotes});

  @override
  Widget build(BuildContext context) {
    final ratio = cours.capaciteMax > 0 ? cours.inscrits / cours.capaciteMax : 0.0;
    final pct   = (ratio * 100).round();
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _D.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _D.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38, height: 38,
                decoration: BoxDecoration(color: _D.tealLt, borderRadius: BorderRadius.circular(11)),
                child: const Center(child: FaIcon(FontAwesomeIcons.chalkboardUser, size: 16, color: _D.teal)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cours.intitule, style: _h(size: 14, w: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        _Badge(label: cours.semestre, bg: _D.indigoLt, fg: _D.indigo),
                        const SizedBox(width: 6),
                        _Badge(label: '${cours.credits} crédits', bg: _D.amberLt, fg: _D.amber),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              FaIcon(FontAwesomeIcons.userGroup, size: 11, color: _D.textMut),
              const SizedBox(width: 5),
              Text('${cours.inscrits} / ${cours.capaciteMax} étudiants ($pct%)',
                  style: _t(size: 11, c: _D.textSec)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              backgroundColor: _D.tealLt,
              color: _D.teal,
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: onNotes,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: _D.teal,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const FaIcon(FontAwesomeIcons.penToSquare, size: 13, color: Colors.white),
                    const SizedBox(width: 8),
                    Text('Saisir les notes', style: _t(size: 13, w: FontWeight.w700, c: Colors.white)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// SAISIE DE NOTES — avec sélection d'étudiant inscrit
// ═══════════════════════════════════════════════════════════════
class SaisieNotesScreen extends StatefulWidget {
  final Cours cours;
  const SaisieNotesScreen({super.key, required this.cours});
  @override
  State<SaisieNotesScreen> createState() => _SaisieNotesScreenState();
}

class _SaisieNotesScreenState extends State<SaisieNotesScreen> {
  final _noteCtrl   = TextEditingController();
  String _type      = 'examen';
  String? _etudiantSelectionne; // id
  String? _etudiantNom;
  bool   _saving    = false;

  final _types = ['examen', 'partiel', 'tp', 'projet', 'cc'];

  IconData _typeIcon(String t) {
    switch (t) {
      case 'examen':  return FontAwesomeIcons.fileLines;
      case 'partiel': return FontAwesomeIcons.fileCircleCheck;
      case 'tp':      return FontAwesomeIcons.flask;
      case 'projet':  return FontAwesomeIcons.diagramProject;
      case 'cc':      return FontAwesomeIcons.penToSquare;
      default:        return FontAwesomeIcons.solidStar;
    }
  }

  Color _noteColor(double? v) {
    if (v == null) return _D.textMut;
    if (v >= 16)   return _D.green;
    if (v >= 12)   return _D.indigo;
    if (v >= 10)   return _D.amber;
    return _D.red;
  }

  Future<void> _sauvegarder() async {
    if (_etudiantSelectionne == null) {
      _showSnack('Veuillez sélectionner un étudiant.', _D.red);
      return;
    }
    final valeur = double.tryParse(_noteCtrl.text.replaceAll(',', '.'));
    if (valeur == null || valeur < 0 || valeur > 20) {
      _showSnack('Note invalide — entrez un nombre entre 0 et 20.', _D.red);
      return;
    }
    setState(() => _saving = true);
    try {
      await context.read<AcademiqueService>().saisirNote(
        etudiantId: _etudiantSelectionne!,
        coursId: widget.cours.id,
        valeur: valeur,
        type: _type,
        semestre: widget.cours.semestre,
      );
      if (!mounted) return;
      _showSnack('✓ Note de ${valeur.toStringAsFixed(1)}/20 enregistrée pour $_etudiantNom', _D.green);
      _noteCtrl.clear();
      setState(() { _etudiantSelectionne = null; _etudiantNom = null; });
    } catch (e) {
      if (mounted) _showSnack('Erreur lors de l\'enregistrement.', _D.red);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showSnack(String msg, Color bg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: _t(size: 13, c: Colors.white, w: FontWeight.w600)),
      backgroundColor: bg,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  void dispose() { _noteCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final service = context.read<AcademiqueService>();

    return Scaffold(
      backgroundColor: _D.bg,
      appBar: _SoftAppBar(title: 'Saisie des notes'),
      body: FutureBuilder<List<Inscription>>(
        // Récupère les étudiants déjà inscrits à ce cours
        future: service.getInscriptionsByCours(widget.cours.id),
        builder: (_, inscSnap) {
          if (inscSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _D.teal));
          }
          final inscriptions = inscSnap.data ?? [];

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
            children: [

              // ── Infos cours ───────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _D.tealLt,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _D.teal.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: const Center(child: FaIcon(FontAwesomeIcons.chalkboardUser, size: 18, color: _D.teal)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.cours.intitule, style: _h(size: 14, w: FontWeight.w800, c: _D.teal)),
                          const SizedBox(height: 3),
                          Text(
                            '${widget.cours.semestre} · ${inscriptions.length} étudiant${inscriptions.length > 1 ? 's' : ''} inscrit${inscriptions.length > 1 ? 's' : ''}',
                            style: _t(size: 11, c: _D.teal.withOpacity(0.7), w: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              if (inscriptions.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _D.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _D.border),
                  ),
                  child: Column(
                    children: [
                      const FaIcon(FontAwesomeIcons.userXmark, size: 28, color: _D.textMut),
                      const SizedBox(height: 10),
                      Text('Aucun étudiant inscrit', style: _h(size: 14, c: _D.textSec)),
                      const SizedBox(height: 4),
                      Text('Les inscriptions n\'ont pas encore eu lieu pour ce cours.',
                        style: _t(size: 12, c: _D.textMut), textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ] else ...[

                // ── Sélection étudiant ────────────────
                Text('1. Choisir l\'étudiant', style: _h(size: 13, w: FontWeight.w800, c: _D.textSec)),
                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: _D.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _D.border),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))],
                  ),
                  child: Column(
                    children: inscriptions.map((insc) {
                      final selected = _etudiantSelectionne == insc.etudiantId;
                      return GestureDetector(
                        onTap: () => setState(() {
                          _etudiantSelectionne = insc.etudiantId;
                          _etudiantNom         = insc.etudiantId;
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.all(4),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: selected ? _D.tealLt : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected ? _D.teal.withOpacity(0.4) : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34, height: 34,
                                decoration: BoxDecoration(
                                  color: selected ? _D.teal : _D.bg,
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    insc.etudiantId.isNotEmpty ? insc.etudiantId[0].toUpperCase() : '?',
                                    style: _h(size: 14, w: FontWeight.w800, c: selected ? Colors.white : _D.textSec),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(insc.etudiantId,
                                      style: _h(size: 13, w: FontWeight.w700,
                                        c: selected ? _D.teal : _D.textPri)),
                                    Text(insc.etudiantId,
                                      style: _t(size: 10, c: _D.textMut, ls: 0.3)),
                                  ],
                                ),
                              ),
                              if (selected)
                                const FaIcon(FontAwesomeIcons.circleCheck, size: 16, color: _D.teal),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Type d'évaluation ─────────────────
                Text('2. Type d\'évaluation', style: _h(size: 13, w: FontWeight.w800, c: _D.textSec)),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _types.map((t) {
                      final sel = _type == t;
                      return GestureDetector(
                        onTap: () => setState(() => _type = t),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(
                            color: sel ? _D.teal : _D.card,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: sel ? _D.teal : _D.border),
                          ),
                          child: Row(
                            children: [
                              FaIcon(_typeIcon(t), size: 12, color: sel ? Colors.white : _D.textSec),
                              const SizedBox(width: 6),
                              Text(t.toUpperCase(),
                                style: _t(size: 11, w: FontWeight.w700, c: sel ? Colors.white : _D.textSec)),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Saisie note ───────────────────────
                Text('3. Entrer la note', style: _h(size: 13, w: FontWeight.w800, c: _D.textSec)),
                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _D.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _D.border),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))],
                  ),
                  child: Column(
                    children: [
                      // Indicateur étudiant sélectionné
                      if (_etudiantSelectionne != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: _D.tealLt,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              const FaIcon(FontAwesomeIcons.userGraduate, size: 13, color: _D.teal),
                              const SizedBox(width: 8),
                              Text(
                                _etudiantNom ?? '',
                                style: _t(size: 12, w: FontWeight.w700, c: _D.teal),
                              ),
                            ],
                          ),
                        ),

                      // Champ note large
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: _D.bg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: _D.border2),
                              ),
                              child: TextField(
                                controller: _noteCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                textAlign: TextAlign.center,
                                style: _h(size: 32, w: FontWeight.w800, c: _noteColor(double.tryParse(_noteCtrl.text))),
                                decoration: InputDecoration(
                                  hintText: '0.0',
                                  hintStyle: _h(size: 32, w: FontWeight.w800, c: _D.textMut),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text('/20', style: _h(size: 22, w: FontWeight.w700, c: _D.textMut)),
                          ),
                        ],
                      ),

                      // Barre de progression de la note
                      const SizedBox(height: 12),
                      Builder(builder: (_) {
                        final v = double.tryParse(_noteCtrl.text.replaceAll(',', '.'));
                        final ratio = v != null ? (v / 20).clamp(0.0, 1.0) : 0.0;
                        final col = _noteColor(v);
                        return Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: ratio,
                                backgroundColor: _D.bg,
                                color: col,
                                minHeight: 6,
                              ),
                            ),
                            if (v != null) ...[
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerRight,
                                child: _Badge(
                                  label: _mention(v),
                                  bg: col.withOpacity(0.12),
                                  fg: col,
                                ),
                              ),
                            ],
                          ],
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // ── Bouton enregistrer ────────────────
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: _saving ? null : _sauvegarder,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: (_etudiantSelectionne != null && !_saving) ? _D.teal : _D.border,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: _saving
                            ? const SizedBox(width: 20, height: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const FaIcon(FontAwesomeIcons.floppyDisk, size: 15, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Text('Enregistrer la note',
                                    style: _t(size: 14, w: FontWeight.w700, c: Colors.white)),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),

                // ── Notes déjà saisies ────────────────
                const SizedBox(height: 28),
                Row(
                  children: [
                    const Text('📋', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text('Notes déjà saisies', style: _h(size: 13, w: FontWeight.w800, c: _D.textSec)),
                  ],
                ),
                const SizedBox(height: 10),
                FutureBuilder<List<Note>>(
                  future: service.getNotesByCours(widget.cours.id),
                  builder: (_, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: _D.teal));
                    }
                    final notes = snap.data ?? [];
                    if (notes.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _D.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _D.border),
                        ),
                        child: Center(child: Text('Aucune note saisie pour ce cours.', style: _t(size: 12, c: _D.textMut))),
                      );
                    }
                    return Column(
                      children: notes.map((n) => _NoteItem(note: n)).toList(),
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  String _mention(double m) {
    if (m >= 16) return 'Très Bien';
    if (m >= 14) return 'Bien';
    if (m >= 12) return 'Assez Bien';
    if (m >= 10) return 'Passable';
    return 'Ajourné';
  }
}

class _NoteItem extends StatelessWidget {
  final Note note;
  const _NoteItem({required this.note});

  Color get _color {
    if (note.valeur >= 16) return _D.green;
    if (note.valeur >= 12) return _D.indigo;
    if (note.valeur >= 10) return _D.amber;
    return _D.red;
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: _D.card,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _D.border),
    ),
    child: Row(
      children: [
        Container(width: 3, height: 36,
          decoration: BoxDecoration(color: _color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(note.etudiantId, style: _h(size: 13, w: FontWeight.w700)),
              Text('${note.type.toUpperCase()} · ${note.semestre}',
                style: _t(size: 10, c: _D.textMut, ls: 0.3)),
            ],
          ),
        ),
        Text(note.valeur.toStringAsFixed(1),
          style: _h(size: 18, w: FontWeight.w800, c: _color)),
        Text(' /20', style: _t(size: 10, c: _D.textMut)),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════════
// DASHBOARD ADMIN
// ═══════════════════════════════════════════════════════════════
class DashboardAdmin extends StatefulWidget {
  const DashboardAdmin({super.key});
  @override
  State<DashboardAdmin> createState() => _DashboardAdminState();
}

class _DashboardAdminState extends State<DashboardAdmin>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fade  = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();
  }

  @override
  void dispose() { _anim.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth    = context.watch<AuthService>();
    final admin   = auth.utilisateur as Admin;
    final service = context.read<AcademiqueService>();

    return Scaffold(
      backgroundColor: _D.bg,
      body: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── Header Admin ─────────────────────────
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 16, 16, 20),
                  color: _D.surface,
                  child: Row(
                    children: [
                      Container(
                        width: 46, height: 46,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: _D.violetLt),
                        child: const Center(child: FaIcon(FontAwesomeIcons.shieldHalved, size: 20, color: _D.violet)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Administration', style: _t(size: 11, c: _D.textMut, w: FontWeight.w600)),
                            Text(admin.nom, style: _h(size: 15, w: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                _Badge(label: admin.service, bg: _D.violetLt, fg: _D.violet),
                                const SizedBox(width: 6),
                                _Badge(label: 'Accès complet', bg: _D.greenLt, fg: _D.green),
                              ],
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: auth.seDeconnecter,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _D.bg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: _D.border),
                          ),
                          child: const FaIcon(FontAwesomeIcons.arrowRightFromBracket, size: 15, color: _D.textSec),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: Container(height: 1, color: _D.border)),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([

                    // ── Stats ────────────────────────────
                    FutureBuilder<List<Cours>>(
                      future: service.getTousCours(),
                      builder: (_, cSnap) => FutureBuilder<List<Salle>>(
                        future: service.getToutesSalles(),
                        builder: (_, sSnap) {
                          final loading = cSnap.connectionState == ConnectionState.waiting;
                          return Row(
                            children: [
                              Expanded(child: _StatCard(
                                value: loading ? '--' : '${cSnap.data?.length ?? 0}',
                                label: 'Cours actifs',
                                icon: FontAwesomeIcons.bookOpen,
                                color: _D.violet, light: _D.violetLt, loading: loading,
                              )),
                              const SizedBox(width: 10),
                              Expanded(child: _StatCard(
                                value: loading ? '--' : '${sSnap.data?.length ?? 0}',
                                label: 'Salles',
                                icon: FontAwesomeIcons.doorOpen,
                                color: _D.teal, light: _D.tealLt, loading: loading,
                              )),
                              const SizedBox(width: 10),
                              Expanded(child: _StatCard(
                                value: '3',
                                label: 'Rôles',
                                icon: FontAwesomeIcons.userShield,
                                color: _D.amber, light: _D.amberLt, loading: false,
                              )),
                            ],
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 28),

                    // ── Actions gestion ──────────────────
                    Row(
                      children: [
                        const Text('⚙️', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 6),
                        Text('Gestion', style: _h(size: 15, w: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    _AdminAction(
                      titre: 'Attribution des salles',
                      sous: 'Assigner les salles aux créneaux',
                      icon: FontAwesomeIcons.buildingColumns,
                      color: _D.violet,
                      light: _D.violetLt,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AttributionSallesScreen())),
                    ),
                    const SizedBox(height: 10),
                    _AdminAction(
                      titre: 'Gestion des inscriptions',
                      sous: 'Valider ou annuler des inscriptions',
                      icon: FontAwesomeIcons.clipboardCheck,
                      color: _D.teal,
                      light: _D.tealLt,
                      onTap: () {},
                    ),
                    const SizedBox(height: 10),
                    _AdminAction(
                      titre: 'Gestion des rôles',
                      sous: 'Attribuer les permissions utilisateurs',
                      icon: FontAwesomeIcons.userShield,
                      color: _D.amber,
                      light: _D.amberLt,
                      onTap: () {},
                    ),

                    const SizedBox(height: 28),

                    // ── Liste salles ─────────────────────
                    Row(
                      children: [
                        const Text('🏢', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 6),
                        Text('Salles disponibles', style: _h(size: 15, w: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 12),

                    FutureBuilder<List<Salle>>(
                      future: service.getToutesSalles(),
                      builder: (_, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(color: _D.violet),
                          ));
                        }
                        final salles = snap.data ?? [];
                        return Column(
                          children: salles.map((s) => _SalleCard(salle: s)).toList(),
                        );
                      },
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── ADMIN ACTION TILE ────────────────────────────────────────
class _AdminAction extends StatefulWidget {
  final String titre, sous;
  final IconData icon;
  final Color color, light;
  final VoidCallback onTap;
  const _AdminAction({required this.titre, required this.sous, required this.icon, required this.color, required this.light, required this.onTap});
  @override
  State<_AdminAction> createState() => _AdminActionState();
}

class _AdminActionState extends State<_AdminAction> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => setState(() => _pressed = true),
    onTapUp: (_) { setState(() => _pressed = false); widget.onTap(); },
    onTapCancel: () => setState(() => _pressed = false),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      transform: Matrix4.identity()..scale(_pressed ? 0.98 : 1.0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _D.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _D.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0,2))],
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: widget.light, borderRadius: BorderRadius.circular(12)),
            child: Center(child: FaIcon(widget.icon, size: 18, color: widget.color)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.titre, style: _h(size: 14, w: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(widget.sous, style: _t(size: 11, c: _D.textMut)),
              ],
            ),
          ),
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(color: widget.light, borderRadius: BorderRadius.circular(8)),
            child: Center(child: FaIcon(FontAwesomeIcons.chevronRight, size: 11, color: widget.color)),
          ),
        ],
      ),
    ),
  );
}

// ── SALLE CARD ───────────────────────────────────────────────
class _SalleCard extends StatelessWidget {
  final Salle salle;
  const _SalleCard({required this.salle});

  Color get _typeColor {
    switch (salle.type.toLowerCase()) {
      case 'amphi': return _D.violet;
      case 'tp':    return _D.teal;
      case 'td':    return _D.sky;
      default:      return _D.indigo;
    }
  }
  Color get _typeLt {
    switch (salle.type.toLowerCase()) {
      case 'amphi': return _D.violetLt;
      case 'tp':    return _D.tealLt;
      case 'td':    return _D.skyLt;
      default:      return _D.indigoLt;
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: _D.card,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _D.border),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0,2))],
    ),
    child: Row(
      children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(color: _typeLt, borderRadius: BorderRadius.circular(10)),
          child: Center(child: FaIcon(FontAwesomeIcons.doorOpen, size: 16, color: _typeColor)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(salle.nom, style: _h(size: 13, w: FontWeight.w700)),
              Text('${salle.batiment} · ${salle.capacite} places',
                style: _t(size: 11, c: _D.textMut)),
            ],
          ),
        ),
        _Badge(label: salle.type.toUpperCase(), bg: _typeLt, fg: _typeColor),
      ],
    ),
  );
}

// ═══════════════════════════════════════════════════════════════
// ATTRIBUTION SALLES — Admin
// ═══════════════════════════════════════════════════════════════
class AttributionSallesScreen extends StatefulWidget {
  const AttributionSallesScreen({super.key});
  @override
  State<AttributionSallesScreen> createState() => _AttributionSallesScreenState();
}

class _AttributionSallesScreenState extends State<AttributionSallesScreen> {
  String? _coursId, _salleId;
  String  _jour       = 'Lundi';
  String  _heureDebut = '08:00';
  String  _heureFin   = '10:00';
  bool    _saving     = false;

  final _jours  = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi'];
  final _heures = ['07:30','08:00','09:00','10:00','11:00','12:00','13:00','14:00','15:00','16:00','17:00','18:00'];

  Future<void> _attribuer() async {
    if (_coursId == null || _salleId == null) {
      _snack('Veuillez sélectionner un cours et une salle.', _D.red); return;
    }
    setState(() => _saving = true);
    try {
      await context.read<AcademiqueService>().attribuerSalle(
        coursId: _coursId!, salleId: _salleId!,
        jourSemaine: _jour, heureDebut: _heureDebut, heureFin: _heureFin,
      );
      if (mounted) {
        _snack('✓ Salle attribuée avec succès !', _D.green);
        setState(() { _coursId = null; _salleId = null; });
      }
    } catch (_) {
      if (mounted) _snack('Erreur lors de l\'attribution.', _D.red);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String msg, Color bg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg, style: _t(size: 13, c: Colors.white, w: FontWeight.w600)),
    backgroundColor: bg,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ));

  @override
  Widget build(BuildContext context) {
    final service = context.read<AcademiqueService>();
    return Scaffold(
      backgroundColor: _D.bg,
      appBar: _SoftAppBar(title: 'Attribution des salles'),
      body: FutureBuilder<List<Cours>>(
        future: service.getTousCours(),
        builder: (_, cSnap) => FutureBuilder<List<Salle>>(
          future: service.getToutesSalles(),
          builder: (_, sSnap) {
            if (!cSnap.hasData || !sSnap.hasData) {
              return const Center(child: CircularProgressIndicator(color: _D.violet));
            }
            final cours  = cSnap.data!;
            final salles = sSnap.data!;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              children: [

                // Infos bandeau
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _D.violetLt,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _D.violet.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      const FaIcon(FontAwesomeIcons.circleInfo, size: 15, color: _D.violet),
                      const SizedBox(width: 10),
                      Expanded(child: Text(
                        'Assignez une salle à un cours pour un créneau horaire précis.',
                        style: _t(size: 12, c: _D.violet, w: FontWeight.w600),
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ── Sélection cours ───────────────────
                Text('Cours', style: _h(size: 13, w: FontWeight.w800, c: _D.textSec)),
                const SizedBox(height: 8),
                _DropSection(
                  child: DropdownButtonFormField<String>(
                    value: _coursId,
                    hint: Text('Sélectionner un cours', style: _t(size: 13, c: _D.textMut)),
                    items: cours.map((c) => DropdownMenuItem(
                      value: c.id,
                      child: Text(c.intitule, overflow: TextOverflow.ellipsis,
                        style: _t(size: 13, c: _D.textPri, w: FontWeight.w600)),
                    )).toList(),
                    onChanged: (v) => setState(() => _coursId = v),
                    decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 14)),
                  ),
                ),

                const SizedBox(height: 14),

                // ── Sélection salle ───────────────────
                Text('Salle', style: _h(size: 13, w: FontWeight.w800, c: _D.textSec)),
                const SizedBox(height: 8),
                _DropSection(
                  child: DropdownButtonFormField<String>(
                    value: _salleId,
                    hint: Text('Sélectionner une salle', style: _t(size: 13, c: _D.textMut)),
                    items: salles.map((s) => DropdownMenuItem(
                      value: s.id,
                      child: Text('${s.nom} · ${s.batiment} (${s.capacite} places)',
                        style: _t(size: 13, c: _D.textPri, w: FontWeight.w600)),
                    )).toList(),
                    onChanged: (v) => setState(() => _salleId = v),
                    decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 14)),
                  ),
                ),

                const SizedBox(height: 14),

                // ── Jour ──────────────────────────────
                Text('Jour', style: _h(size: 13, w: FontWeight.w800, c: _D.textSec)),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _jours.map((j) {
                      final sel = _jour == j;
                      return GestureDetector(
                        onTap: () => setState(() => _jour = j),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                          decoration: BoxDecoration(
                            color: sel ? _D.violet : _D.card,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: sel ? _D.violet : _D.border),
                          ),
                          child: Text(j, style: _t(size: 12, w: FontWeight.w700, c: sel ? Colors.white : _D.textSec)),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 14),

                // ── Horaires ──────────────────────────
                Text('Horaire', style: _h(size: 13, w: FontWeight.w800, c: _D.textSec)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Début', style: _t(size: 11, c: _D.textMut)),
                          const SizedBox(height: 4),
                          _DropSection(
                            child: DropdownButtonFormField<String>(
                              value: _heureDebut,
                              items: _heures.map((h) => DropdownMenuItem(
                                value: h,
                                child: Text(h, style: _t(size: 13, w: FontWeight.w700, c: _D.textPri)),
                              )).toList(),
                              onChanged: (v) => setState(() => _heureDebut = v!),
                              decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 14)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 18, 10, 0),
                      child: Text('→', style: _h(size: 18, c: _D.textMut)),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Fin', style: _t(size: 11, c: _D.textMut)),
                          const SizedBox(height: 4),
                          _DropSection(
                            child: DropdownButtonFormField<String>(
                              value: _heureFin,
                              items: _heures.map((h) => DropdownMenuItem(
                                value: h,
                                child: Text(h, style: _t(size: 13, w: FontWeight.w700, c: _D.textPri)),
                              )).toList(),
                              onChanged: (v) => setState(() => _heureFin = v!),
                              decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 14)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ── Bouton attribuer ──────────────────
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: _saving ? null : _attribuer,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: (_coursId != null && _salleId != null && !_saving) ? _D.violet : _D.border,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: _saving
                            ? const SizedBox(width: 20, height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const FaIcon(FontAwesomeIcons.check, size: 14, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Text('Attribuer la salle',
                                    style: _t(size: 14, w: FontWeight.w700, c: Colors.white)),
                                ],
                              ),
                      ),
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

// Conteneur dropdown soft
class _DropSection extends StatelessWidget {
  final Widget child;
  const _DropSection({required this.child});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: _D.card,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: _D.border),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0,2))],
    ),
    child: child,
  );
}