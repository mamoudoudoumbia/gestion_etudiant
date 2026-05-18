// ============================================================
// lib/screens/etudiant/dashboard_etudiant.dart
// EduGest CI — Dashboard Étudiant · Thème Soft Light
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

// ── PALETTE SOFT LIGHT ───────────────────────────────────────
abstract class _D {
  static const bg       = Color(0xFFF5F6FA);
  static const bg2      = Color(0xFFEEF0F8);
  static const surface  = Color(0xFFFFFFFF);
  static const card     = Color(0xFFFFFFFF);
  static const border   = Color(0xFFE4E7F2);
  static const border2  = Color(0xFFCDD2E8);

  static const textPri  = Color(0xFF1A1F36);
  static const textSec  = Color(0xFF6B7299);
  static const textMut  = Color(0xFFAAB0CC);

  static const indigo   = Color(0xFF6366F1);
  static const indigoLt = Color(0xFFE0E1FD);
  static const indigoSt = Color(0xFFA5A6F6);

  static const green    = Color(0xFF10B981);
  static const greenLt  = Color(0xFFD1FAF0);
  static const greenSt  = Color(0xFF6EE7C7);

  static const amber    = Color(0xFFF59E0B);
  static const amberLt  = Color(0xFFFEF3C7);
  static const amberSt  = Color(0xFFFCD34D);

  static const red      = Color(0xFFEF4444);
  static const redLt    = Color(0xFFFEE2E2);
  static const redSt    = Color(0xFFFCA5A5);

  static const sky      = Color(0xFF0EA5E9);
  static const skyLt    = Color(0xFFE0F2FE);
  static const skySt    = Color(0xFF7DD3FC);

  static const pink     = Color(0xFFEC4899);
  static const pinkLt   = Color(0xFFFCE7F3);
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
    final auth     = context.watch<AuthService>();
    final etudiant = auth.utilisateur as Etudiant;
    final service  = context.read<AcademiqueService>();

    return Scaffold(
      backgroundColor: _D.bg,
      body: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _SliverHeader(etudiant: etudiant, onLogout: auth.seDeconnecter),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 20),
                    _StatsRow(etudiant: etudiant, service: service),
                    const SizedBox(height: 28),
                    _SectionLabel(label: 'Mes services', emoji: '🎯'),
                    const SizedBox(height: 12),
                    _QuickActions(context: context),
                    const SizedBox(height: 28),
                    _SectionLabel(label: 'Notes récentes', emoji: '📝'),
                    const SizedBox(height: 12),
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

// ── SLIVER HEADER ────────────────────────────────────────────
class _SliverHeader extends StatelessWidget {
  final Etudiant etudiant;
  final VoidCallback onLogout;
  const _SliverHeader({required this.etudiant, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 16, 16, 20),
        decoration: const BoxDecoration(
          color: _D.surface,
          border: Border(bottom: BorderSide(color: _D.border, width: 1)),
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _D.indigoLt,
              ),
              child: Center(
                child: Text(
                  etudiant.nom.isNotEmpty ? etudiant.nom[0].toUpperCase() : '?',
                  style: _h(size: 20, w: FontWeight.w800, c: _D.indigo),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bonjour 👋', style: _t(size: 11, c: _D.textMut, w: FontWeight.w600)),
                  Text(etudiant.nom, style: _h(size: 16, w: FontWeight.w800, c: _D.textPri)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _Badge(label: etudiant.filiere, bg: _D.indigoLt, fg: _D.indigo),
                      const SizedBox(width: 6),
                      _Badge(label: 'Année ${etudiant.annee}', bg: _D.amberLt, fg: _D.amber),
                    ],
                  ),
                ],
              ),
            ),
            // Logout
            GestureDetector(
              onTap: onLogout,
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
    );
  }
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

