import 'package:flutter/material.dart';

import '../utils/formatters.dart';

/// Carte affichée en haut de l'écran principal : solde disponible et
/// pourcentage du budget mensuel déjà utilisé (voir wireframe écran 2).
class SummaryCard extends StatelessWidget {
  final double solde;
  final double depensesDuMois;
  final double budgetMensuel;

  const SummaryCard({
    super.key,
    required this.solde,
    required this.depensesDuMois,
    required this.budgetMensuel,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = budgetMensuel > 0
        ? (depensesDuMois / budgetMensuel).clamp(0.0, 1.0)
        : 0.0;
    final pourcentage = (ratio * 100).round();
    final depassement = budgetMensuel > 0 && depensesDuMois > budgetMensuel;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4285F4), Color(0xFF1A56DB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Solde disponible',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            formatMontant(solde),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation<Color>(
                depassement ? const Color(0xFFFF6B6B) : Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            budgetMensuel > 0
                ? 'Budget du mois utilisé : $pourcentage%${depassement ? " — dépassé !" : ""}'
                : 'Aucun budget mensuel défini',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
