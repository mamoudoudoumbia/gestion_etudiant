// ============================================================
// lib/screens/auth/login_screen.dart
// EduGest CI — Design Premium Split-Screen + Logique complète
//
// FLUX (conforme au diagramme d'activité) :
//
//  ┌─ Déjà enregistré ? ─ Oui ─► S'identifier (matricule+pwd)
//  │                               └─ Profil trouvé ?
//  │                                   Non ─► Retour accueil
//  │                                   Oui ─► Rediriger espace inscription
//  │                                          ─► Remplir formulaire
//  │                                          ─► Soumettre formulaire ──┐
//  │                                                                     ▼
//  └─ Non (Nouveau) ──────────────► Créer compte                 [Jonction]
//                                   ─► S'authentifier                   │
//                                   ─► Profil créé                      ▼
//                                   ─► Remplir formulaire       Système affiche frais
//                                   ─► Soumettre dossier ──────► Étudiant paie
//                                       └─ Complet & conforme ?  ─► Saisir référence
//                                           Non ─► Notifier          └─ Valide ?
//                                               ─► Compléter & resoumettre  Non ─► Erreur
//                                           Oui ─► Enregistrer étudiant     Oui ─► Enregistrer inscription
//                                                                                   ─► Générer fiche officielle
//                                                                                   ─► Imprimer fiche ─► FIN
//
// Étapes Nouveau Étudiant : 1=Créer compte, 2=Choisir classe,
//   3=Soumettre dossier, 3b=Validation dossier (erreur),
//   4=Afficher frais + Paiement, 5=Fiche officielle
//
// Dépendances : google_fonts, font_awesome_flutter, provider
// ============================================================
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';

// ── PALETTE ──────────────────────────────────────────────────
abstract class _C {
  static const bg       = Color(0xFFF4F6FB);
  static const surface  = Color(0xFFFFFFFF);
  static const border   = Color(0xFFE2E6F3);
  static const border2  = Color(0xFFCDD2E8);

  static const ink      = Color(0xFF12172E);
  static const inkSoft  = Color(0xFF5A6180);
  static const muted    = Color(0xFFAAB0CC);

  static const violet   = Color(0xFF5B4FE8);
  static const violetLt = Color(0xFFEEECFF);
  static const violetDk = Color(0xFF3D32C4);

  static const green    = Color(0xFF10B981);
  static const greenLt  = Color(0xFFD1FAF0);

  static const amber    = Color(0xFFF59E0B);
  static const amberLt  = Color(0xFFFEF3C7);

  static const red      = Color(0xFFEF4444);
  static const redLt    = Color(0xFFFEE2E2);

  static const teal     = Color(0xFF0D9488);
  static const tealLt   = Color(0xFFCCFBF1);
}

TextStyle _h({
  double size = 20,
  FontWeight w = FontWeight.w700,
  Color c = _C.ink,
}) =>
    GoogleFonts.nunito(
        fontSize: size, fontWeight: w, color: c, letterSpacing: -0.3);

TextStyle _t({
  double size = 13,
  FontWeight w = FontWeight.w400,
  Color c = _C.inkSoft,
  double ls = 0,
}) =>
    GoogleFonts.nunito(
        fontSize: size, fontWeight: w, color: c, letterSpacing: ls);

// ── MODÈLE CLASSES ───────────────────────────────────────────
class ClasseDisponible {
  final String id, intitule, filiere, niveau, anneeAcademique;
  final int fraisScolarite, placesDisponibles, placesMax;

  const ClasseDisponible({
    required this.id,
    required this.intitule,
    required this.filiere,
    required this.niveau,
    required this.fraisScolarite,
    required this.placesDisponibles,
    required this.placesMax,
    required this.anneeAcademique,
  });
}

const _classesDisponibles = [
  ClasseDisponible(
      id: 'L1-INFO',
      intitule: 'Licence 1 – Informatique',
      filiere: 'Informatique',
      niveau: 'Licence 1',
      fraisScolarite: 450000,
      placesDisponibles: 12,
      placesMax: 40,
      anneeAcademique: '2025–2026'),
  ClasseDisponible(
      id: 'L2-INFO',
      intitule: 'Licence 2 – Informatique',
      filiere: 'Informatique',
      niveau: 'Licence 2',
      fraisScolarite: 450000,
      placesDisponibles: 5,
      placesMax: 35,
      anneeAcademique: '2025–2026'),
  ClasseDisponible(
      id: 'L3-INFO',
      intitule: 'Licence 3 – Informatique',
      filiere: 'Informatique',
      niveau: 'Licence 3',
      fraisScolarite: 500000,
      placesDisponibles: 8,
      placesMax: 30,
      anneeAcademique: '2025–2026'),
  ClasseDisponible(
      id: 'M1-INFO',
      intitule: 'Master 1 – Génie Logiciel',
      filiere: 'Informatique',
      niveau: 'Master 1',
      fraisScolarite: 650000,
      placesDisponibles: 3,
      placesMax: 20,
      anneeAcademique: '2025–2026'),
  ClasseDisponible(
      id: 'L1-GC',
      intitule: 'Licence 1 – Génie Civil',
      filiere: 'Génie Civil',
      niveau: 'Licence 1',
      fraisScolarite: 480000,
      placesDisponibles: 15,
      placesMax: 40,
      anneeAcademique: '2025–2026'),
  ClasseDisponible(
      id: 'L1-GESTION',
      intitule: 'Licence 1 – Gestion',
      filiere: 'Gestion',
      niveau: 'Licence 1',
      fraisScolarite: 400000,
      placesDisponibles: 20,
      placesMax: 50,
      anneeAcademique: '2025–2026'),
];