// ── SECTION LABEL ────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String label, emoji;
  const _SectionLabel({required this.label, required this.emoji});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(emoji, style: const TextStyle(fontSize: 16)),
      const SizedBox(width: 6),
      Text(label, style: _h(size: 15, w: FontWeight.w800, c: _D.textPri)),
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
            builder: (_, snap) => _StatCard(
              value: '${snap.data?.length ?? 0}',
              label: 'Cours',
              icon: FontAwesomeIcons.bookOpen,
              color: _D.indigo,
              light: _D.indigoLt,
              loading: snap.connectionState == ConnectionState.waiting,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FutureBuilder<List<Note>>(
            future: service.getNotesByEtudiant(etudiant.id),
            builder: (_, snap) {
              final notes = snap.data ?? [];
              final moy = notes.isEmpty
                  ? 0.0
                  : notes.map((n) => n.valeur).reduce((a, b) => a + b) / notes.length;
              return _StatCard(
                value: notes.isEmpty ? '--' : moy.toStringAsFixed(1),
                label: 'Moyenne',
                icon: FontAwesomeIcons.chartLine,
                color: _D.green,
                light: _D.greenLt,
                loading: snap.connectionState == ConnectionState.waiting,
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            value: 'S${etudiant.annee * 2 - 1}',
            label: 'Semestre',
            icon: FontAwesomeIcons.calendarDays,
            color: _D.amber,
            light: _D.amberLt,
            loading: false,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final Color color, light;
  final bool loading;
  const _StatCard({
    required this.value, required this.label,
    required this.icon, required this.color,
    required this.light, required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _D.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _D.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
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
              ? SizedBox(height: 20, width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: color))
              : Text(value, style: _h(size: 20, w: FontWeight.w800, c: _D.textPri)),
          const SizedBox(height: 2),
          Text(label, style: _t(size: 10, w: FontWeight.w600, c: _D.textMut)),
        ],
      ),
    );
  }
}

// ── QUICK ACTIONS (scroll horizontal) ────────────────────────
class _QuickActions extends StatelessWidget {
  final BuildContext context;
  const _QuickActions({required this.context});

  @override
  Widget build(BuildContext ctx) {
    final items = [
      _QItem(label: 'Mes notes', icon: FontAwesomeIcons.solidStar, color: _D.indigo, light: _D.indigoLt,
          onTap: () => Navigator.push(context, _route(const NotesScreen()))),
      _QItem(label: 'Inscription', icon: FontAwesomeIcons.pen, color: _D.green, light: _D.greenLt,
          onTap: () => Navigator.push(context, _route(const InscriptionScreen()))),
      _QItem(label: 'Planning', icon: FontAwesomeIcons.calendarCheck, color: _D.sky, light: _D.skyLt,
          onTap: () => Navigator.push(context, _route(const EmploiDuTempsScreen()))),
      _QItem(label: 'Résultats', icon: FontAwesomeIcons.trophy, color: _D.amber, light: _D.amberLt,
          onTap: () => Navigator.push(context, _route(const ResultatsScreen()))),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((item) => Padding(
          padding: const EdgeInsets.only(right: 10),
          child: _QTile(item: item),
        )).toList(),
      ),
    );
  }

  PageRoute _route(Widget page) => MaterialPageRoute(builder: (_) => page);
}

class _QItem {
  final String label;
  final IconData icon;
  final Color color, light;
  final VoidCallback onTap;
  const _QItem({required this.label, required this.icon, required this.color, required this.light, required this.onTap});
}

class _QTile extends StatefulWidget {
  final _QItem item;
  const _QTile({required this.item});
  @override
  State<_QTile> createState() => _QTileState();
}

class _QTileState extends State<_QTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); item.onTap(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        transform: Matrix4.identity()..scale(_pressed ? 0.95 : 1.0),
        child: Column(
          children: [
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                color: item.light,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: item.color.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(color: item.color.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 4)),
                ],
              ),
              child: Center(child: FaIcon(item.icon, size: 22, color: item.color)),
            ),
            const SizedBox(height: 6),
            Text(item.label, style: _t(size: 11, w: FontWeight.w700, c: _D.textSec)),
          ],
        ),
      ),
    );
  }
}

// ── RECENT NOTES ─────────────────────────────────────────────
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
              child: CircularProgressIndicator(color: _D.indigo),
            ),
          );
        }
        final notes = snap.data ?? [];
        if (notes.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _D.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _D.border),
            ),
            child: Center(child: Text('Aucune note disponible.', style: _t(size: 13, c: _D.textMut))),
          );
        }
        return Column(
          children: notes.take(4).map((n) => _NoteRow(note: n)).toList(),
        );
      },
    );
  }
}

class _NoteRow extends StatelessWidget {
  final Note note;
  const _NoteRow({required this.note});

  Color get _color {
    if (note.valeur >= 16) return _D.green;
    if (note.valeur >= 12) return _D.indigo;
    if (note.valeur >= 10) return _D.amber;
    return _D.red;
  }

