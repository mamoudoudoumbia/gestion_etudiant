// ============================================================
// lib/screens/auth/login_screen.dart
// Design HôtelCI adapté au Système de Gestion Académique EduGest CI
// Dépendances : google_fonts, font_awesome_flutter, provider
// ============================================================
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';

// ── PALETTE DE COULEURS ──────────────────────────────────────
abstract class _C {
  static const ink = Color(0xFF111318);
  static const inkSoft = Color(0xFF3A3D45);
  static const muted = Color(0xFF8A8F9E);
  static const border = Color(0xFFE4E6ED);
  static const bg = Color(0xFFF7F7F9);
  static const white = Color(0xFFFFFFFF);
  static const blue = Color(0xFF1565C0);
  static const blueDk = Color(0xFF0D47A1);
  static const blueLt = Color(0x1A1565C0);
  static const gold = Color(0xFFF3C300);
  static const red = Color(0xFFD63031);
  static const teal = Color(0xFF00897B);
  static const purple = Color(0xFF6A1B9A);
}

// ── TYPOGRAPHIES ────────────────────────────────────────────
TextStyle _serif({
  double size = 16,
  FontWeight w = FontWeight.w400,
  Color color = _C.ink,
  bool italic = false,
}) =>
    GoogleFonts.playfairDisplay(
      fontSize: size,
      fontWeight: w,
      color: color,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    );

TextStyle _sans({
  double size = 14,
  FontWeight w = FontWeight.w400,
  Color color = _C.ink,
  double spacing = 0,
}) =>
    GoogleFonts.dmSans(
      fontSize: size,
      fontWeight: w,
      color: color,
      letterSpacing: spacing,
    );

// ── COMPOSANT PRINCIPAL ──────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  
  bool _obscure = true;
  bool _hasError = false;
  int _activeDot = 0;

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(
      CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic),
    );
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _hasError = false);
    
    // Correction : Ajout du type explicite <AuthService> pour Provider
    final ok = await context.read<AuthService>().seConnecter(
          _emailCtrl.text.trim(),
          _passCtrl.text,
        );
        
    if (!ok && mounted) {
      setState(() => _hasError = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLoading = context.watch<AuthService>().isLoading;

    return Scaffold(
      backgroundColor: _C.white,
      body: screenWidth >= 900
          ? _DesktopLayout(
              fadeAnim: _fadeAnim,
              slideAnim: _slideAnim,
              formKey: _formKey,
              emailCtrl: _emailCtrl,
              passCtrl: _passCtrl,
              obscure: _obscure,
              hasError: _hasError,
              activeDot: _activeDot,
              isLoading: isLoading,
              onSubmit: _submit,
              onEmailFocus: () => setState(() => _activeDot = 1),
              onPassFocus: () => setState(() => _activeDot = 2),
              onToggleObscure: () => setState(() => _obscure = !_obscure),
              onSelectDemo: (email) => setState(() {
                _emailCtrl.text = email;
                _passCtrl.text = 'password123';
              }),
            )
          : SafeArea(
              child: SingleChildScrollView(
                child: _FormContent(
                  fadeAnim: _fadeAnim,
                  slideAnim: _slideAnim,
                  formKey: _formKey,
                  emailCtrl: _emailCtrl,
                  passCtrl: _passCtrl,
                  obscure: _obscure,
                  hasError: _hasError,
                  activeDot: _activeDot,
                  isLoading: isLoading,
                  onSubmit: _submit,
                  onEmailFocus: () => setState(() => _activeDot = 1),
                  onPassFocus: () => setState(() => _activeDot = 2),
                  onToggleObscure: () => setState(() => _obscure = !_obscure),
                  onSelectDemo: (email) => setState(() {
                    _emailCtrl.text = email;
                    _passCtrl.text = 'password123';
                  }),
                ),
              ),
            ),
    );
  }
}

// ── DISPOSITION RESPONSIVE (GRANDS ÉCRANS) ───────────────────
class _DesktopLayout extends StatelessWidget {
  final Animation<double> fadeAnim;
  final Animation<Offset> slideAnim;
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl;
  final TextEditingController passCtrl;
  final bool obscure;
  final bool hasError;
  final int activeDot;
  final bool isLoading;
  final VoidCallback onSubmit;
  final VoidCallback onEmailFocus;
  final VoidCallback onPassFocus;
  final VoidCallback onToggleObscure;
  final ValueChanged<String> onSelectDemo;

