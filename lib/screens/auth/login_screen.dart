// ============================================================
// lib/screens/auth/login_screen.dart
// EduGest CI — Design Fun & Coloré · Routing silencieux par préfixe
// Dépendances : google_fonts, font_awesome_flutter, provider
// ============================================================
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';

// ── PALETTE FUN & FRAÎCHE ────────────────────────────────────
abstract class _C {
  static const bg       = Color(0xFFF6F4FF);   // violet très pâle
  static const white    = Color(0xFFFFFFFF);
  static const card     = Color(0xFFFFFFFF);
  static const border   = Color(0xFFE4E0F8);
  static const borderHi = Color(0xFFC4BBEE);

  // Textes
  static const ink      = Color(0xFF1A1535);
  static const inkSoft  = Color(0xFF4A4468);
  static const muted    = Color(0xFFA09DC0);

  // Accent principal — violet-indigo punchy
  static const violet   = Color(0xFF6C47FF);
  static const violetDk = Color(0xFF5030E0);
  static const violetLt = Color(0x206C47FF);

  // Accents fun secondaires
  static const coral    = Color(0xFFFF6B6B);
  static const mint     = Color(0xFF06D6A0);
  static const amber    = Color(0xFFFFB347);

  // Erreur
  static const error    = Color(0xFFE53E3E);
  static const errorBg  = Color(0x14E53E3E);
}

// ── TYPOGRAPHIES ─────────────────────────────────────────────
TextStyle _head({double size = 32, FontWeight w = FontWeight.w700, Color color = _C.ink}) =>
    GoogleFonts.nunito(fontSize: size, fontWeight: w, color: color, letterSpacing: -0.3);

TextStyle _body({double size = 14, FontWeight w = FontWeight.w400, Color color = _C.inkSoft, double spacing = 0}) =>
    GoogleFonts.nunito(fontSize: size, fontWeight: w, color: color, letterSpacing: spacing);

