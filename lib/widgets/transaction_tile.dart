import 'package:flutter/material.dart';

import '../models/transaction.dart';
import '../utils/categories.dart';
import '../utils/formatters.dart';

/// Ligne de la liste des transactions affichée sur l'écran principal.
/// Voir wireframe écran 2 : icône de catégorie, libellé, date, montant coloré.
class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback onTap;

  const TransactionTile({
    super.key,
    required this.transaction,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final info = findCategoryInfo(transaction.categorie);
    final montantColor = transaction.isDepense
        ? const Color(0xFFD93025)
        : const Color(0xFF188038);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: info.couleur.withOpacity(0.15),
          child: Icon(info.icone, color: info.couleur, size: 20),
        ),
        title: Text(
          transaction.categorie,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          transaction.note?.isNotEmpty == true
              ? transaction.note!
              : formatDate(transaction.date),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formatMontantSigne(transaction.montant, transaction.isDepense),
              style: TextStyle(
                color: montantColor,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            if (transaction.note?.isNotEmpty == true)
              Text(
                formatDate(transaction.date),
                style: TextStyle(color: Colors.grey.shade500, fontSize: 10),
              ),
          ],
        ),
      ),
    );
  }
}