// ── ÉCRAN RACINE ─────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  bool _inscription = false;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 550));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  void _goInscription() {
    _anim.reset();
    setState(() => _inscription = true);
    _anim.forward();
  }

  void _retour() {
    _anim.reset();
    setState(() => _inscription = false);
    _anim.forward();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isDesktop = w >= 860;

    if (isDesktop) {
      return Scaffold(
        backgroundColor: _C.bg,
        body: Row(
          children: [
            const Expanded(child: _VisualPanel()),
            Expanded(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: _buildForm(),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: _C.bg,
      body: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: SafeArea(child: _buildForm()),
        ),
      ),
    );
  }

  Widget _buildForm() {
    if (_inscription) return _FluxNouvelEtudiant(onRetour: _retour);
    return _FluxConnexion(onGoInscription: _goInscription);
  }
}

// ══════════════════════════════════════════════════════════════
// PANNEAU GAUCHE — IMAGE IMMERSIVE + STATS FLOTTANTES
// ══════════════════════════════════════════════════════════════
class _VisualPanel extends StatelessWidget {
  const _VisualPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: NetworkImage(
            'https://images.unsplash.com/photo-1523240795612-9a054b0db644?q=80&w=1200',
          ),
          fit: BoxFit.cover,
          colorFilter:
              ColorFilter.mode(Color(0x88000000), BlendMode.darken),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.45, 1.0],
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.25),
                    Colors.black.withOpacity(0.75),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.25)),
                          ),
                          child: const Center(
                            child: FaIcon(FontAwesomeIcons.graduationCap,
                                size: 19, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('EduGest CI',
                            style: GoogleFonts.nunito(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Colors.white)),
                        Text('Gestion Académique',
                            style: GoogleFonts.nunito(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withOpacity(0.65))),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    _GlassStat(
                        value: '3',
                        label: 'PROFILS',
                        icon: FontAwesomeIcons.users),
                    const SizedBox(width: 10),
                    _GlassStat(
                        value: '420+',
                        label: 'COURS & RESSOURCES',
                        icon: FontAwesomeIcons.bookOpen),
                  ],
                ),
                const SizedBox(height: 10),
                _GlassStat(
                    value: '98%',
                    label: 'TAUX DE RÉUSSITE ANNUEL',
                    icon: FontAwesomeIcons.chartLine,
                    wide: true),
                const Spacer(),
                Text(
                  'VOTRE EXCELLENCE,\nNOTRE MISSION.',
                  style: GoogleFonts.nunito(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.15,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Accédez à une plateforme d\'apprentissage de pointe\n'
                  'pour exceller dans votre parcours académique.\n'
                  'Cours, examens et suivi personnalisé.',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.65),
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 20),
                Text('© 2025 EduGest CI',
                    style: GoogleFonts.nunito(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.35))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassStat extends StatelessWidget {
  final String value, label;
  final IconData icon;
  final bool wide;

  const _GlassStat({
    required this.value,
    required this.label,
    required this.icon,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: wide ? double.infinity : null,
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
            border:
                Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Row(
            mainAxisSize:
                wide ? MainAxisSize.max : MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                    child:
                        FaIcon(icon, size: 13, color: Colors.white)),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: GoogleFonts.nunito(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.white)),
                  Text(label,
                      style: GoogleFonts.nunito(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withOpacity(0.55),
                          letterSpacing: 0.5)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Trust extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _Trust(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FaIcon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(label,
              style:
                  _t(size: 11, w: FontWeight.w600, c: _C.inkSoft)),
        ],
      );
}

// ══════════════════════════════════════════════════════════════
// FLUX A — CONNEXION
// Diagramme : S'identifier → Système recherche profil
//             → Existe ? Non → Retour accueil
//                         Oui → Rediriger espace inscription OU dashboard
// ══════════════════════════════════════════════════════════════
class _FluxConnexion extends StatefulWidget {
  final VoidCallback onGoInscription;

  const _FluxConnexion({required this.onGoInscription});

  @override
  State<_FluxConnexion> createState() => _FluxConnexionState();
}

class _FluxConnexionState extends State<_FluxConnexion> {
  final _formKey  = GlobalKey<FormState>();
  final _matCtrl  = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure   = true;
  bool _hasError  = false;
  String _errMsg  = '';

  @override
  void dispose() {
    _matCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _connecter() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _hasError = false);

    final ok = await context
        .read<AuthService>()
        .seConnecter(_matCtrl.text.trim(), _passCtrl.text);

    if (!mounted) return;

    if (ok) {
      final auth = context.read<AuthService>();
      // Diagramme : "Existe ? Oui" → dashboard selon le rôle
      if (auth.estEtudiant) {
        Navigator.pushReplacementNamed(context, '/etudiant');
      } else if (auth.estEnseignant) {
        Navigator.pushReplacementNamed(context, '/enseignant');
      } else {
        Navigator.pushReplacementNamed(context, '/admin');
      }
    } else {
      // Diagramme : "Existe ? Non" → afficher erreur, rester sur l'accueil
      setState(() {
        _hasError = true;
        _errMsg   = 'Matricule introuvable ou mot de passe incorrect.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthService>().isLoading;

    return SingleChildScrollView(
      padding:
          const EdgeInsets.symmetric(horizontal: 40, vertical: 36),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    color: _C.violetLt,
                    borderRadius: BorderRadius.circular(14)),
                child: const Center(
                    child: FaIcon(FontAwesomeIcons.graduationCap,
                        size: 20, color: _C.violet)),
              ),
              const SizedBox(width: 12),
              Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('EduGest CI',
                        style: _h(
                            size: 16,
                            w: FontWeight.w900,
                            c: _C.ink)),
                    Text('Portail académique',
                        style: _t(size: 11, c: _C.muted)),
                  ]),
            ]),

            const SizedBox(height: 32),
            Text('Connexion',
                style: _h(size: 28, w: FontWeight.w900)),
            const SizedBox(height: 6),
            Text(
                'Entrez vos identifiants pour accéder à votre espace.',
                style: _t(size: 13, c: _C.muted)),
            const SizedBox(height: 28),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  if (_hasError) ...[
                    _ErrorBanner(message: _errMsg),
                    const SizedBox(height: 16),
                  ],
                  _Input(
                    ctrl: _matCtrl,
                    label: 'Matricule',
                    hint: 'Votre identifiant',
                    icon: FontAwesomeIcons.idBadge,
                    color: _C.violet,
                    formatters: [UpperCaseFormatter()],
                    validator: (v) =>
                        (v == null || v.trim().isEmpty)
                            ? 'Champ requis'
                            : null,
                  ),
                  const SizedBox(height: 14),
                  _Input(
                    ctrl: _passCtrl,
                    label: 'Mot de passe',
                    hint: '••••••••',
                    icon: FontAwesomeIcons.lock,
                    color: _C.violet,
                    obscure: _obscure,
                    validator: (v) =>
                        (v == null || v.isEmpty)
                            ? 'Champ requis'
                            : null,
                    suffix: GestureDetector(
                      onTap: () =>
                          setState(() => _obscure = !_obscure),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: FaIcon(
                            _obscure
                                ? FontAwesomeIcons.eye
                                : FontAwesomeIcons.eyeSlash,
                            size: 14,
                            color: _C.muted),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize:
                              MaterialTapTargetSize.shrinkWrap),
                      child: Text('Mot de passe oublié ?',
                          style: _t(
                              size: 12,
                              w: FontWeight.w600,
                              c: _C.violet)),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _Btn(
                    label: 'Se connecter',
                    icon: FontAwesomeIcons.arrowRight,
                    color: _C.violet,
                    loading: isLoading,
                    onTap: _connecter,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _C.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _C.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: const [
                  _Trust(
                      icon: FontAwesomeIcons.shieldHalved,
                      label: 'SSL sécurisé',
                      color: _C.green),
                  _Trust(
                      icon: FontAwesomeIcons.lock,
                      label: 'Chiffré',
                      color: _C.violet),
                  _Trust(
                      icon: FontAwesomeIcons.userShield,
                      label: 'Privé',
                      color: _C.teal),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Row(children: [
              const Expanded(child: Divider()),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12),
                child: Text('Pas encore de compte ?',
                    style: _t(size: 12, c: _C.muted)),
              ),
              const Expanded(child: Divider()),
            ]),

            const SizedBox(height: 16),

            GestureDetector(
              onTap: widget.onGoInscription,
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: _C.tealLt,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: _C.teal.withOpacity(0.35)),
                ),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const FaIcon(FontAwesomeIcons.userPlus,
                          size: 14, color: _C.teal),
                      const SizedBox(width: 10),
                      Text("S'inscrire",
                          style: _t(
                              size: 14,
                              w: FontWeight.w800,
                              c: _C.teal)),
                    ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// FLUX B — NOUVEL ÉTUDIANT
