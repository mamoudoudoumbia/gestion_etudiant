// ============================================================
// lib/screens/etudiant/dashboard_etudiant.dart
// EduGest CI — Dashboard Étudiant · Design Premium Glassmorphism
// Même logique, refonte visuelle complète
// ============================================================
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../../models/utilisateur.dart';
import '../../services/auth_service.dart';
import '../../services/academique_service.dart';
import '../../models/modeles.dart';

// ── PALETTE COHÉRENTE AVEC LE LOGIN ─────────────────────────
abstract class _D {
  static const bg1      = Color(0xFF0F0A1E);
  static const bg2      = Color(0xFF1A1035);
  static const surface  = Color(0xFF1E1740);
  static const card     = Color(0xFF251E4A);
  static const border   = Color(0xFF352D5E);

  static const white    = Color(0xFFFFFFFF);
  static const textPri  = Color(0xFFF0EEFF);
  static const textSec  = Color(0xFF9B93C8);
  static const textMut  = Color(0xFF5A5280);

  static const violet   = Color(0xFF6C47FF);
  static const violetLt = Color(0xFFAB85FF);
  static const coral    = Color(0xFFFF6B6B);
  static const mint     = Color(0xFF06D6A0);
  static const amber    = Color(0xFFFFB347);
  static const sky      = Color(0xFF38BDF8);
}

// ── TYPOGRAPHIES ─────────────────────────────────────────────
TextStyle _h({double size = 20, FontWeight w = FontWeight.w700, Color c = _D.textPri}) =>
    GoogleFonts.nunito(fontSize: size, fontWeight: w, color: c);

TextStyle _t({double size = 13, FontWeight w = FontWeight.w400, Color c = _D.textSec, double ls = 0}) =>
    GoogleFonts.nunito(fontSize: size, fontWeight: w, color: c, letterSpacing: ls);

// ── ÉCRAN PRINCIPAL ──────────────────────────────────────────
class DashboardEtudiant extends StatefulWidget {
  const DashboardEtudiant({super.key});
  @override
  State<DashboardEtudiant> createState() => _DashboardEtudiantState();
}

class _DashboardEtudiantState extends State<DashboardEtudiant>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fade  = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();
  }

  @override
  void dispose() { _anim.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final auth      = context.watch<AuthService>();
    final etudiant  = auth.utilisateur as Etudiant;
    final service   = context.read<AcademiqueService>();

    return Scaffold(
      backgroundColor: _D.bg1,
      body: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ── AppBar immersive ──────────────────────────
              _SliverHeader(etudiant: etudiant, onLogout: auth.seDeconnecter),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([

                    const SizedBox(height: 24),

                    // ── Stats rapides ─────────────────────
                    _SectionLabel(label: 'Vue d\'ensemble', emoji: '📊'),
                    const SizedBox(height: 14),
                    _StatsRow(etudiant: etudiant, service: service),

                    const SizedBox(height: 32),

                    // ── Menu services ─────────────────────
                    _SectionLabel(label: 'Mes services', emoji: '🎯'),
                    const SizedBox(height: 14),
                    _MenuGrid(context: context),

                    const SizedBox(height: 32),

                    // ── Aperçu notes récentes ──────────────
                    _SectionLabel(label: 'Notes récentes', emoji: '📝'),
                    const SizedBox(height: 14),
                    _RecentNotes(etudiant: etudiant, service: service),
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

// ── SLIVER HEADER HERO ───────────────────────────────────────
class _SliverHeader extends StatelessWidget {
  final Etudiant etudiant;
  final VoidCallback onLogout;
  const _SliverHeader({required this.etudiant, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        height: 260,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF3D1FA8), Color(0xFF6C47FF), Color(0xFF9B59B6)],
          ),
        ),
        child: Stack(
          children: [
            // Blob déco top-right
            Positioned(top: -50, right: -50,
              child: Container(width: 200, height: 200,
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), shape: BoxShape.circle))),
            Positioned(bottom: 20, left: -30,
              child: Container(width: 140, height: 140,
                decoration: BoxDecoration(color: _D.coral.withOpacity(0.15), shape: BoxShape.circle))),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top bar
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('EduGest CI',
                          style: _h(size: 16, w: FontWeight.w800, c: Colors.white.withOpacity(0.9))),
                        GestureDetector(
                          onTap: onLogout,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withOpacity(0.2)),
                            ),
                            child: Row(
                              children: [
                                const FaIcon(FontAwesomeIcons.arrowRightFromBracket, size: 12, color: Colors.white),
                                const SizedBox(width: 6),
                                Text('Quitter', style: _t(size: 12, w: FontWeight.w600, c: Colors.white)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Profil
                    Row(
                      children: [
                        // Avatar
                        Container(
                          width: 64, height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF6B6B), Color(0xFFFFB347)],
                            ),
                            boxShadow: [
                              BoxShadow(color: _D.coral.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 6)),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              etudiant.nom.isNotEmpty ? etudiant.nom[0].toUpperCase() : '?',
                              style: _h(size: 26, w: FontWeight.w800, c: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Bonjour 👋', style: _t(size: 13, c: Colors.white.withOpacity(0.7))),
                              Text(
                                etudiant.nom,
                                style: _h(size: 22, w: FontWeight.w800, c: Colors.white),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  _HeroBadge(label: etudiant.filiere, color: _D.mint),
                                  const SizedBox(width: 8),
                                  _HeroBadge(label: 'Année ${etudiant.annee}', color: _D.amber),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Matricule
                    Text(
                      'Matricule : ${etudiant.matricule}',
                      style: _t(size: 11, c: Colors.white.withOpacity(0.45), ls: 0.5),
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
}

class _HeroBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _HeroBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: color.withOpacity(0.2),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.5)),
    ),
    child: Text(label, style: _t(size: 11, w: FontWeight.w700, c: color)),
  );
}

// ── LABEL DE SECTION ─────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label, emoji;
  const _SectionLabel({required this.label, required this.emoji});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(emoji, style: const TextStyle(fontSize: 18)),
      const SizedBox(width: 8),
      Text(label, style: _h(size: 16, w: FontWeight.w800)),
    ],
  );
}

