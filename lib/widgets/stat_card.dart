// ============================================================
// lib/widgets/stat_card.dart
// ============================================================
import 'package:flutter/material.dart';

class StatCard extends StatelessWidget {
  final String titre;
  final String valeur;
  final IconData icone;
  final Color couleur;

  const StatCard({
    super.key,
    required this.titre,
    required this.valeur,
    required this.icone,
    required this.couleur,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: couleur.withOpacity(0.08),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: couleur.withOpacity(0.2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icone, color: couleur, size: 28),
        const SizedBox(height: 8),
        Text(valeur, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: couleur)),
        const SizedBox(height: 2),
        Text(titre, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
      ],
    ),
  );
}