//
// Étapes conformes au diagramme :
//   1 = Créer compte (saisie infos + S'authentifier implicite)
//   2 = Choisir classe (Système crée profil étudiant → formulaire)
//   3 = Soumettre dossier (vérification récapitulatif)
//   3b= Validation dossier : si erreur simulée → notifier + resoumettre
//   4 = Afficher frais + Paiement (saisir référence + valider)
//   5 = Fiche officielle (inscription enregistrée + imprimer)
// ══════════════════════════════════════════════════════════════
class _FluxNouvelEtudiant extends StatefulWidget {
  final VoidCallback onRetour;

  const _FluxNouvelEtudiant({required this.onRetour});

  @override
  State<_FluxNouvelEtudiant> createState() =>
      _FluxNouvelEtudiantState();
}

class _FluxNouvelEtudiantState extends State<_FluxNouvelEtudiant> {
  int    _etape    = 1;
  bool   _loading  = false;

  // Données collectées étape par étape
  String _nom           = '';
  String _prenom        = '';
  String _email         = '';
  String _telephone     = '';
  String _dateNaissance = '';
  String _lieuNaissance = '';
  String _password      = '';

  ClasseDisponible? _classe;
  String _reference  = '';
  String _matricule  = '';

  // État de la validation du dossier (étape 3b)
  // null = pas encore validé, false = erreur, true = conforme
  bool? _dossierConforme;
  // Nombre de tentatives de soumission dossier
  int _tentativesDossier = 0;

  void _go(int e) => setState(() => _etape = e);

  // ── ÉTAPE 1 → 2 : Créer compte + S'authentifier ──────────
  // Diagramme : Créer un compte → S'authentifier →
  //             Le système crée le profil étudiant → Étape 2
  Future<void> _creerCompte() async {
    setState(() => _loading = true);

    final auth = context.read<AuthService>();
    final matricule = await auth.creerCompteEtudiant(
      nom:                _nom,
      prenom:             _prenom,
      email:              _email,
      telephone:          _telephone,
      dateNaissance:      _dateNaissance,
      lieuNaissance:      _lieuNaissance,
      password:           _password,
      classeId:           '',
      classeIntitule:     '',
      classeFiliere:      '',
      referencesPaiement: '',
    );

    if (!mounted) return;

    if (matricule != null) {
      _matricule = matricule;
      setState(() {
        _loading = false;
        _etape   = 2; // → l'étudiant remplit le formulaire d'inscription (choix classe)
      });
    } else {
      setState(() => _loading = false);
      _showSnack('Erreur lors de la création du compte. Réessayez.',
          _C.red);
    }
  }

  // ── ÉTAPE 3 → 3b ou 4 : Soumettre dossier ────────────────
  // Diagramme : L'étudiant soumet son dossier →
  //             Dossier complet et conforme ?
  //               Non → Notifier erreurs → Compléter et resoumettre
  //               Oui → Le système enregistre l'étudiant → [Jonction]
  Future<void> _soumettreDossier() async {
    if (_classe == null) return;
    setState(() {
      _loading = true;
      _tentativesDossier++;
    });

    await Future.delayed(const Duration(seconds: 1)); // simulation appel API

    if (!mounted) return;

    // Simulation de la validation "Dossier complet et conforme ?"
    // En prod : remplacer par la réponse réelle du serveur.
    // Ici on simule une erreur à la 1ère tentative pour montrer le flux,
    // puis succès à partir de la 2ème (comme dans le diagramme : boucle possible).
    final conforme = _tentativesDossier >= 2;

    if (!conforme) {
      // Diagramme : Non → Notifier les erreurs → Compléter et resoumettre
      setState(() {
        _loading         = false;
        _dossierConforme = false;
        _etape           = 3; // reste à l'étape 3 mais avec bannière d'erreur
      });
      _showSnack(
          'Dossier incomplet. Vérifiez les pièces manquantes.', _C.amber);
    } else {
      // Diagramme : Oui → Le système enregistre l'étudiant → Jonction → Afficher frais
      await context.read<AuthService>().mettreAJourClasse(
            matricule:      _matricule,
            classeId:       _classe!.id,
            classeIntitule: _classe!.intitule,
            classeFiliere:  _classe!.filiere,
          );
      if (!mounted) return;
      setState(() {
        _loading         = false;
        _dossierConforme = true;
        _etape           = 4; // → Afficher frais de scolarité + Paiement
      });
    }
  }

  // ── ÉTAPE 4 → 5 : Valider paiement ───────────────────────
  // Diagramme : L'étudiant effectue le paiement →
  //             Saisir la référence →
  //             Référence valide ?
  //               Non → Afficher erreur de référence (boucle)
  //               Oui → Le système enregistre l'inscription →
  //                     Le système génère la fiche officielle →
  //                     L'étudiant imprime la fiche → FIN
  Future<void> _validerPaiement() async {
    if (_reference.length < 8) {
      // Diagramme : "Référence valide ? Non" → Afficher erreur de référence
      _showSnack('Référence invalide (min. 8 caractères). Réessayez.',
          _C.red);
      return;
    }
    setState(() => _loading = true);

    // Diagramme : "Référence valide ? Oui" → enregistrer inscription
    await context.read<AuthService>().validerPaiement(
      matricule:         _matricule,
      referencePaiement: _reference,
    );

    if (!mounted) return;
    setState(() {
      _loading = false;
      _etape   = 5; // → Le système génère la fiche d'inscription officielle
    });
  }