// ── STATS ROW ────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final Etudiant etudiant;
  final AcademiqueService service;
  const _StatsRow({required this.etudiant, required this.service});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FutureBuilder<List<Inscription>>(
            future: service.getInscriptionsByEtudiant(etudiant.id),
            builder: (_, snap) => _StatGlass(
              value: '${snap.data?.length ?? 0}',
              label: 'Cours inscrits',
              icon: FontAwesomeIcons.bookOpen,
              color: _D.violet,
              loading: snap.connectionState == ConnectionState.waiting,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FutureBuilder<List<Note>>(
            future: service.getNotesByEtudiant(etudiant.id),
            builder: (_, snap) {
              final notes = snap.data ?? [];
              final moy = notes.isEmpty
                  ? 0.0
                  : notes.map((n) => n.valeur).reduce((a, b) => a + b) / notes.length;
              return _StatGlass(
                value: notes.isEmpty ? '--' : moy.toStringAsFixed(1),
                label: 'Moyenne générale',
                icon: FontAwesomeIcons.chartLine,
                color: _D.mint,
                loading: snap.connectionState == ConnectionState.waiting,
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatGlass(
            value: 'S${etudiant.annee * 2 - 1}',
            label: 'Semestre actuel',
            icon: FontAwesomeIcons.calendarDays,
            color: _D.amber,
            loading: false,
          ),
        ),
      ],
    );
  }
}

class _StatGlass extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color;
  final bool loading;
  const _StatGlass({
    required this.value, required this.label,
    required this.icon, required this.color, required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.25)),
        boxShadow: [BoxShadow(color: color.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
            child: Center(child: FaIcon(icon, size: 15, color: color)),
          ),
          const SizedBox(height: 12),
          loading
              ? SizedBox(height: 22, width: 22,
                  child: CircularProgressIndicator(strokeWidth: 2, color: color))
              : Text(value, style: _h(size: 22, w: FontWeight.w800, c: _D.textPri)),
          const SizedBox(height: 2),
          Text(label, style: _t(size: 10, w: FontWeight.w600, c: _D.textMut)),
        ],
      ),
    );
  }
}

// ── GRILLE MENU ──────────────────────────────────────────────
class _MenuGrid extends StatelessWidget {
  final BuildContext context;
  const _MenuGrid({required this.context});

  @override
  Widget build(BuildContext ctx) {
    final items = [
      _MenuItem(
        titre: 'Mes notes', sous: 'Résultats & moyennes',
        icon: FontAwesomeIcons.solidStar, color: _D.amber,
        onTap: () => Navigator.push(context, _route(const NotesScreen())),
      ),
      _MenuItem(
        titre: 'Inscription', sous: 'Choisir mes cours',
        icon: FontAwesomeIcons.pen, color: _D.violet,
        onTap: () => Navigator.push(context, _route(const InscriptionScreen())),
      ),
      _MenuItem(
        titre: 'Emploi du temps', sous: 'Planning hebdo',
        icon: FontAwesomeIcons.calendarCheck, color: _D.sky,
        onTap: () => Navigator.push(context, _route(const EmploiDuTempsScreen())),
      ),
      _MenuItem(
        titre: 'Résultats', sous: 'Admissions & mentions',
        icon: FontAwesomeIcons.trophy, color: _D.mint,
        onTap: () => Navigator.push(context, _route(const ResultatsScreen())),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 1.15,
      ),
      itemCount: items.length,
      itemBuilder: (_, i) => _MenuTile(item: items[i]),
    );
  }