  Color get _lightColor {
    if (note.valeur >= 16) return _D.greenLt;
    if (note.valeur >= 12) return _D.indigoLt;
    if (note.valeur >= 10) return _D.amberLt;
    return _D.redLt;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _D.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _D.border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          // Barre de couleur gauche
          Container(width: 3, height: 40, decoration: BoxDecoration(color: _color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 12),
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: _lightColor, borderRadius: BorderRadius.circular(10)),
            child: Center(child: FaIcon(_typeIcon(note.type), size: 14, color: _color)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cours ${note.coursId}', style: _h(size: 13, w: FontWeight.w700, c: _D.textPri)),
                const SizedBox(height: 2),
                Text('${note.type.toUpperCase()} · ${note.semestre}', style: _t(size: 10, c: _D.textMut, ls: 0.3)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(note.valeur.toStringAsFixed(1), style: _h(size: 18, w: FontWeight.w800, c: _color)),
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
// ÉCRANS SECONDAIRES
// ============================================================

// ── APPBAR SOFT ───────────────────────────────────────────────
class _SoftAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const _SoftAppBar({required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    backgroundColor: _D.surface,
    elevation: 0,
    centerTitle: false,
    surfaceTintColor: Colors.transparent,
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(height: 1, color: _D.border),
    ),
    leading: GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Container(
        margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _D.bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _D.border),
        ),
        child: const Center(child: FaIcon(FontAwesomeIcons.chevronLeft, size: 13, color: _D.textSec)),
      ),
    ),
    title: Text(title, style: _h(size: 16, w: FontWeight.w800, c: _D.textPri)),
  );
}

// ── NOTES SCREEN ─────────────────────────────────────────────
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
      backgroundColor: _D.bg,
      appBar: _SoftAppBar(title: 'Mes notes'),
      body: Column(
        children: [
          // Chips filtre
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _semestres.map((s) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _filtre = s),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        color: _filtre == s ? _D.indigo : _D.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _filtre == s ? _D.indigo : _D.border),
                      ),
                      child: Text(s, style: _t(size: 12, w: FontWeight.w700,
                        c: _filtre == s ? Colors.white : _D.textSec)),
                    ),
                  ),
                )).toList(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: FutureBuilder<List<Note>>(
              future: service.getNotesByEtudiant(etudiant.id),
              builder: (_, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: _D.indigo));
                }
                final notes = snap.data ?? [];
                final filtrees = _filtre == 'Tous'
                    ? notes : notes.where((n) => n.semestre == _filtre).toList();
                if (filtrees.isEmpty) {
                  return Center(child: Text('Aucune note.', style: _t(size: 13, c: _D.textMut)));
                }
                final moy = filtrees.map((n) => n.valeur).reduce((a, b) => a + b) / filtrees.length;
                Color mc = moy >= 14 ? _D.green : moy >= 10 ? _D.amber : _D.red;
                Color mcLt = moy >= 14 ? _D.greenLt : moy >= 10 ? _D.amberLt : _D.redLt;

                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // Bannière moyenne
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: mcLt,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: mc.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Moyenne générale', style: _t(size: 11, c: mc.withOpacity(0.7), w: FontWeight.w600)),
                              Text(moy.toStringAsFixed(2), style: _h(size: 34, w: FontWeight.w800, c: mc)),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(_mention(moy), style: _t(size: 13, w: FontWeight.w700, c: mc)),
                          ),
                        ],
                      ),
                    ),
                    ...filtrees.map((n) => _NoteRow(note: n)),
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