  void _showSnack(String msg, Color bg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            style: _t(
                size: 13,
                w: FontWeight.w600,
                c: Colors.white)),
        backgroundColor: bg,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 320),
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween<Offset>(
                  begin: const Offset(0.04, 0), end: Offset.zero)
              .animate(anim),
          child: child,
        ),
      ),
      child:
          KeyedSubtree(key: ValueKey(_etape), child: _buildEtape()),
    );
  }

  Widget _buildEtape() {
    switch (_etape) {
      // ─ Étape 1 : Créer compte + S'authentifier ─────────────
      case 1:
        return _E1CreerCompte(
          onRetour:    widget.onRetour,
          onNom:       (v) => _nom = v,
          onPrenom:    (v) => _prenom = v,
          onEmail:     (v) => _email = v,
          onTelephone: (v) => _telephone = v,
          onDate:      (v) => _dateNaissance = v,
          onLieu:      (v) => _lieuNaissance = v,
          onPass:      (v) => _password = v,
          loading:     _loading,
          onSuivant:   _creerCompte,
        );

      // ─ Étape 2 : Remplir formulaire → Choisir classe ───────
      case 2:
        return _E2ChoisirClasse(
          matricule: _matricule,
          nom:       '$_prenom $_nom',
          classes:   _classesDisponibles,
          choix:     _classe,
          onChoix:   (c) => setState(() => _classe = c),
          onSuivant: () => _go(3),
        );

      // ─ Étape 3 : Soumettre dossier (+ boucle si non conforme) ─
      case 3:
        return _E3Dossier(
          nom:              '$_prenom $_nom',
          email:            _email,
          telephone:        _telephone,
          dateNaissance:    _dateNaissance,
          lieuNaissance:    _lieuNaissance,
          classe:           _classe!,
          loading:          _loading,
          // Afficher bannière d'erreur si dossier non conforme
          dossierErreur:    _dossierConforme == false,
          tentatives:       _tentativesDossier,
          onSoumettre:      _soumettreDossier,
          onRetour:         () => _go(2),
        );

      // ─ Étape 4 : Afficher frais + Paiement + Saisir référence ─
      // Diagramme (jonction) : Le système affiche le montant des frais de scolarité
      //                        → L'étudiant effectue le paiement
      //                        → Saisir la référence de paiement
      //                        → Référence valide ? (géré dans _validerPaiement)
      case 4:
        return _E4Paiement(
          classe:      _classe!,
          onReference: (v) => _reference = v,
          loading:     _loading,
          onValider:   _validerPaiement,
          onRetour:    () => _go(3),
        );

      // ─ Étape 5 : Fiche officielle + Imprimer ───────────────
      // Diagramme : Le système enregistre l'inscription
      //             → Le système génère la fiche d'inscription officielle
      //             → L'étudiant imprime la fiche → FIN
      case 5:
        return _E5Fiche(
          nom:       '$_prenom $_nom',
          matricule: _matricule,
          email:     _email,
          classe:    _classe!,
        );

      default:
        return const SizedBox.shrink();
    }
  }
}

// ── ÉTAPE 1 — CRÉER COMPTE ───────────────────────────────────
// Diagramme : Créer un compte → S'authentifier
class _E1CreerCompte extends StatefulWidget {
  final VoidCallback onRetour, onSuivant;
  final bool loading;
  final ValueChanged<String> onNom, onPrenom, onEmail,
      onTelephone, onDate, onLieu, onPass;

  const _E1CreerCompte({
    required this.onRetour,
    required this.onSuivant,
    required this.loading,
    required this.onNom,
    required this.onPrenom,
    required this.onEmail,
    required this.onTelephone,
    required this.onDate,
    required this.onLieu,
    required this.onPass,
  });

  @override
  State<_E1CreerCompte> createState() => _E1State();
}

class _E1State extends State<_E1CreerCompte> {
  final _fk = GlobalKey<FormState>();
  final _pc = TextEditingController(); // prénom
  final _nc = TextEditingController(); // nom
  final _ec = TextEditingController(); // email
  final _tc = TextEditingController(); // téléphone
  final _dc = TextEditingController(); // date naissance
  final _lc = TextEditingController(); // lieu naissance
  final _pw = TextEditingController(); // password
  final _cf = TextEditingController(); // confirm
  bool _o1 = true, _o2 = true;