// ── ÉCRAN PRINCIPAL ──────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey  = GlobalKey<FormState>();
  final _idCtrl   = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _obscure  = true;
  bool _hasError = false;

  late final AnimationController _animCtrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
    _fade  = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _idCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  // ── Routing silencieux par préfixe ────────────────────────
  // Aucun indice de format n'est affiché dans l'UI.
  // Le routage se fait uniquement côté logique après authentification.
  void _redirectByPrefix(String id) {
    final upper = id.trim().toUpperCase();
    if (upper.startsWith('ENS')) {
      Navigator.pushReplacementNamed(context, '/enseignant');
    } else if (upper.startsWith('ETU')) {
      Navigator.pushReplacementNamed(context, '/etudiant');
    } else {
      Navigator.pushReplacementNamed(context, '/admin');
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _hasError = false);

    final ok = await context.read<AuthService>().seConnecter(
      _idCtrl.text.trim(),
      _passCtrl.text,
    );

    if (!mounted) return;
    if (ok) {
      _redirectByPrefix(_idCtrl.text);
    } else {
      setState(() => _hasError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isLoading = context.watch<AuthService>().isLoading;

    return Scaffold(
      backgroundColor: _C.bg,
      body: w >= 900
          ? _DesktopLayout(
              fade: _fade, slide: _slide,
              formKey: _formKey, idCtrl: _idCtrl, passCtrl: _passCtrl,
              obscure: _obscure, hasError: _hasError,
              isLoading: isLoading, onSubmit: _submit,
              onToggleObscure: () => setState(() => _obscure = !_obscure),
            )
          : SafeArea(
              child: SingleChildScrollView(
                child: _FormPanel(
                  fade: _fade, slide: _slide,
                  formKey: _formKey, idCtrl: _idCtrl, passCtrl: _passCtrl,
                  obscure: _obscure, hasError: _hasError,
                  isLoading: isLoading, onSubmit: _submit,
                  onToggleObscure: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
    );
  }
}

// ── LAYOUT DESKTOP ───────────────────────────────────────────
class _DesktopLayout extends StatelessWidget {
  final Animation<double> fade;
  final Animation<Offset> slide;
  final GlobalKey<FormState> formKey;
  final TextEditingController idCtrl, passCtrl;
  final bool obscure, hasError, isLoading;
  final VoidCallback onSubmit, onToggleObscure;

  const _DesktopLayout({
    required this.fade, required this.slide,
    required this.formKey, required this.idCtrl, required this.passCtrl,
    required this.obscure, required this.hasError,
    required this.isLoading, required this.onSubmit, required this.onToggleObscure,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: _BrandPanel()),
        Expanded(
          child: _FormPanel(
            fade: fade, slide: slide,
            formKey: formKey, idCtrl: idCtrl, passCtrl: passCtrl,
            obscure: obscure, hasError: hasError,
            isLoading: isLoading, onSubmit: onSubmit,
            onToggleObscure: onToggleObscure,
          ),
        ),
      ],
    );
  }
}

// ── PANNEAU GAUCHE MARQUE ────────────────────────────────────
class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6C47FF), Color(0xFF9B59B6), Color(0xFFFF6B6B)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Cercles décoratifs flottants
          Positioned(top: -60, right: -60,
            child: _Blob(size: 260, color: Colors.white.withOpacity(0.07))),
          Positioned(bottom: 80, left: -80,
            child: _Blob(size: 320, color: Colors.white.withOpacity(0.06))),
          Positioned(top: 200, right: 40,
            child: _Blob(size: 120, color: Colors.white.withOpacity(0.09))),
          Positioned(bottom: -40, right: 60,
            child: _Blob(size: 180, color: _C.coral.withOpacity(0.25))),

          Padding(
            padding: const EdgeInsets.all(52),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo
                Row(
                  children: [
                    Container(
                      width: 46, height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                      ),
                      child: const Center(
                        child: FaIcon(FontAwesomeIcons.graduationCap, size: 20, color: _C.white),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'EduGest CI',
                          style: GoogleFonts.nunito(
                            fontSize: 22, fontWeight: FontWeight.w800, color: _C.white,
                          ),
                        ),
                        Text(
                          'Gestion Académique',
                          style: GoogleFonts.nunito(
                            fontSize: 11, fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.65), letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const Spacer(),

                // Headline
                Text(
                  'Votre parcours,\nvotre réussite. 🎓',
                  style: GoogleFonts.nunito(
                    fontSize: 40, fontWeight: FontWeight.w800,
                    color: _C.white, height: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Accédez à vos cours, résultats\net ressources en un seul endroit.',
                  style: GoogleFonts.nunito(
                    fontSize: 15, fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.75),
                  ),
                ),

                const SizedBox(height: 40),

                // Cartes stats fun
                Row(
                  children: [
                    _StatCard(value: '3', label: 'Rôles', emoji: '👤'),
                    const SizedBox(width: 12),
                    _StatCard(value: '100%', label: 'Sécurisé', emoji: '🔒'),
                    const SizedBox(width: 12),
                    _StatCard(value: '24/7', label: 'Accès', emoji: '⚡'),
                  ],
                ),

                const SizedBox(height: 40),

                Text(
                  '© 2024 EduGest CI',
                  style: GoogleFonts.nunito(
                    fontSize: 11, color: Colors.white.withOpacity(0.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final Color color;
  const _Blob({required this.size, required this.color});
  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

class _StatCard extends StatelessWidget {
  final String value, label, emoji;
  const _StatCard({required this.value, required this.label, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 6),
          Text(value, style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w800, color: _C.white)),
          Text(
            label,
            style: GoogleFonts.nunito(
              fontSize: 11, fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

// ── PANNEAU FORMULAIRE ───────────────────────────────────────
class _FormPanel extends StatelessWidget {
  final Animation<double> fade;
  final Animation<Offset> slide;
  final GlobalKey<FormState> formKey;
  final TextEditingController idCtrl, passCtrl;
  final bool obscure, hasError, isLoading;
  final VoidCallback onSubmit, onToggleObscure;

  const _FormPanel({
    required this.fade, required this.slide,
    required this.formKey, required this.idCtrl, required this.passCtrl,
    required this.obscure, required this.hasError,
    required this.isLoading, required this.onSubmit, required this.onToggleObscure,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _C.bg,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 52),
      child: FadeTransition(
        opacity: fade,
        child: SlideTransition(
          position: slide,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // En-tête fun
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Bon retour\u00A0! ',
                        style: _head(size: 34, w: FontWeight.w800),
                      ),
                      const TextSpan(text: '👋', style: TextStyle(fontSize: 30)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Connectez-vous pour accéder\nà votre espace académique.',
                  style: _body(size: 14, color: _C.muted),
                ),

                const SizedBox(height: 32),

                Form(
                  key: formKey,
                  child: Column(
                    children: [
                      if (hasError) ...[
                        const _ErrorCard(),
                        const SizedBox(height: 20),
                      ],

                      // Champ identifiant — hint neutre, aucun indice de format
                      _Input(
                        controller: idCtrl,
                        label: 'Identifiant',
                        hint: 'Votre identifiant',
                        icon: FontAwesomeIcons.idCard,
                        accentColor: _C.violet,
                      ),

                      const SizedBox(height: 18),

                      // Champ mot de passe
                      _Input(
                        controller: passCtrl,
                        label: 'Mot de passe',
                        hint: '••••••••••',
                        icon: FontAwesomeIcons.lock,
                        obscure: obscure,
                        accentColor: _C.coral,
                        suffix: GestureDetector(
                          onTap: onToggleObscure,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: FaIcon(
                              obscure ? FontAwesomeIcons.eye : FontAwesomeIcons.eyeSlash,
                              size: 14, color: _C.muted,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Lien mot de passe oublié — aucun badge / bouton superflu
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Mot de passe oublié ?',
                            style: _body(size: 12, w: FontWeight.w600, color: _C.violet),
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      _LoginButton(loading: isLoading, onTap: onSubmit),
                    ],
                  ),
                ),

                const SizedBox(height: 36),

                // Trust bar
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  decoration: BoxDecoration(
                    color: _C.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _C.border),
                    boxShadow: [
                      BoxShadow(
                        color: _C.violet.withOpacity(0.06),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _TrustChip(icon: FontAwesomeIcons.shieldHalved, label: 'Sécurisé', color: _C.mint),
                      _TrustChip(icon: FontAwesomeIcons.lock, label: 'Chiffré', color: _C.violet),
                      _TrustChip(icon: FontAwesomeIcons.userShield, label: 'Privé', color: _C.coral),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── CHAMP DE SAISIE ──────────────────────────────────────────
class _Input extends StatefulWidget {
  final TextEditingController controller;
  final String label, hint;
  final IconData icon;
  final Color accentColor;
  final bool obscure;
  final Widget? suffix;

  const _Input({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.accentColor,
    this.obscure = false,
    this.suffix,
  });

  @override
  State<_Input> createState() => _InputState();
}

class _InputState extends State<_Input> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            widget.label,
            style: _body(size: 13, w: FontWeight.w700, color: _C.inkSoft),
          ),
        ),
        Focus(
          onFocusChange: (f) => setState(() => _focused = f),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: _focused ? _C.white : const Color(0xFFF0EEF9),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _focused ? widget.accentColor : _C.border,
                width: 2,
              ),
              boxShadow: _focused
                  ? [BoxShadow(color: widget.accentColor.withOpacity(0.15), blurRadius: 0, spreadRadius: 4)]
                  : [],
            ),
            child: Row(
              children: [
                const SizedBox(width: 16),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  child: FaIcon(
                    widget.icon,
                    size: 15,
                    color: _focused ? widget.accentColor : _C.muted,
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    controller: widget.controller,
                    obscureText: widget.obscure,
                    style: _body(size: 14, w: FontWeight.w600, color: _C.ink),
                    cursorColor: widget.accentColor,
                    decoration: InputDecoration(
                      hintText: widget.hint,
                      hintStyle: _body(size: 14, color: _C.muted),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      isDense: true,
                    ),
                    validator: (v) => (v == null || v.isEmpty) ? 'Ce champ est requis' : null,
                  ),
                ),
                if (widget.suffix != null) widget.suffix!,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── BOUTON CONNEXION ─────────────────────────────────────────
class _LoginButton extends StatefulWidget {
  final bool loading;
  final VoidCallback onTap;
  const _LoginButton({required this.loading, required this.onTap});
  @override
  State<_LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<_LoginButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.loading ? null : widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 17),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _hovered
                  ? [const Color(0xFF5030E0), const Color(0xFF9B59B6)]
                  : [const Color(0xFF6C47FF), const Color(0xFFAB68FF)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: _C.violet.withOpacity(_hovered ? 0.5 : 0.3),
                blurRadius: _hovered ? 30 : 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: widget.loading
              ? const Center(
                  child: SizedBox(
                    width: 22, height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: _C.white),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Se connecter',
                      style: _body(size: 15, w: FontWeight.w800, color: _C.white),
                    ),
                    const SizedBox(width: 10),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      transform: Matrix4.translationValues(_hovered ? 4 : 0, 0, 0),
                      child: const FaIcon(FontAwesomeIcons.arrowRight, size: 14, color: _C.white),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// ── CARTE ERREUR ─────────────────────────────────────────────
class _ErrorCard extends StatelessWidget {
  const _ErrorCard();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      builder: (_, v, child) => Opacity(opacity: v, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: _C.errorBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _C.error.withOpacity(0.35)),
        ),
        child: Row(
          children: [
            const FaIcon(FontAwesomeIcons.triangleExclamation, size: 14, color: _C.error),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Identifiant ou mot de passe incorrect.',
                style: _body(size: 13, w: FontWeight.w600, color: _C.error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── CHIP DE CONFIANCE ────────────────────────────────────────
class _TrustChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _TrustChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FaIcon(icon, size: 13, color: color),
        const SizedBox(width: 6),
        Text(label, style: _body(size: 12, w: FontWeight.w600, color: _C.inkSoft)),
      ],
    );
  }
}