import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../utils/categories.dart';
import '../utils/formatters.dart';

/// Écran statistiques : répartition des dépenses par catégorie (camembert)
/// et évolution mensuelle (barres) — wireframe 5.
///
/// [embedded] indique si l'écran est affiché dans l'onglet "Stats" de
/// HomeScreen (sans son propre AppBar) ou en tant qu'écran autonome.
class StatsScreen extends StatefulWidget {
  final bool embedded;

  const StatsScreen({super.key, this.embedded = false});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

enum _Periode { semaine, mois, annee }

class _StatsScreenState extends State<StatsScreen> {
  final _db = DatabaseHelper.instance;

  _Periode _periode = _Periode.mois;
  Map<String, double> _parCategorie = {};
  List<MapEntry<String, double>> _parMois = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    DateTime? depuis;
    final now = DateTime.now();
    switch (_periode) {
      case _Periode.semaine:
        depuis = now.subtract(const Duration(days: 7));
        break;
      case _Periode.mois:
        depuis = DateTime(now.year, now.month, 1);
        break;
      case _Periode.annee:
        depuis = DateTime(now.year, 1, 1);
        break;
    }

    final parCategorie = await _db.getDepensesParCategorie(depuis: depuis);
    final parMois = await _db.getDepensesParMois(6);

    if (!mounted) return;
    setState(() {
      _parCategorie = parCategorie;
      _parMois = parMois;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = _isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadData,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildPeriodSelector(),
                const SizedBox(height: 20),
                _buildCategoryChart(),
                const SizedBox(height: 28),
                _buildMonthlyChart(),
                const SizedBox(height: 40),
              ],
            ),
          );

    if (widget.embedded) {
      return Container(color: const Color(0xFFF8F9FA), child: body);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Statistiques'),
        backgroundColor: const Color(0xFF1A56DB),
        foregroundColor: Colors.white,
      ),
      body: body,
    );
  }

  Widget _buildPeriodSelector() {
    return SegmentedButton<_Periode>(
      segments: const [
        ButtonSegment(value: _Periode.semaine, label: Text('Semaine')),
        ButtonSegment(value: _Periode.mois, label: Text('Mois')),
        ButtonSegment(value: _Periode.annee, label: Text('Année')),
      ],
      selected: {_periode},
      onSelectionChanged: (selection) {
        setState(() => _periode = selection.first);
        _loadData();
      },
    );
  }

  Widget _buildCategoryChart() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dépenses par catégorie', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 16),
          if (_parCategorie.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Text('Aucune dépense sur cette période', style: TextStyle(color: Colors.grey.shade500)),
              ),
            )
          else ...[
            SizedBox(
              height: 180,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 36,
                  sections: _buildPieSections(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              children: _parCategorie.keys.map((cat) {
                final info = findCategoryInfo(cat);
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: info.couleur, shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    Text(cat, style: const TextStyle(fontSize: 11.5)),
                  ],
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections() {
    final total = _parCategorie.values.fold<double>(0, (a, b) => a + b);
    return _parCategorie.entries.map((entry) {
      final info = findCategoryInfo(entry.key);
      final pct = total > 0 ? (entry.value / total * 100) : 0;
      return PieChartSectionData(
        value: entry.value,
        color: info.couleur,
        title: '${pct.round()}%',
        radius: 54,
        titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();
  }

  Widget _buildMonthlyChart() {
    final maxY = _parMois.isEmpty
        ? 100.0
        : (_parMois.map((e) => e.value).reduce((a, b) => a > b ? a : b) * 1.2).clamp(100.0, double.infinity);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Évolution des dépenses (6 derniers mois)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= _parMois.length) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(_parMois[i].key, style: const TextStyle(fontSize: 10)),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(_parMois.length, (i) {
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: _parMois[i].value,
                        color: const Color(0xFF1A56DB),
                        width: 18,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (_parMois.isNotEmpty)
            Text(
              'Total sur la période : ${formatMontant(_parMois.fold<double>(0, (a, b) => a + b.value))}',
              style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
            ),
        ],
      ),
    );
  }
}