  PageRoute _route(Widget page) => MaterialPageRoute(builder: (_) => page);
}

class _MenuItem {
  final String titre, sous;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _MenuItem({required this.titre, required this.sous, required this.icon, required this.color, required this.onTap});
}

class _MenuTile extends StatefulWidget {
  final _MenuItem item;
  const _MenuTile({required this.item});
  @override
  State<_MenuTile> createState() => _MenuTileState();
}

class _MenuTileState extends State<_MenuTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); item.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.identity()..scale(_pressed ? 0.96 : 1.0),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _D.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: item.color.withOpacity(0.25)),
          boxShadow: [
            BoxShadow(
              color: item.color.withOpacity(_pressed ? 0.2 : 0.1),
              blurRadius: _pressed ? 30 : 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [item.color.withOpacity(0.3), item.color.withOpacity(0.1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(child: FaIcon(item.icon, size: 18, color: item.color)),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.titre, style: _h(size: 14, w: FontWeight.w800, c: _D.textPri)),
                const SizedBox(height: 2),
                Text(item.sous, style: _t(size: 10, c: _D.textMut)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── NOTES RÉCENTES ───────────────────────────────────────────
class _RecentNotes extends StatelessWidget {
  final Etudiant etudiant;
  final AcademiqueService service;
  const _RecentNotes({required this.etudiant, required this.service});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Note>>(
      future: service.getNotesByEtudiant(etudiant.id),
      builder: (_, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(color: _D.violet),
            ),
          );
        }
        final notes = snap.data ?? [];
        if (notes.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _D.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _D.border),
            ),
            child: Center(
              child: Text('Aucune note disponible.', style: _t(size: 14, c: _D.textMut)),
            ),
          );
        }

        final recent = notes.take(4).toList();
        return Column(
          children: recent.map((note) => _NoteRow(note: note)).toList(),
        );
      },
    );
  }
}

class _NoteRow extends StatelessWidget {
  final Note note;
  const _NoteRow({required this.note});

  Color get _color {
    if (note.valeur >= 16) return _D.mint;
    if (note.valeur >= 12) return _D.violet;
    if (note.valeur >= 10) return _D.amber;
    return _D.coral;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: _D.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _D.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: _color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: FaIcon(_typeIcon(note.type), size: 16, color: _color),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cours ${note.coursId}', style: _h(size: 13, w: FontWeight.w700, c: _D.textPri)),
                const SizedBox(height: 2),
                Text(
                  '${note.type.toUpperCase()} · ${note.semestre}',
                  style: _t(size: 10, c: _D.textMut, ls: 0.3),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                note.valeur.toStringAsFixed(1),
                style: _h(size: 20, w: FontWeight.w800, c: _color),
              ),
              Text('/20', style: _t(size: 10, c: _D.textMut)),
            ],
          ),
        ],
      ),
    );
  }

  IconData _typeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'examen':
      case 'final': return FontAwesomeIcons.fileLines;
      case 'cc':
      case 'devoir': return FontAwesomeIcons.penToSquare;
      case 'tp': return FontAwesomeIcons.flask;
      default: return FontAwesomeIcons.solidStar;
    }
  }
}

// ============================================================
// ÉCRANS SECONDAIRES — même charte dark premium
// ============================================================

