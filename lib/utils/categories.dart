import 'package:flutter/material.dart';

/// Description d'une catégorie de transaction : nom, icône et couleur associée.
class CategoryInfo {
  final String nom;
  final IconData icone;
  final Color couleur;

  const CategoryInfo(this.nom, this.icone, this.couleur);
}

/// Liste des catégories disponibles pour les dépenses.
const List<CategoryInfo> depenseCategories = [
  CategoryInfo('Alimentation', Icons.restaurant, Color(0xFFEA4335)),
  CategoryInfo('Transport', Icons.directions_bus, Color(0xFFFBBC04)),
  CategoryInfo('Logement', Icons.home, Color(0xFF9334E6)),
  CategoryInfo('Santé', Icons.local_hospital, Color(0xFF34A853)),
  CategoryInfo('Loisirs', Icons.movie, Color(0xFF4285F4)),
  CategoryInfo('Éducation', Icons.school, Color(0xFF00ACC1)),
  CategoryInfo('Autre', Icons.category, Color(0xFF757575)),
];

/// Liste des catégories disponibles pour les revenus.
const List<CategoryInfo> revenuCategories = [
  CategoryInfo('Salaire', Icons.payments, Color(0xFF188038)),
  CategoryInfo('Cadeau', Icons.card_giftcard, Color(0xFF188038)),
  CategoryInfo('Vente', Icons.sell, Color(0xFF188038)),
  CategoryInfo('Autre', Icons.category, Color(0xFF188038)),
];

/// Recherche les informations (icône/couleur) d'une catégorie par son nom,
/// quel que soit le type de transaction. Retourne une catégorie « Autre »
/// par défaut si non trouvée (robustesse en cas de données existantes).
CategoryInfo findCategoryInfo(String nom) {
  final all = [...depenseCategories, ...revenuCategories];
  return all.firstWhere(
    (c) => c.nom == nom,
    orElse: () => const CategoryInfo('Autre', Icons.category, Color(0xFF757575)),
  );
}
