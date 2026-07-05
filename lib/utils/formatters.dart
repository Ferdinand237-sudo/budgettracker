import 'package:intl/intl.dart';

final NumberFormat _currencyFormat = NumberFormat('#,##0', 'fr_FR');
final DateFormat _dateFormat = DateFormat('dd/MM/yyyy', 'fr_FR');

/// Formate un montant en FCFA, ex: 15 000 FCFA
String formatMontant(double montant) {
  return '${_currencyFormat.format(montant)} FCFA';
}

/// Formate un montant avec signe (+/-) selon le type de transaction.
String formatMontantSigne(double montant, bool isDepense) {
  final signe = isDepense ? '-' : '+';
  return '$signe${formatMontant(montant)}';
}

/// Formate une date au format jj/mm/aaaa.
String formatDate(DateTime date) {
  return _dateFormat.format(date);
}