// ── NOTES ────────────────────────────────────────────────────
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String _filtre = 'Tous';
  final _semestres = ['Tous', 'S1', 'S2', 'S3', 'S4'];

  @override
  Widget build(BuildContext context) {
    final etudiant = context.read<AuthService>().utilisateur as Etudiant;
    final service  = context.read<AcademiqueService>();

    return Scaffold(
      backgroundColor: _D.bg1,
      appBar: _DarkAppBar(title: 'Mes notes'),
      body: Column(
        children: [
          // Filtre chips
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _semestres.map((s) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _filtre = s),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _filtre == s ? _D.violet : _D.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _filtre == s ? _D.violet : _D.border,
                        ),
                      ),
                      child: Text(
                        s,
                        style: _t(size: 13, w: FontWeight.w600,
                          c: _filtre == s ? Colors.white : _D.textSec),
                      ),
                    ),
                  ),
                )).toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<List<Note>>(
              future: service.getNotesByEtudiant(etudiant.id),
              builder: (_, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: _D.violet));
                }
                final notes = snap.data ?? [];
                final filtrees = _filtre == 'Tous'
                    ? notes : notes.where((n) => n.semestre == _filtre).toList();

                if (filtrees.isEmpty) {
                  return Center(child: Text('Aucune note.', style: _t(size: 14, c: _D.textMut)));
                }

                final moy = filtrees.map((n) => n.valeur).reduce((a, b) => a + b) / filtrees.length;
                final couleurMoy = moy >= 14 ? _D.mint : moy >= 10 ? _D.amber : _D.coral;

                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // Carte moyenne
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [couleurMoy.withOpacity(0.2), couleurMoy.withOpacity(0.05)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: couleurMoy.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Moyenne', style: _t(size: 12, c: _D.textMut)),
                              Text(
                                moy.toStringAsFixed(2),
                                style: _h(size: 36, w: FontWeight.w800, c: couleurMoy),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: couleurMoy.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: couleurMoy.withOpacity(0.4)),
                            ),
                            child: Text(
                              _mention(moy),
                              style: _t(size: 13, w: FontWeight.w700, c: couleurMoy),
                            ),
                          ),
                        ],
                      ),
                    ),

                    ...filtrees.map((note) => _NoteRow(note: note)),
                  ],
                );
              },
            ),
          ),
        ],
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

// ── INSCRIPTION ───────────────────────────────────────────────
class InscriptionScreen extends StatefulWidget {
  const InscriptionScreen({super.key});
  @override
  State<InscriptionScreen> createState() => _InscriptionScreenState();
}

class _InscriptionScreenState extends State<InscriptionScreen> {
  Future<void> _inscrire(Cours cours) async {
    final etudiant = context.read<AuthService>().utilisateur as Etudiant;
    final service  = context.read<AcademiqueService>();
    final inscription = await service.inscrireEtudiant(etudiant.id, cours.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(inscription != null ? '✓ Inscrit à ${cours.intitule}' : 'Cours complet !'),
      backgroundColor: inscription != null ? _D.mint : _D.coral,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<AcademiqueService>();
    return Scaffold(
      backgroundColor: _D.bg1,
      appBar: _DarkAppBar(title: 'Inscription aux cours'),
      body: FutureBuilder<List<Cours>>(
        future: service.getTousCours(),
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _D.violet));
          }
          final cours = snap.data ?? [];
          if (cours.isEmpty) {
            return Center(child: Text('Aucun cours disponible.', style: _t(size: 14, c: _D.textMut)));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cours.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final c = cours[i];
              final ratio = c.capaciteMax > 0 ? (c.inscrits / c.capaciteMax) : 0.0;
              final couleur = ratio >= 1 ? _D.coral : ratio >= 0.8 ? _D.amber : _D.mint;

              return Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _D.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _D.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(c.intitule, style: _h(size: 14, w: FontWeight.w700, c: _D.textPri)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _D.violet.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: _D.violet.withOpacity(0.3)),
                          ),
                          child: Text(c.semestre, style: _t(size: 11, w: FontWeight.w600, c: _D.violetLt)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        FaIcon(FontAwesomeIcons.solidStar, size: 12, color: _D.amber),
                        Text(' ${c.credits} crédits', style: _t(size: 12, c: _D.textMut)),
                        const SizedBox(width: 14),
                        FaIcon(FontAwesomeIcons.userGroup, size: 12, color: _D.textMut),
                        Text(' ${c.inscrits}/${c.capaciteMax}', style: _t(size: 12, c: _D.textMut)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: ratio > 1 ? 1 : ratio,
                        backgroundColor: _D.border,
                        color: couleur,
                        minHeight: 5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: c.estDisponible ? () => _inscrire(c) : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            gradient: c.estDisponible
                                ? const LinearGradient(colors: [_D.violet, Color(0xFFAB68FF)])
                                : null,
                            color: c.estDisponible ? null : _D.border,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              c.estDisponible ? "S'inscrire" : 'Cours complet',
                              style: _t(size: 14, w: FontWeight.w700,
                                c: c.estDisponible ? Colors.white : _D.textMut),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ── EMPLOI DU TEMPS ───────────────────────────────────────────
class EmploiDuTempsScreen extends StatelessWidget {
  const EmploiDuTempsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final etudiant = context.read<AuthService>().utilisateur as Etudiant;
    final service  = context.read<AcademiqueService>();
    final jours = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi'];
    final couleurs = [_D.violet, _D.sky, _D.mint, _D.amber, _D.coral];

    return Scaffold(
      backgroundColor: _D.bg1,
      appBar: _DarkAppBar(title: 'Emploi du temps'),
      body: FutureBuilder<List<CreneauHoraire>>(
        future: service.getEmploiDuTemps(etudiant.id),
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _D.violet));
          }
          final creneaux = snap.data ?? [];

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: jours.length,
            itemBuilder: (_, i) {
              final jour = jours[i];
              final couleur = couleurs[i % couleurs.length];
              final du = creneaux.where((c) => c.jourSemaine == jour).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Container(width: 4, height: 16,
                          decoration: BoxDecoration(color: couleur, borderRadius: BorderRadius.circular(2))),
                        const SizedBox(width: 10),
                        Text(jour, style: _h(size: 15, w: FontWeight.w800, c: couleur)),
                      ],
                    ),
                  ),
                  if (du.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: 14, bottom: 16),
                      child: Text('Aucun cours ce jour', style: _t(size: 12, c: _D.textMut)),
                    )
                  else
                    ...du.map((c) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _D.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border(left: BorderSide(color: couleur, width: 3)),
                      ),
                      child: Row(
                        children: [
                          FaIcon(FontAwesomeIcons.clock, size: 13, color: couleur),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Cours ${c.coursId}', style: _h(size: 13, w: FontWeight.w700, c: _D.textPri)),
                                Text('${c.heureDebut} → ${c.heureFin} · Salle ${c.salleId}',
                                  style: _t(size: 11, c: _D.textMut)),
                              ],
                            ),
                          ),
                        ],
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

