/// Types de transaction possibles.
enum TransactionType { depense, revenu }

extension TransactionTypeX on TransactionType {
  String get value => this == TransactionType.depense ? 'depense' : 'revenu';

  static TransactionType fromValue(String value) {
    return value == 'revenu' ? TransactionType.revenu : TransactionType.depense;
  }
}

/// Représente une transaction financière (dépense ou revenu) stockée en base.
class TransactionModel {
  final int? id;
  final double montant;
  final TransactionType type;
  final String categorie;
  final DateTime date;
  final String? note;

  const TransactionModel({
    this.id,
    required this.montant,
    required this.type,
    required this.categorie,
    required this.date,
    this.note,
  });

  /// Crée une copie de la transaction avec certains champs modifiés.
  TransactionModel copyWith({
    int? id,
    double? montant,
    TransactionType? type,
    String? categorie,
    DateTime? date,
    String? note,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      montant: montant ?? this.montant,
      type: type ?? this.type,
      categorie: categorie ?? this.categorie,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  /// Conversion vers une Map pour l'insertion/mise à jour SQLite.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'montant': montant,
      'type': type.value,
      'categorie': categorie,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  /// Construction d'une transaction à partir d'une ligne SQLite.
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      montant: (map['montant'] as num).toDouble(),
      type: TransactionTypeX.fromValue(map['type'] as String),
      categorie: map['categorie'] as String,
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String?,
    );
  }

  bool get isDepense => type == TransactionType.depense;
}