// ── INSCRIPTION SCREEN ────────────────────────────────────────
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
      backgroundColor: inscription != null ? _D.green : _D.red,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final service = context.read<AcademiqueService>();
    return Scaffold(
      backgroundColor: _D.bg,
      appBar: _SoftAppBar(title: 'Inscription aux cours'),
      body: FutureBuilder<List<Cours>>(
        future: service.getTousCours(),
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _D.indigo));
          }
          final cours = snap.data ?? [];
          if (cours.isEmpty) {
            return Center(child: Text('Aucun cours disponible.', style: _t(size: 13, c: _D.textMut)));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cours.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              final c = cours[i];
              final ratio = c.capaciteMax > 0 ? (c.inscrits / c.capaciteMax) : 0.0;
              final couleur = ratio >= 1 ? _D.red : ratio >= 0.8 ? _D.amber : _D.green;
              final couleurLt = ratio >= 1 ? _D.redLt : ratio >= 0.8 ? _D.amberLt : _D.greenLt;
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _D.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _D.border),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0,2))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(c.intitule, style: _h(size: 14, w: FontWeight.w700, c: _D.textPri))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(color: _D.indigoLt, borderRadius: BorderRadius.circular(10)),
                          child: Text(c.semestre, style: _t(size: 11, w: FontWeight.w700, c: _D.indigo)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        FaIcon(FontAwesomeIcons.solidStar, size: 11, color: _D.amber),
                        Text(' ${c.credits} crédits', style: _t(size: 11, c: _D.textSec)),
                        const SizedBox(width: 12),
                        FaIcon(FontAwesomeIcons.userGroup, size: 11, color: _D.textMut),
                        Text(' ${c.inscrits}/${c.capaciteMax}', style: _t(size: 11, c: _D.textSec)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: ratio.clamp(0.0, 1.0),
                        backgroundColor: couleurLt,
                        color: couleur,
                        minHeight: 4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: c.estDisponible ? () => _inscrire(c) : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: c.estDisponible ? _D.indigo : _D.bg,
                            borderRadius: BorderRadius.circular(10),
                            border: c.estDisponible ? null : Border.all(color: _D.border),
                          ),
                          child: Center(
                            child: Text(
                              c.estDisponible ? "S'inscrire" : 'Cours complet',
                              style: _t(size: 13, w: FontWeight.w700,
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
    final couleurs = [_D.indigo, _D.sky, _D.green, _D.amber, _D.pink];
    final couleursLt = [_D.indigoLt, _D.skyLt, _D.greenLt, _D.amberLt, _D.pinkLt];

    return Scaffold(
      backgroundColor: _D.bg,
      appBar: _SoftAppBar(title: 'Emploi du temps'),
      body: FutureBuilder<List<CreneauHoraire>>(
        future: service.getEmploiDuTemps(etudiant.id),
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _D.indigo));
          }
          final creneaux = snap.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: jours.length,
            itemBuilder: (_, i) {
              final jour = jours[i];
              final couleur = couleurs[i % couleurs.length];
              final couleurLt = couleursLt[i % couleursLt.length];
              final du = creneaux.where((c) => c.jourSemaine == jour).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Container(width: 3, height: 14,
                          decoration: BoxDecoration(color: couleur, borderRadius: BorderRadius.circular(2))),
                        const SizedBox(width: 8),
                        Text(jour, style: _h(size: 13, w: FontWeight.w800, c: _D.textPri)),
                      ],
                    ),
                  ),
                  if (du.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: 11, bottom: 8),
                      child: Text('Aucun cours ce jour', style: _t(size: 12, c: _D.textMut)),
                    )
                  else
                    ...du.map((c) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: _D.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _D.border),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0,2))],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            decoration: BoxDecoration(color: couleurLt, borderRadius: BorderRadius.circular(8)),
                            child: Column(
                              children: [
                                FaIcon(FontAwesomeIcons.clock, size: 11, color: couleur),
                                const SizedBox(height: 3),
                                Text(c.heureDebut, style: _t(size: 10, w: FontWeight.w700, c: couleur)),
                                Text(c.heureFin, style: _t(size: 10, c: couleur.withOpacity(0.7))),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Cours ${c.coursId}', style: _h(size: 13, w: FontWeight.w700, c: _D.textPri)),
                                const SizedBox(height: 2),
                                Text('Salle ${c.salleId}', style: _t(size: 11, c: _D.textMut)),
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
  static const _semestres = ['S1', 'S2', 'S3', 'S4'];

  @override
  Widget build(BuildContext context) {
    final etudiant = context.read<AuthService>().utilisateur as Etudiant;
    final service  = context.read<AcademiqueService>();

    return Scaffold(
      backgroundColor: _D.bg,
      appBar: _SoftAppBar(title: 'Résultats académiques'),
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
              final ok = res.estAdmis;
              final couleur = ok ? _D.green : _D.red;
              final couleurLt = ok ? _D.greenLt : _D.redLt;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: _D.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _D.border),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0,2))],
                ),
                child: Column(
                  children: [
                    // Bandeau top coloré
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: couleurLt,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Semestre $sem', style: _h(size: 14, w: FontWeight.w800, c: couleur)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              ok ? '✓ Admis' : '✗ Ajourné',
                              style: _t(size: 12, w: FontWeight.w700, c: couleur),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Corps
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Moyenne générale', style: _t(size: 11, c: _D.textMut, w: FontWeight.w600)),
                              Text(
                                '${res.moyenneGenerale.toStringAsFixed(2)} / 20',
                                style: _h(size: 22, w: FontWeight.w800, c: _D.textPri),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: _D.indigoLt,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(res.mention, style: _t(size: 12, w: FontWeight.w700, c: _D.indigo)),
                          ),
                        ],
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

// ── HELPERS ───────────────────────────────────────────────────
Color getMentionColor(String mention) {
  switch (mention.toLowerCase()) {
    case 'excellent':
    case 'très bien': return _D.green;
    case 'bien':
    case 'assez bien': return _D.indigo;
    case 'passable': return _D.amber;
    default: return _D.red;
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