// ── RÉSULTATS ─────────────────────────────────────────────────
class ResultatsScreen extends StatelessWidget {
  const ResultatsScreen({super.key});
  final _semestres = const ['S1', 'S2', 'S3', 'S4'];

  @override
  Widget build(BuildContext context) {
    final etudiant = context.read<AuthService>().utilisateur as Etudiant;
    final service  = context.read<AcademiqueService>();

    return Scaffold(
      backgroundColor: _D.bg1,
      appBar: _DarkAppBar(title: 'Résultats académiques'),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _semestres.length,
        itemBuilder: (_, i) {
          final sem = _semestres[i];
          return FutureBuilder<ResultatAcademique>(
            future: service.getResultatAcademique(etudiant.id, sem),
            builder: (_, snap) {
              final res = snap.data;
              if (res == null || res.notes.isEmpty) return const SizedBox.shrink();

              final couleur = res.estAdmis ? _D.mint : _D.coral;

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _D.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: couleur.withOpacity(0.3)),
                  boxShadow: [BoxShadow(color: couleur.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 8))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Semestre $sem', style: _h(size: 17, w: FontWeight.w800, c: _D.textPri)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: couleur.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: couleur.withOpacity(0.4)),
                          ),
                          child: Text(
                            res.estAdmis ? '✓ Admis' : '✗ Ajourné',
                            style: _t(size: 12, w: FontWeight.w700, c: couleur),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(height: 1, color: _D.border),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Moyenne générale', style: _t(size: 11, c: _D.textMut)),
                            Text(
                              '${res.moyenneGenerale.toStringAsFixed(2)} / 20',
                              style: _h(size: 22, w: FontWeight.w800, c: _D.textPri),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: _D.violet.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(res.mention, style: _t(size: 13, w: FontWeight.w700, c: _D.violetLt)),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ── APPBAR SOMBRE RÉUTILISABLE ────────────────────────────────
class _DarkAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const _DarkAppBar({required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    backgroundColor: _D.bg1,
    elevation: 0,
    centerTitle: false,
    leading: GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: _D.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: _D.border)),
        child: const Center(child: FaIcon(FontAwesomeIcons.chevronLeft, size: 14, color: _D.textSec)),
      ),
    ),
    title: Text(title, style: _h(size: 17, w: FontWeight.w800)),
  );
}

// ── HELPERS ───────────────────────────────────────────────────
Color getMentionColor(String mention) {
  switch (mention.toLowerCase()) {
    case 'excellent':
    case 'très bien': return _D.mint;
    case 'bien':
    case 'assez bien': return _D.violet;
    case 'passable': return _D.amber;
    default: return _D.coral;
  }
}

IconData getTypeIcon(String type) {
  switch (type.toLowerCase()) {
    case 'examen':
    case 'final': return FontAwesomeIcons.fileLines;
    case 'cc':
    case 'devoir': return FontAwesomeIcons.penToSquare;
    case 'tp': return FontAwesomeIcons.flask;
    default: return FontAwesomeIcons.solidStar;
  }
}