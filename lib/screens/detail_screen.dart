import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/transaction.dart';
import '../utils/categories.dart';
import '../utils/formatters.dart';
import 'add_edit_screen.dart';

/// Écran de détail d'une transaction, avec actions Modifier / Supprimer
/// et confirmation modale avant suppression (wireframe 4).
class DetailScreen extends StatefulWidget {
  final TransactionModel transaction;

  const DetailScreen({super.key, required this.transaction});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late TransactionModel _transaction;

  @override
  void initState() {
    super.initState();
    _transaction = widget.transaction;
  }

  Future<void> _goToEdit() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddEditScreen(transaction: _transaction)),
    );
    if (result == true && mounted) {
      // Retourne à l'écran précédent en signalant qu'une mise à jour a eu lieu.
      Navigator.pop(context, true);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Supprimer cette dépense ?'),
        content: const Text('Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD93025),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await DatabaseHelper.instance.deleteTransaction(_transaction.id!);
      if (!mounted) return;
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = findCategoryInfo(_transaction.categorie);
    final montantColor = _transaction.isDepense
        ? const Color(0xFFD93025)
        : const Color(0xFF188038);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Détail de la transaction'),
        backgroundColor: const Color(0xFF1A56DB),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: info.couleur.withOpacity(0.15),
              child: Icon(info.icone, size: 40, color: info.couleur),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              formatMontantSigne(_transaction.montant, _transaction.isDepense),
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: montantColor),
            ),
          ),
          const SizedBox(height: 28),

          _buildInfoRow(Icons.category_outlined, 'Catégorie', _transaction.categorie),
          _buildInfoRow(Icons.calendar_today_outlined, 'Date', formatDate(_transaction.date)),
          _buildInfoRow(
            Icons.swap_vert,
            'Type',
            _transaction.isDepense ? 'Dépense' : 'Revenu',
          ),
          if (_transaction.note?.isNotEmpty == true)
            _buildInfoRow(Icons.notes_outlined, 'Note', _transaction.note!),

          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _goToEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('MODIFIER'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _confirmDelete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('SUPPRIMER'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD93025),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 14),
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