  const _DesktopLayout({
    required this.fadeAnim,
    required this.slideAnim,
    required this.formKey,
    required this.emailCtrl,
    required this.passCtrl,
    required this.obscure,
    required this.hasError,
    required this.activeDot,
    required this.isLoading,
    required this.onSubmit,
    required this.onEmailFocus,
    required this.onPassFocus,
    required this.onToggleObscure,
    required this.onSelectDemo,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: _VisualPanel()),
        Expanded(
          child: _FormContent(
            fadeAnim: fadeAnim,
            slideAnim: slideAnim,
            formKey: formKey,
            emailCtrl: emailCtrl,
            passCtrl: passCtrl,
            obscure: obscure,
            hasError: hasError,
            activeDot: activeDot,
            isLoading: isLoading,
            onSubmit: onSubmit,
            onEmailFocus: onEmailFocus,
            onPassFocus: onPassFocus,
            onToggleObscure: onToggleObscure,
            onSelectDemo: onSelectDemo,
          ),
        ),
      ],
    );
  }
}

// ── CONTENU DU FORMULAIRE (EXTRAIT POUR RÉUTILISATION) ───────
class _FormContent extends StatelessWidget {
  final Animation<double> fadeAnim;
  final Animation<Offset> slideAnim;
  final GlobalKey<FormState> formKey;
  final TextEditingController emailCtrl;
  final TextEditingController passCtrl;
  final bool obscure;
  final bool hasError;
  final int activeDot;
  final bool isLoading;
  final VoidCallback onSubmit;
  final VoidCallback onEmailFocus;
  final VoidCallback onPassFocus;
  final VoidCallback onToggleObscure;
  final ValueChanged<String> onSelectDemo;