  @override
  void dispose() {
    for (final c in [_pc, _nc, _ec, _tc, _dc, _lc, _pw, _cf]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Champ requis' : null;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
            horizontal: 40, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BackBtn(onTap: widget.onRetour),
              const SizedBox(height: 24),
              _StepBar(actuel: 1, total: 4),
              const SizedBox(height: 20),
              _EtapeHeader(
                icon:  FontAwesomeIcons.userPlus,
                color: _C.teal,
                light: _C.tealLt,
                titre: 'Créer mon compte',
                sous:  'Renseignez vos informations personnelles.',
              ),
              const SizedBox(height: 22),
              Form(
                key: _fk,
                child: Column(
                  children: [
                    Row(children: [
                      Expanded(
                        child: _Input(
                          ctrl:      _pc,
                          label:     'Prénom',
                          hint:      'Jean',
                          icon:      FontAwesomeIcons.user,
                          color:     _C.teal,
                          onChanged: widget.onPrenom,
                          validator: _req,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Input(
                          ctrl:       _nc,
                          label:      'Nom',
                          hint:       'KOUASSI',
                          icon:       FontAwesomeIcons.user,
                          color:      _C.teal,
                          onChanged:  widget.onNom,
                          validator:  _req,
                          formatters: [UpperCaseFormatter()],
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    _Input(
                      ctrl:         _ec,
                      label:        'Email',
                      hint:         'jean@email.com',
                      icon:         FontAwesomeIcons.envelope,
                      color:        _C.teal,
                      keyboardType: TextInputType.emailAddress,
                      onChanged:    widget.onEmail,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Requis';
                        if (!v.contains('@')) return 'Email invalide';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    _Input(
                      ctrl:         _tc,
                      label:        'Téléphone',
                      hint:         '+225 07 00 00 00 00',
                      icon:         FontAwesomeIcons.phone,
                      color:        _C.teal,
                      keyboardType: TextInputType.phone,
                      onChanged:    widget.onTelephone,
                      validator:    _req,
                    ),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: _Input(
                          ctrl:      _dc,
                          label:     'Date de naissance',
                          hint:      'JJ/MM/AAAA',
                          icon:      FontAwesomeIcons.calendarDays,
                          color:     _C.teal,
                          onChanged: widget.onDate,
                          validator: _req,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Input(
                          ctrl:      _lc,
                          label:     'Lieu de naissance',
                          hint:      'Abidjan',
                          icon:      FontAwesomeIcons.locationDot,
                          color:     _C.teal,
                          onChanged: widget.onLieu,
                          validator: _req,
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    _Input(
                      ctrl:      _pw,
                      label:     'Mot de passe',
                      hint:      '••••••••',
                      icon:      FontAwesomeIcons.lock,
                      color:     _C.teal,
                      obscure:   _o1,
                      onChanged: widget.onPass,
                      validator: (v) {
                        if (v == null || v.length < 6) {
                          return 'Min. 6 caractères';
                        }
                        return null;
                      },
                      suffix: GestureDetector(
                        onTap: () =>
                            setState(() => _o1 = !_o1),
                        child: Padding(
                          padding:
                              const EdgeInsets.only(right: 14),
                          child: FaIcon(
                              _o1
                                  ? FontAwesomeIcons.eye
                                  : FontAwesomeIcons.eyeSlash,
                              size: 14,
                              color: _C.muted),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Input(
                      ctrl:    _cf,
                      label:   'Confirmer mot de passe',
                      hint:    '••••••••',
                      icon:    FontAwesomeIcons.lockOpen,
                      color:   _C.teal,
                      obscure: _o2,
                      validator: (v) {
                        if (v != _pw.text) {
                          return 'Ne correspond pas';
                        }
                        return null;
                      },
                      suffix: GestureDetector(
                        onTap: () =>
                            setState(() => _o2 = !_o2),
                        child: Padding(
                          padding:
                              const EdgeInsets.only(right: 14),
                          child: FaIcon(
                              _o2
                                  ? FontAwesomeIcons.eye
                                  : FontAwesomeIcons.eyeSlash,
                              size: 14,
                              color: _C.muted),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    _Btn(
                      label:   'Créer mon compte',
                      icon:    FontAwesomeIcons.arrowRight,
                      color:   _C.teal,
                      loading: widget.loading,
                      onTap: () {
                        if (_fk.currentState?.validate() ?? false) {
                          widget.onSuivant();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

// ── ÉTAPE 2 — CHOISIR CLASSE ─────────────────────────────────
// Diagramme : Le système crée le profil étudiant →
//             L'étudiant remplit le formulaire d'inscription (choix classe)
class _E2ChoisirClasse extends StatelessWidget {
  final String matricule, nom;
  final List<ClasseDisponible> classes;
  final ClasseDisponible? choix;
  final ValueChanged<ClasseDisponible> onChoix;
  final VoidCallback onSuivant;

  const _E2ChoisirClasse({
    required this.matricule,
    required this.nom,
    required this.classes,
    required this.choix,
    required this.onChoix,
    required this.onSuivant,
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
            horizontal: 40, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _StepBar(actuel: 2, total: 4),
              const SizedBox(height: 16),

              // Confirmation compte créé (Diagramme : Système crée profil étudiant)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _C.greenLt,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: _C.green.withOpacity(0.2)),
                ),
                child: Row(children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(10)),
                    child: const Center(
                        child: FaIcon(
                            FontAwesomeIcons.circleCheck,
                            size: 16,
                            color: _C.green)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text('Profil étudiant créé !',
                            style: _h(
                                size: 13,
                                w: FontWeight.w800,
                                c: _C.green)),
                        Text('Matricule : $matricule — Bienvenue $nom',
                            style: _t(
                                size: 11, c: _C.green)),
                      ],
                    ),
                  ),
                ]),
              ),

              const SizedBox(height: 20),
              Text('Choisir ma classe',
                  style: _h(size: 24, w: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(
                  'Sélectionnez la classe pour l\'année 2025–2026.',
                  style: _t(size: 13, c: _C.muted)),
              const SizedBox(height: 18),

              ...classes.map((c) => _ClasseTile(
                    classe:   c,
                    selected: choix?.id == c.id,
                    onTap:    () => onChoix(c),
                  )),

              const SizedBox(height: 20),
              _Btn(
                label:   'Confirmer ma classe',
                icon:    FontAwesomeIcons.arrowRight,
                color:   _C.violet,
                loading: false,
                enabled: choix != null,
                onTap:   onSuivant,
              ),
            ],
          ),
        ),
      );
}

class _ClasseTile extends StatelessWidget {
  final ClasseDisponible classe;
  final bool selected;
  final VoidCallback onTap;

  const _ClasseTile({
    required this.classe,
    required this.selected,
    required this.onTap,
  });

  String _fmt(int f) {
    final s = f.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
      b.write(s[i]);
    }
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final dispo = classe.placesDisponibles > 0;
    final ratio = 1 - (classe.placesDisponibles / classe.placesMax);
    final bar   = ratio >= .9
        ? _C.red
        : ratio >= .7
            ? _C.amber
            : _C.green;

    return GestureDetector(
      onTap: dispo ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? _C.violetLt : _C.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: selected ? _C.violet : _C.border,
              width: selected ? 2 : 1),
          boxShadow: [
            BoxShadow(
                color:
                    Colors.black.withOpacity(selected ? 0.05 : 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(
                child: Text(
                  classe.intitule,
                  style: _h(
                      size: 13,
                      w: FontWeight.w800,
                      c: selected ? _C.violet : _C.ink),
                ),
              ),
              if (!dispo)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                      color: _C.redLt,
                      borderRadius: BorderRadius.circular(20)),
                  child: Text('Complet',
                      style: _t(
                          size: 10,
                          w: FontWeight.w700,
                          c: _C.red)),
                )
              else if (selected)
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: _C.violet),
                  child: const Center(
                      child: FaIcon(FontAwesomeIcons.check,
                          size: 10, color: Colors.white)),
                ),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              _MChip(classe.filiere, _C.violet, _C.violetLt),
              const SizedBox(width: 6),
              _MChip(classe.anneeAcademique, _C.amber, _C.amberLt),
              const Spacer(),
              Text('${_fmt(classe.fraisScolarite)} FCFA',
                  style: _h(size: 12, w: FontWeight.w800)),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              FaIcon(FontAwesomeIcons.userGroup,
                  size: 10, color: _C.muted),
              const SizedBox(width: 5),
              Text(
                  '${classe.placesDisponibles}/${classe.placesMax} places',
                  style: _t(size: 10, c: _C.muted)),
            ]),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ratio.clamp(0.0, 1.0),
                backgroundColor: _C.bg,
                color: bar,
                minHeight: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MChip extends StatelessWidget {
  final String label;
  final Color color, light;

  const _MChip(this.label, this.color, this.light);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: light,
            borderRadius: BorderRadius.circular(20)),
        child: Text(label,
            style: _t(
                size: 9,
                w: FontWeight.w700,
                c: color)),
      );
}

// ── ÉTAPE 3 — SOUMETTRE DOSSIER ──────────────────────────────
// Diagramme : L'étudiant soumet ses dossiers →
//             Dossier complet et conforme ?
//               Non → Notifier les erreurs → Compléter et resoumettre (boucle)
//               Oui → Le système enregistre l'étudiant → [Jonction]
class _E3Dossier extends StatelessWidget {
  final String nom, email, telephone, dateNaissance, lieuNaissance;
  final ClasseDisponible classe;
  final bool loading;
  final bool dossierErreur;    // true si dossier non conforme (1ère tentative)
  final int tentatives;        // nb tentatives de soumission
  final VoidCallback onSoumettre, onRetour;

  const _E3Dossier({
    required this.nom,
    required this.email,
    required this.telephone,
    required this.dateNaissance,
    required this.lieuNaissance,
    required this.classe,
    required this.loading,
    required this.dossierErreur,
    required this.tentatives,
    required this.onSoumettre,
    required this.onRetour,
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
            horizontal: 40, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BackBtn(onTap: onRetour),
              const SizedBox(height: 24),
              _StepBar(actuel: 3, total: 4),
              const SizedBox(height: 20),
              _EtapeHeader(
                icon:  FontAwesomeIcons.fileLines,
                color: _C.amber,
                light: _C.amberLt,
                titre: dossierErreur
                    ? 'Compléter mon dossier'
                    : 'Soumettre mon dossier',
                sous:  dossierErreur
                    ? 'Des erreurs ont été détectées. Vérifiez et ressoumettez.'
                    : 'Vérifiez vos informations avant soumission.',
              ),
              const SizedBox(height: 20),

              // Diagramme : "Non → Notifier les erreurs"
              if (dossierErreur) ...[
                _ErrorBanner(
                  message:
                      'Dossier incomplet ou non conforme. Pièces manquantes détectées. '
                      'Veuillez compléter et resoumettre votre dossier.',
                ),
                const SizedBox(height: 14),
                _InfoBox(
                  icon:    FontAwesomeIcons.triangleExclamation,
                  color:   _C.amber,
                  message: 'Vérifiez que toutes vos pièces justificatives '
                      'sont jointes (relevés de notes, CNI, photo d\'identité).',
                ),
                const SizedBox(height: 14),
              ],

              // Récapitulatif dossier
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: _C.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _C.border),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text('Informations personnelles',
                          style: _h(
                              size: 14,
                              w: FontWeight.w800)),
                      const SizedBox(height: 14),
                      _RL(FontAwesomeIcons.user,        'Nom',       nom),
                      _RL(FontAwesomeIcons.envelope,    'Email',     email),
                      _RL(FontAwesomeIcons.phone,       'Téléphone', telephone),
                      _RL(FontAwesomeIcons.calendarDays,'Naissance', dateNaissance),
                      _RL(FontAwesomeIcons.locationDot, 'Lieu',      lieuNaissance),
                      const Divider(height: 28),
                      Text('Classe choisie',
                          style: _h(
                              size: 14,
                              w: FontWeight.w800)),
                      const SizedBox(height: 14),
                      _RL(FontAwesomeIcons.bookOpen,     'Classe',  classe.intitule),
                      _RL(FontAwesomeIcons.graduationCap,'Filière', classe.filiere),
                      _RL(FontAwesomeIcons.calendar,     'Année',   classe.anneeAcademique),
                    ]),
              ),

              const SizedBox(height: 16),

              if (!dossierErreur)
                _InfoBox(
                  icon:    FontAwesomeIcons.triangleExclamation,
                  color:   _C.amber,
                  message: 'En cas de pièce manquante, vous en serez notifié '
                      'et devrez compléter et resoumettre votre dossier.',
                ),

              const SizedBox(height: 22),
              _Btn(
                // Diagramme : "Compléter et resoumettre le dossier" si erreur
                label:   dossierErreur
                    ? 'Compléter et resoumettre'
                    : 'Soumettre mon dossier',
                icon:    FontAwesomeIcons.paperPlane,
                color:   dossierErreur ? _C.violet : _C.amber,
                loading: loading,
                onTap:   onSoumettre,
              ),
            ],
          ),
        ),
      );
}

class _RL extends StatelessWidget {
  final IconData icon;
  final String label, value;

  const _RL(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          FaIcon(icon, size: 11, color: _C.muted),
          const SizedBox(width: 8),
          Text('$label : ',
              style: _t(
                  size: 12,
                  w: FontWeight.w600,
                  c: _C.muted)),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style:
                  _t(size: 12, w: FontWeight.w700, c: _C.ink),
            ),
          ),
        ]),
      );
}

// ── ÉTAPE 4 — FRAIS DE SCOLARITÉ + PAIEMENT ──────────────────
// Diagramme (jonction) :
//   Le système affiche le montant des frais de scolarité
//   → L'étudiant effectue le paiement
//   → Saisir la référence de paiement
//   → Référence valide ?
//       Non → Afficher erreur de référence (boucle)
//       Oui → Le système enregistre l'inscription (dans _validerPaiement)
class _E4Paiement extends StatefulWidget {
  final ClasseDisponible classe;
  final ValueChanged<String> onReference;
  final bool loading;
  final VoidCallback onValider, onRetour;

  const _E4Paiement({
    required this.classe,
    required this.onReference,
    required this.loading,
    required this.onValider,
    required this.onRetour,
  });

  @override
  State<_E4Paiement> createState() => _E4State();
}

class _E4State extends State<_E4Paiement> {
  final _fk  = GlobalKey<FormState>();
  final _rc  = TextEditingController();
  bool _showReferenceError = false;

  @override
  void dispose() {
    _rc.dispose();
    super.dispose();
  }

  String _fmt(int f) {
    final s = f.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
      b.write(s[i]);
    }
    return b.toString();
  }

  void _valider() {
    // Diagramme : "Référence valide ? Non → Afficher erreur de référence"
    if (_rc.text.length < 8) {
      setState(() => _showReferenceError = true);
      return;
    }
    setState(() => _showReferenceError = false);
    if (_fk.currentState?.validate() ?? false) {
      widget.onValider();
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
            horizontal: 40, vertical: 32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BackBtn(onTap: widget.onRetour),
              const SizedBox(height: 24),
              _StepBar(actuel: 4, total: 4),
              const SizedBox(height: 20),
              _EtapeHeader(
                icon:  FontAwesomeIcons.moneyBillWave,
                color: _C.green,
                light: _C.greenLt,
                titre: 'Frais de scolarité',
                sous:  'Le système affiche le montant à régler.',
              ),
              const SizedBox(height: 20),

              // Diagramme : "Le système affiche le montant des frais de scolarité"
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _C.greenLt,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: _C.green.withOpacity(0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text('Montant à payer',
                                style: _t(
                                    size: 11,
                                    c: _C.green,
                                    w: FontWeight.w600)),
                            Text(
                              '${_fmt(widget.classe.fraisScolarite)} FCFA',
                              style: _h(
                                  size: 26,
                                  w: FontWeight.w900,
                                  c: _C.green),
                            ),
                            Text(widget.classe.intitule,
                                style:
                                    _t(size: 11, c: _C.green)),
                          ],
                        ),
                        const FaIcon(
                            FontAwesomeIcons.moneyBillWave,
                            size: 32,
                            color: _C.green),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Instruction étape 1 : effectuer le paiement
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: _C.green,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                              child: Text('1',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight:
                                          FontWeight.w800,
                                      fontSize: 12))),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Effectuez le paiement via l\'une des méthodes ci-dessous, '
                            'puis notez votre référence de transaction.',
                            style: _t(
                                size: 11,
                                c: _C.teal,
                                w: FontWeight.w600),
                          ),
                        ),
                      ]),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
              Text('Méthodes acceptées',
                  style: _h(size: 13, w: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: const [
                  _PChip('Orange Money',
                      FontAwesomeIcons.mobileScreenButton,
                      _C.amber),
                  _PChip('Wave',
                      FontAwesomeIcons.waveSquare, _C.teal),
                  _PChip('MTN MoMo',
                      FontAwesomeIcons.mobileScreenButton,
                      _C.amber),
                ],
              ),
              const SizedBox(height: 18),

              // Instruction étape 2 : saisir la référence
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _C.violetLt,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: _C.violet.withOpacity(0.2)),
                ),
                child: Row(children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: _C.violet,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                        child: Text('2',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12))),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Saisissez la référence de paiement reçue par SMS '
                      'ou dans votre application mobile.',
                      style: _t(
                          size: 11,
                          c: _C.violet,
                          w: FontWeight.w600),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 14),

              Form(
                key: _fk,
                child: Column(children: [
                  // Diagramme : "Afficher erreur de référence" si invalide
                  if (_showReferenceError) ...[
                    _ErrorBanner(
                      message:
                          'Référence invalide. Vérifiez la référence reçue '
                          'lors de votre paiement (min. 8 caractères).',
                    ),
                    const SizedBox(height: 12),
                  ],

                  _Input(
                    ctrl:      _rc,
                    label:     'Référence de paiement',
                    hint:      'TRX-20250312-XXXXX',
                    icon:      FontAwesomeIcons.hashtag,
                    color:     _C.green,
                    onChanged: (v) {
                      widget.onReference(v);
                      // Effacer l'erreur dès que l'utilisateur retape
                      if (_showReferenceError && v.length >= 8) {
                        setState(() => _showReferenceError = false);
                      }
                    },
                    validator: (v) {
                      if (v == null || v.length < 8) {
                        return 'Référence invalide (min. 8 caractères)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 22),
                  _Btn(
                    label:   'Valider le paiement',
                    icon:    FontAwesomeIcons.check,
                    color:   _C.green,
                    loading: widget.loading,
                    onTap:   _valider,
                  ),
                ]),
              ),

              const SizedBox(height: 14),
              _InfoBox(
                icon:    FontAwesomeIcons.circleInfo,
                color:   _C.violet,
                message: 'Conservez votre référence de paiement. '
                    'Elle sera vérifiée pour valider votre inscription.',
              ),
            ],
          ),
        ),
      );
}

