import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/transaction.dart';
import '../utils/categories.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import 'add_edit_screen.dart';
import 'detail_screen.dart';
import 'login_screen.dart';
import 'stats_screen.dart';

/// Écran principal : tableau de bord + liste des transactions (wireframe 2).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseHelper.instance;
  final _searchController = TextEditingController();

  int _navIndex = 0;
  List<TransactionModel> _transactions = [];
  double _solde = 0;
  double _depensesDuMois = 0;
  String _categorieFiltre = 'Toutes';
  bool _isLoading = true;

  // Budget mensuel indicatif utilisé pour la carte de résumé.
  static const double _budgetMensuel = 200000;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final transactions = await _db.searchTransactions(
      query: _searchController.text,
      categorie: _categorieFiltre,
    );
    final solde = await _db.getSolde();
    final depensesDuMois = await _db.getDepensesDuMois(DateTime.now());

    if (!mounted) return;
    setState(() {
      _transactions = transactions;
      _solde = solde;
      _depensesDuMois = depensesDuMois;
      _isLoading = false;
    });
  }

  Future<void> _goToAddTransaction() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddEditScreen()),
    );
    if (result == true) _loadData();
  }

  Future<void> _goToDetail(TransactionModel transaction) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailScreen(transaction: transaction)),
    );
    if (result == true) _loadData();
  }

  Future<void> _logout() async {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Mon Budget'),
        backgroundColor: const Color(0xFF1A56DB),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: _logout,
          ),
        ],
      ),
      body: _navIndex == 0 ? _buildHomeBody() : const StatsScreen(embedded: true),
      floatingActionButton: _navIndex == 0
          ? FloatingActionButton(
              onPressed: _goToAddTransaction,
              backgroundColor: const Color(0xFF1A56DB),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (i) => setState(() => _navIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Stats'),
        ],
      ),
    );
  }

  Widget _buildHomeBody() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SummaryCard(
            solde: _solde,
            depensesDuMois: _depensesDuMois,
            budgetMensuel: _budgetMensuel,
          ),
          const SizedBox(height: 18),
          _buildSearchAndFilter(),
          const SizedBox(height: 12),
          const Text(
            'Transactions récentes',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_transactions.isEmpty)
            _buildEmptyState()
          else
            ..._transactions.map(
              (t) => TransactionTile(transaction: t, onTap: () => _goToDetail(t)),
            ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    final categories = ['Toutes', ...{
      for (final c in [...depenseCategories, ...revenuCategories]) c.nom
    }];

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            onChanged: (_) => _loadData(),
            decoration: InputDecoration(
              hintText: 'Rechercher...',
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _categorieFiltre,
              icon: const Icon(Icons.filter_list, size: 18),
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 12))))
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _categorieFiltre = value);
                _loadData();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50),
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined, size: 56, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            'Aucune transaction pour le moment',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            "Appuyez sur + pour ajouter votre première dépense ou revenu.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
