import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/transaction.dart';

/// Gère l'accès à la base de données locale SQLite (via sqflite).
///
/// Deux tables sont créées :
/// - `transactions` : stocke toutes les dépenses et revenus de l'utilisateur.
/// - `users` : stocke un compte de démonstration pour l'écran de connexion.
///
/// Implémenté en singleton pour garantir une seule instance de connexion
/// ouverte pendant toute la durée de vie de l'application.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'budgettracker.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        montant REAL NOT NULL,
        type TEXT NOT NULL,
        categorie TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    // Compte de démonstration créé au premier lancement, pour permettre de
    // tester l'écran de connexion sans back-end externe.
    await db.insert('users', {'username': 'demo', 'password': 'demo123'});
  }

  // ---------------------------------------------------------------------
  // Authentification
  // ---------------------------------------------------------------------

  /// Vérifie les identifiants saisis contre la table `users`.
  /// Retourne `true` si le couple identifiant/mot de passe est valide.
  Future<bool> checkCredentials(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  // ---------------------------------------------------------------------
  // CRUD Transactions
  // ---------------------------------------------------------------------

  /// Insère une nouvelle transaction et retourne son identifiant généré.
  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await database;
    return db.insert('transactions', transaction.toMap());
  }

  /// Met à jour une transaction existante (identifiée par son id).
  Future<int> updateTransaction(TransactionModel transaction) async {
    final db = await database;
    return db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  /// Supprime une transaction par son identifiant.
  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  /// Récupère toutes les transactions, triées de la plus récente à la plus ancienne.
  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await database;
    final maps = await db.query('transactions', orderBy: 'date DESC, id DESC');
    return maps.map((m) => TransactionModel.fromMap(m)).toList();
  }

  /// Récupère les transactions filtrées par catégorie et/ou recherche textuelle.
  Future<List<TransactionModel>> searchTransactions({
    String? query,
    String? categorie,
  }) async {
    final db = await database;
    final where = <String>[];
    final args = <dynamic>[];

    if (query != null && query.trim().isNotEmpty) {
      where.add('(categorie LIKE ? OR note LIKE ?)');
      args.add('%$query%');
      args.add('%$query%');
    }
    if (categorie != null && categorie.isNotEmpty && categorie != 'Toutes') {
      where.add('categorie = ?');
      args.add(categorie);
    }

    final maps = await db.query(
      'transactions',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'date DESC, id DESC',
    );
    return maps.map((m) => TransactionModel.fromMap(m)).toList();
  }

  /// Calcule le solde global (somme des revenus - somme des dépenses).
  Future<double> getSolde() async {
    final transactions = await getAllTransactions();
    double solde = 0;
    for (final t in transactions) {
      solde += t.isDepense ? -t.montant : t.montant;
    }
    return solde;
  }

  /// Calcule le total des dépenses du mois en cours.
  Future<double> getDepensesDuMois(DateTime mois) async {
    final transactions = await getAllTransactions();
    double total = 0;
    for (final t in transactions) {
      if (t.isDepense && t.date.year == mois.year && t.date.month == mois.month) {
        total += t.montant;
      }
    }
    return total;
  }

  /// Regroupe les dépenses par catégorie (pour le diagramme circulaire).
  Future<Map<String, double>> getDepensesParCategorie({DateTime? depuis}) async {
    final transactions = await getAllTransactions();
    final Map<String, double> result = {};
    for (final t in transactions) {
      if (!t.isDepense) continue;
      if (depuis != null && t.date.isBefore(depuis)) continue;
      result[t.categorie] = (result[t.categorie] ?? 0) + t.montant;
    }
    return result;
  }

  /// Regroupe les dépenses par mois sur les [nbMois] derniers mois
  /// (pour le diagramme en barres). Retourne une liste ordonnée du plus
  /// ancien au plus récent, avec le libellé du mois et le total.
  Future<List<MapEntry<String, double>>> getDepensesParMois(int nbMois) async {
    final transactions = await getAllTransactions();
    final now = DateTime.now();
    final List<MapEntry<String, double>> result = [];

    for (int i = nbMois - 1; i >= 0; i--) {
      final mois = DateTime(now.year, now.month - i, 1);
      double total = 0;
      for (final t in transactions) {
        if (t.isDepense && t.date.year == mois.year && t.date.month == mois.month) {
          total += t.montant;
        }
      }
      final label = '${mois.month.toString().padLeft(2, '0')}/${mois.year.toString().substring(2)}';
      result.add(MapEntry(label, total));
    }
    return result;
  }
}