class _PChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _PChip(this.label, this.icon, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: _C.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _C.border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          FaIcon(icon, size: 11, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: _t(
                  size: 10,
                  w: FontWeight.w700,
                  c: _C.inkSoft)),
        ]),
      );
}

// ── ÉTAPE 5 — FICHE OFFICIELLE ───────────────────────────────
// Diagramme :
//   Le système enregistre l'inscription (fait dans _validerPaiement)
//   → Le système génère la fiche d'inscription officielle
//   → L'étudiant imprime la fiche
//   → FIN
class _E5Fiche extends StatelessWidget {
  final String nom, matricule, email;
  final ClasseDisponible classe;

  const _E5Fiche({
    required this.nom,
    required this.matricule,
    required this.email,
    required this.classe,
  });

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
            horizontal: 40, vertical: 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            children: [
              // Inscription enregistrée
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: _C.greenLt,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: _C.green.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 6))
                  ],
                ),
                child: const Center(
                    child: FaIcon(
                        FontAwesomeIcons.circleCheck,
                        size: 34,
                        color: _C.green)),
              ),
              const SizedBox(height: 16),
              Text('Inscription enregistrée !',
                  style: _h(size: 24, w: FontWeight.w900),
                  textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(
                'Votre dossier est validé et votre paiement confirmé.\n'
                'Le système a généré votre fiche d\'inscription officielle.',
                style: _t(size: 13, c: _C.muted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),

              // Fiche officielle générée par le système
              Container(
                decoration: BoxDecoration(
                  color: _C.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _C.border),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 16,
                        offset: const Offset(0, 6))
                  ],
                ),
                child: Column(children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: _C.violet,
                      borderRadius: BorderRadius.vertical(
                          top: Radius.circular(19)),
                    ),
                    child: Column(children: [
                      const FaIcon(
                          FontAwesomeIcons.graduationCap,
                          size: 26,
                          color: Colors.white),
                      const SizedBox(height: 8),
                      Text('EduGest CI',
                          style: _h(
                              size: 17,
                              w: FontWeight.w900,
                              c: Colors.white)),
                      Text(
                          'FICHE D\'INSCRIPTION OFFICIELLE 2025–2026',
                          style: _t(
                              size: 9,
                              w: FontWeight.w700,
                              c: Colors.white.withOpacity(0.7),
                              ls: 0.8)),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(children: [
                      _FL('Nom complet',      nom),
                      _FL('Matricule',        matricule),
                      _FL('Email',            email),
                      _FL('Classe',           classe.intitule),
                      _FL('Filière',          classe.filiere),
                      _FL('Niveau',           classe.niveau),
                      _FL('Année académique', classe.anneeAcademique),
                      _FL('Statut',           'Inscrit ✓'),
                    ]),
                  ),

                  // Diagramme : "L'étudiant imprime la fiche"
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: _C.bg,
                      borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(19)),
                      border: Border(
                          top: BorderSide(color: _C.border)),
                    ),
                    child: Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        const FaIcon(FontAwesomeIcons.print,
                            size: 12, color: _C.violet),
                        const SizedBox(width: 8),
                        Text(
                            'Imprimez ou sauvegardez cette fiche',
                            style: _t(
                                size: 11,
                                w: FontWeight.w700,
                                c: _C.violet)),
                      ],
                    ),
                  ),
                ]),
              ),

              const SizedBox(height: 24),

              // Bouton imprimer la fiche (action explicite du diagramme)
              _Btn(
                label:   'Imprimer ma fiche d\'inscription',
                icon:    FontAwesomeIcons.print,
                color:   _C.teal,
                loading: false,
                onTap: () {
                  // En prod : déclencher l'impression native ou export PDF
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Impression en cours...',
                          style: _t(
                              size: 13,
                              w: FontWeight.w600,
                              c: Colors.white)),
                      backgroundColor: _C.teal,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.all(16),
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),

              // Accéder à l'espace étudiant (fin du flux)
              // ✅ On ouvre la session ICI — pas avant.
              // finaliserInscription() set _utilisateur + _token + notifyListeners
              // ce qui déclenche la redirection dans le Consumer de main.dart.
              _Btn(
                label:   'Accéder à mon espace étudiant',
                icon:    FontAwesomeIcons.arrowRight,
                color:   _C.violet,
                loading: false,
                onTap: () async {
                  await context
                      .read<AuthService>()
                      .finaliserInscription(matricule);
                  if (!context.mounted) return;
                  Navigator.of(context).pushNamedAndRemoveUntil(
                      '/etudiant', (route) => false);
                },
              ),
            ],
          ),
        ),
      );
}