  const _FormContent({
    required this.fadeAnim,
    required this.slideAnim,
    required this.formKey,
    required this.emailCtrl,
    required this.passCtrl,
    required this.obscure,
    required this.hasError,
    required this.activeDot,
    required this.isLoading,
    required this.onSubmit,
    required this.onEmailFocus,
    required this.onPassFocus,
    required this.onToggleObscure,
    required this.onSelectDemo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _C.white,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 52),
      child: FadeTransition(
        opacity: fadeAnim,
        child: SlideTransition(
          position: slideAnim,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _ProgressDots(active: activeDot),
                const SizedBox(height: 32),
                Text(
                  'ESPACE SÉCURISÉ',
                  style: _sans(size: 10, w: FontWeight.w600, color: _C.blue, spacing: 2.0),
                ),
                const SizedBox(height: 10),
                Text(
                  'Bon retour\nparmi nous.',
                  style: _serif(size: 32, w: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Connectez-vous pour accéder à vos cours, notes et résultats académiques.',
                  style: _sans(size: 13, color: _C.muted),
                ),
                const SizedBox(height: 28),
                _DemoBox(onSelect: onSelectDemo),
                const SizedBox(height: 24),
                Form(
                  key: formKey,
                  child: Column(
                    children: [
                      if (hasError) ...[
                        const _ErrorBox(),
                        const SizedBox(height: 20),
                      ],
                      _FieldGroup(
                        label: 'Adresse email',
                        icon: FontAwesomeIcons.envelope,
                        child: _FieldInput(
                          controller: emailCtrl,
                          hint: 'votre@ecole.ci',
                          icon: FontAwesomeIcons.envelope,
                          keyboardType: TextInputType.emailAddress,
                          onFocus: onEmailFocus,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _FieldGroup(
                        label: 'Mot de passe',
                        icon: FontAwesomeIcons.lock,
                        child: _FieldInput(
                          controller: passCtrl,
                          hint: '••••••••••',
                          icon: FontAwesomeIcons.lock,
                          obscure: obscure,
                          onFocus: onPassFocus,
                          suffix: GestureDetector(
                            onTap: onToggleObscure,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 14),
                              child: FaIcon(
                                obscure ? FontAwesomeIcons.eye : FontAwesomeIcons.eyeSlash,
                                size: 13,
                                color: _C.muted,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SubmitButton(loading: isLoading, onTap: onSubmit),
                    ],
                  ),
                ),
                const _DividerRow(),
                const _TrustRow(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── PANNEAU VISUEL GAUCHE ──────────────────────────────────
class _VisualPanel extends StatefulWidget {
  const _VisualPanel();

  @override
  State<_VisualPanel> createState() => _VisualPanelState();
}

class _VisualPanelState extends State<_VisualPanel> with SingleTickerProviderStateMixin {
  late final AnimationController _zoom;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _zoom = AnimationController(
      vsync: this, 
      duration: const Duration(seconds: 20),
    )..repeat(reverse: true);
    
    _scale = Tween<double>(begin: 1.05, end: 1.12).animate(
      CurvedAnimation(parent: _zoom, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _scale,
          builder: (context, child) => Transform.scale(
            scale: _scale.value,
            child: Image.network(
              'https://images.unsplash.com/photo-1562774053-701939374585?q=80&w=1200',
              fit: BoxFit.cover,
              color: Colors.black.withOpacity(0.50),
              colorBlendMode: BlendMode.darken,
              errorBuilder: (_, __, ___) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0D47A1), Color(0xFF1565C0)],
                  ),
                ),
              ),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.black.withOpacity(0.55),
                Colors.black.withOpacity(0.20),
                const Color(0xFF1565C0).withOpacity(0.25),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(52),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _C.blue,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: FaIcon(FontAwesomeIcons.graduationCap, size: 18, color: _C.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: _C.white,
                      ),
                      children: const [
                        TextSpan(text: 'EduGest'),
                        TextSpan(text: ' CI', style: TextStyle(color: _C.gold)),
                      ],
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 36,
                        fontWeight: FontWeight.w400,
                        color: _C.white,
                        height: 1.3,
                      ),
                      children: const [
                        TextSpan(text: "Gérez votre\nparcours ", style: TextStyle(fontStyle: FontStyle.italic)),
                        TextSpan(
                          text: 'académique',
                          style: TextStyle(fontStyle: FontStyle.normal, fontWeight: FontWeight.w700, color: _C.gold),
                        ),
                        TextSpan(text: '\nfacilement.', style: TextStyle(fontStyle: FontStyle.italic)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(height: 1, color: Colors.white.withOpacity(0.15)),
                  const SizedBox(height: 28),
                  const Row(
                    children: [
                      _StatItem(value: '3', label: 'Rôles', icon: FontAwesomeIcons.users),
                      SizedBox(width: 32),
                      _StatItem(value: '100%', label: 'Sécurisé', icon: FontAwesomeIcons.shieldHalved),
                      SizedBox(width: 32),
                      _StatItem(value: '24/7', label: 'Disponible', icon: FontAwesomeIcons.clockRotateLeft),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(0.12)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ACCÈS PAR RÔLE',
                          style: GoogleFonts.dmSans(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.5),
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Row(
                          children: [
                            _RoleBadge(label: 'Étudiant', color: _C.blue),
                            SizedBox(width: 8),
                            _RoleBadge(label: 'Enseignant', color: _C.teal),
                            SizedBox(width: 8),
                            _RoleBadge(label: 'Admin', color: _C.purple),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── COMPOSANTS UNITAIRES ACCESSOIRES (ALL CONST) ─────────────
class _StatItem extends StatelessWidget {
  final String value, label;
  final IconData icon;
  const _StatItem({required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FaIcon(icon, size: 13, color: _C.gold),
        const SizedBox(height: 6),
        Text(value, style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w700, color: _C.white)),
        const SizedBox(height: 2),
        Text(
          label.toUpperCase(),
          style: GoogleFonts.dmSans(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Colors.white.withOpacity(0.5),
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _RoleBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
      ),
    );
  }
}

class _DemoBox extends StatelessWidget {
  final ValueChanged<String> onSelect;
  const _DemoBox({required this.onSelect});

  static const _comptes = [
    {'label': 'Étudiant', 'email': 'etudiant@ecole.ci', 'color': _C.blue, 'icon': FontAwesomeIcons.userGraduate},
    {'label': 'Enseignant', 'email': 'enseignant@ecole.ci', 'color': _C.teal, 'icon': FontAwesomeIcons.chalkboardUser},
    {'label': 'Admin', 'email': 'admin@ecole.ci', 'color': _C.purple, 'icon': FontAwesomeIcons.userShield},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F4FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD0D9F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FaIcon(FontAwesomeIcons.circleInfo, size: 12, color: _C.blue),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Démo — mot de passe : password123',
                  style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w500, color: _C.blue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: _comptes.map((c) {
              final color = c['color'] as Color;
              return GestureDetector(
                onTap: () => onSelect(c['email'] as String),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: color.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FaIcon(c['icon'] as IconData, size: 11, color: color),
                      const SizedBox(width: 6),
                      Text(
                        c['label'] as String,
                        style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600, color: color),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ProgressDots extends StatelessWidget {
  final int active;
  const _ProgressDots({required this.active});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        3,
        (i) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(right: 8),
          width: i == active ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: i == active ? _C.blue : _C.border,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }
}

class _FieldGroup extends StatelessWidget {
  final String label;
  final IconData icon;
  final Widget child;
  const _FieldGroup({required this.label, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            FaIcon(icon, size: 11, color: _C.muted),
            const SizedBox(width: 7),
            Text(
              label.toUpperCase(),
              style: _sans(size: 10, w: FontWeight.w600, color: _C.inkSoft, spacing: 1.0),
            ),
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _FieldInput extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final Widget? suffix;
  final VoidCallback? onFocus;
  final TextInputType keyboardType;

  const _FieldInput({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.suffix,
    this.onFocus,
    this.keyboardType = TextInputType.text,
  });

  @override
  State<_FieldInput> createState() => _FieldInputState();
}

class _FieldInputState extends State<_FieldInput> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (hasFocus) {
        setState(() => _focused = hasFocus);
        if (hasFocus) widget.onFocus?.call();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: _focused ? _C.white : _C.bg,
          border: Border.all(color: _focused ? _C.blue : _C.border, width: 1.5),
          borderRadius: BorderRadius.circular(10),
          boxShadow: _focused ? const [BoxShadow(color: _C.blueLt, blurRadius: 0, spreadRadius: 4)] : [],
        ),
        child: Row(
          children: [
            const SizedBox(width: 15),
            FaIcon(widget.icon, size: 13, color: _focused ? _C.blue : _C.muted),
            Expanded(
              child: TextFormField(
                controller: widget.controller,
                obscureText: widget.obscure,
                keyboardType: widget.keyboardType,
                style: GoogleFonts.dmSans(fontSize: 14, color: _C.ink),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: GoogleFonts.dmSans(fontSize: 14, color: _C.muted, fontWeight: FontWeight.w300),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  isDense: true,
                ),
                validator: (v) => (v == null || v.isEmpty) ? 'Champ requis' : null,
              ),
            ),
            if (widget.suffix != null) widget.suffix!,
          ],
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 400),
      builder: (_, value, child) => Opacity(opacity: value, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: _C.red.withOpacity(0.07),
          border: Border(
            top: BorderSide(color: _C.red.withOpacity(0.2)),
            right: BorderSide(color: _C.red.withOpacity(0.2)),
            bottom: BorderSide(color: _C.red.withOpacity(0.2)),
            left: const BorderSide(color: _C.red, width: 3),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const FaIcon(FontAwesomeIcons.circleExclamation, size: 14, color: _C.red),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Email ou mot de passe incorrect. Veuillez réessayer.',
                style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w500, color: _C.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmitButton extends StatefulWidget {
  final bool loading;
  final VoidCallback onTap;
  const _SubmitButton({required this.loading, required this.onTap});

  @override
  State<_SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<_SubmitButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.loading ? null : widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          margin: const EdgeInsets.only(top: 10),
          decoration: BoxDecoration(
            color: _hovered ? _C.blueDk : _C.blue,
            borderRadius: BorderRadius.circular(10),
            boxShadow: _hovered
                ? [BoxShadow(color: _C.blue.withOpacity(0.35), blurRadius: 24, offset: const Offset(0, 8))]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.loading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: _C.white),
                )
              else ...[
                Text(
                  'SE CONNECTER',
                  style: GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w600, color: _C.white, letterSpacing: 0.8),
                ),
                const SizedBox(width: 10),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  transform: Matrix4.translationValues(_hovered ? 3 : 0, 0, 0),
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(color: _C.gold, shape: BoxShape.circle),
                    child: const Center(
                      child: FaIcon(FontAwesomeIcons.arrowRight, size: 10, color: _C.ink),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DividerRow extends StatelessWidget {
  const _DividerRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        children: [
          const Expanded(child: Divider(color: _C.border)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              'Accès réservé aux membres',
              style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w500, color: _C.muted),
            ),
          ),
          const Expanded(child: Divider(color: _C.border)),
        ],
      ),
    );
  }
}

class _TrustRow extends StatelessWidget {
  const _TrustRow();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Divider(color: _C.border),
        SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _TrustItem(icon: FontAwesomeIcons.shieldHalved, label: 'Sécurisé'),
            SizedBox(width: 16),
            _TrustItem(icon: FontAwesomeIcons.lock, label: 'Données protégées'),
            SizedBox(width: 16),
            _TrustItem(icon: FontAwesomeIcons.userShield, label: 'Accès par rôle'),
          ],
        ),
      ],
    );
  }
}

class _TrustItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _TrustItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        FaIcon(icon, size: 12, color: _C.blue),
        const SizedBox(width: 6),
        Text(label, style: GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w500, color: _C.muted)),
      ],
    );
  }
}
