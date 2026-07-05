import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/transaction.dart';
import '../utils/categories.dart';

/// Écran d'ajout / édition d'une transaction (wireframe 3).
///
/// Si [transaction] est fourni, l'écran fonctionne en mode édition ;
/// sinon il fonctionne en mode création.
class AddEditScreen extends StatefulWidget {
  final TransactionModel? transaction;

  const AddEditScreen({super.key, this.transaction});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montantController = TextEditingController();
  final _noteController = TextEditingController();

  TransactionType _type = TransactionType.depense;
  String? _categorieSelectionnee;
  DateTime _date = DateTime.now();
  bool _isSaving = false;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final t = widget.transaction;
    if (t != null) {
      _montantController.text = t.montant.toStringAsFixed(0);
      _noteController.text = t.note ?? '';
      _type = t.type;
      _categorieSelectionnee = t.categorie;
      _date = t.date;
    }
  }

  @override
  void dispose() {
    _montantController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  List<CategoryInfo> get _categoriesDisponibles =>
      _type == TransactionType.depense ? depenseCategories : revenuCategories;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_categorieSelectionnee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une catégorie.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final montant = double.parse(_montantController.text.replaceAll(',', '.'));
    final transaction = TransactionModel(
      id: widget.transaction?.id,
      montant: montant,
      type: _type,
      categorie: _categorieSelectionnee!,
      date: _date,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
    );

    final db = DatabaseHelper.instance;
    if (_isEditing) {
      await db.updateTransaction(transaction);
    } else {
      await db.insertTransaction(transaction);
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier la transaction' : 'Nouvelle transaction'),
        backgroundColor: const Color(0xFF1A56DB),
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Montant
            TextFormField(
              controller: _montantController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                labelText: 'Montant (FCFA)',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le montant est requis.';
                }
                final parsed = double.tryParse(value.replaceAll(',', '.'));
                if (parsed == null || parsed <= 0) {
                  return 'Veuillez saisir un montant valide (> 0).';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Type : dépense / revenu
            const Text('Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _buildTypeChoice(TransactionType.depense, 'DÉPENSE', const Color(0xFFD93025))),
                const SizedBox(width: 10),
                Expanded(child: _buildTypeChoice(TransactionType.revenu, 'REVENU', const Color(0xFF188038))),
              ],
            ),
            const SizedBox(height: 20),

            // Catégorie
            const Text('Catégorie', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categoriesDisponibles.map((cat) {
                final selected = _categorieSelectionnee == cat.nom;
                return ChoiceChip(
                  label: Text(cat.nom),
                  avatar: Icon(cat.icone, size: 16, color: selected ? Colors.white : cat.couleur),
                  selected: selected,
                  selectedColor: cat.couleur,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) => setState(() => _categorieSelectionnee = cat.nom),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Date
            const Text('Date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(
                  '${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}',
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Note
            TextFormField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Note / description (optionnel)',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 32),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('ANNULER'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A56DB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 20, height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                          )
                        : const Text('ENREGISTRER', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChoice(TransactionType type, String label, Color color) {
    final selected = _type == type;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => setState(() {
        _type = type;
        // Réinitialise la catégorie si elle n'existe plus dans la nouvelle liste.
        if (!_categoriesDisponibles.any((c) => c.nom == _categorieSelectionnee)) {
          _categorieSelectionnee = null;
        }
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? color : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? color : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.grey.shade700,
            fontWeight: FontWeight.bold,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}