class _FL extends StatelessWidget {
  final String l, v;

  const _FL(this.l, this.v);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l,
                style: _t(
                    size: 12,
                    c: _C.muted,
                    w: FontWeight.w600)),
            Text(v,
                style: _h(
                    size: 12,
                    w: FontWeight.w800,
                    c: _C.ink)),
          ],
        ),
      );
}

// ══════════════════════════════════════════════════════════════
// WIDGETS UTILITAIRES PARTAGÉS
// ══════════════════════════════════════════════════════════════

class _StepBar extends StatelessWidget {
  final int actuel, total;

  const _StepBar({required this.actuel, required this.total});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          ...List.generate(
            total,
            (i) => Expanded(
              child: Row(children: [
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: 4,
                    decoration: BoxDecoration(
                      color: i + 1 < actuel
                          ? _C.green
                          : i + 1 == actuel
                              ? _C.violet
                              : _C.border,
                      borderRadius:
                          BorderRadius.circular(2),
                    ),
                  ),
                ),
                if (i < total - 1) const SizedBox(width: 4),
              ]),
            ),
          ),
          const SizedBox(width: 10),
          Text('$actuel/$total',
              style: _t(
                  size: 11,
                  w: FontWeight.w700,
                  c: _C.muted)),
        ],
      );
}

class _BackBtn extends StatelessWidget {
  final VoidCallback onTap;

  const _BackBtn({required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _C.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _C.border),
            ),
            child: const FaIcon(
                FontAwesomeIcons.chevronLeft,
                size: 12,
                color: _C.inkSoft),
          ),
          const SizedBox(width: 8),
          Text('Retour',
              style: _t(
                  size: 13,
                  w: FontWeight.w600,
                  c: _C.inkSoft)),
        ]),
      );
}

class _EtapeHeader extends StatelessWidget {
  final IconData icon;
  final Color color, light;
  final String titre, sous;

  const _EtapeHeader({
    required this.icon,
    required this.color,
    required this.light,
    required this.titre,
    required this.sous,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
                color: light,
                borderRadius: BorderRadius.circular(16)),
            child: Center(
                child: FaIcon(icon, size: 22, color: color)),
          ),
          const SizedBox(height: 14),
          Text(titre, style: _h(size: 24, w: FontWeight.w900)),
          const SizedBox(height: 5),
          Text(sous, style: _t(size: 13, c: _C.muted)),
        ],
      );
}

class _ErrorBanner extends StatelessWidget {
  final String message;

  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: _C.redLt,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: _C.red.withOpacity(0.3)),
        ),
        child: Row(children: [
          const FaIcon(
              FontAwesomeIcons.triangleExclamation,
              size: 13,
              color: _C.red),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message,
                style: _t(
                    size: 12,
                    w: FontWeight.w600,
                    c: _C.red)),
          ),
        ]),
      );
}

class _InfoBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String message;

  const _InfoBox({
    required this.icon,
    required this.color,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final lt = color == _C.amber
        ? _C.amberLt
        : color == _C.violet
            ? _C.violetLt
            : color == _C.green
                ? _C.greenLt
                : _C.tealLt;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: lt,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FaIcon(icon, size: 12, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: _t(
                  size: 12,
                  c: color.withOpacity(0.85),
                  w: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Input extends StatefulWidget {
  final TextEditingController ctrl;
  final String label, hint;
  final IconData icon;
  final Color color;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? formatters;

  const _Input({
    required this.ctrl,
    required this.label,
    required this.hint,
    required this.icon,
    required this.color,
    this.obscure = false,
    this.suffix,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.formatters,
  });

  @override
  State<_Input> createState() => _InputState();
}

class _InputState extends State<_Input> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding:
                const EdgeInsets.only(left: 2, bottom: 7),
            child: Text(widget.label,
                style: _t(
                    size: 12,
                    w: FontWeight.w700,
                    c: _C.inkSoft)),
          ),
          Focus(
            onFocusChange: (f) =>
                setState(() => _focused = f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                color: _focused ? _C.surface : _C.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _focused
                      ? widget.color
                      : _C.border2,
                  width: _focused ? 2 : 1,
                ),
                boxShadow: _focused
                    ? [
                        BoxShadow(
                            color: widget.color
                                .withOpacity(0.1),
                            blurRadius: 0,
                            spreadRadius: 3)
                      ]
                    : [],
              ),
              child: Row(children: [
                Padding(
                  padding:
                      const EdgeInsets.only(left: 13),
                  child: FaIcon(widget.icon,
                      size: 13,
                      color: _focused
                          ? widget.color
                          : _C.muted),
                ),
                Expanded(
                  child: TextFormField(
                    controller:      widget.ctrl,
                    obscureText:     widget.obscure,
                    keyboardType:    widget.keyboardType,
                    inputFormatters: widget.formatters,
                    style: _t(
                        size: 14,
                        w: FontWeight.w600,
                        c: _C.ink),
                    cursorColor: widget.color,
                    onChanged:   widget.onChanged,
                    validator:   widget.validator,
                    decoration: InputDecoration(
                      hintText:  widget.hint,
                      hintStyle: _t(size: 13, c: _C.muted),
                      border:    InputBorder.none,
                      contentPadding: const EdgeInsets
                          .symmetric(
                              horizontal: 11,
                              vertical: 14),
                      isDense: true,
                    ),
                  ),
                ),
                if (widget.suffix != null)
                  widget.suffix!,
              ]),
            ),
          ),
        ],
      );
}

class _Btn extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool loading;
  final bool enabled;
  final Color color;
  final VoidCallback onTap;

  const _Btn({
    required this.label,
    required this.icon,
    required this.loading,
    required this.color,
    required this.onTap,
    this.enabled = true,
  });

  @override
  State<_Btn> createState() => _BtnState();
}

class _BtnState extends State<_Btn> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && !widget.loading;

    return GestureDetector(
      onTapDown:
          active ? (_) => setState(() => _pressed = true) : null,
      onTapUp: active
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap();
            }
          : null,
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 130),
        transform: Matrix4.identity()
          ..scale(_pressed ? 0.97 : 1.0),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: active ? widget.color : _C.muted,
          borderRadius: BorderRadius.circular(14),
          boxShadow: active
              ? [
                  BoxShadow(
                      color: widget.color.withOpacity(0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 6))
                ]
              : [],
        ),
        child: widget.loading
            ? const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(widget.label,
                      style: _t(
                          size: 14,
                          w: FontWeight.w800,
                          c: Colors.white)),
                  const SizedBox(width: 10),
                  FaIcon(widget.icon,
                      size: 13, color: Colors.white),
                ],
              ),
      ),
    );
  }
}

class UpperCaseFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
          TextEditingValue o, TextEditingValue n) =>
      n.copyWith(
          text: n.text.toUpperCase(), selection: n.selection);
}