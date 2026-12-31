import 'package:material_ui/material_ui.dart';

import '../providers/genie_store.dart';
import '../theme/app_theme.dart';

enum _ReportPeriod { weekly, monthly }

/// Weekly and monthly grocery spending reports with custom bar charts.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, required this.store});

  final GenieStore store;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  _ReportPeriod _period = _ReportPeriod.weekly;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final now = DateTime.now();
        final cutoffDays = _period == _ReportPeriod.weekly ? 7 : 30;
        final relevant = widget.store.recentPurchases.where((p) {
          return now.difference(p.purchasedAt).inDays <= cutoffDays;
        }).toList();

        final total = relevant.fold<double>(0.0, (s, r) => s + r.totalCost);
        final avg = relevant.isEmpty ? 0.0 : total / relevant.length;

        final byCategory = <String, double>{};
        for (final rec in relevant) {
          byCategory[rec.category] =
              (byCategory[rec.category] ?? 0.0) + rec.totalCost;
        }
        final sortedCategories = byCategory.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        final chartBars = _buildBars(relevant, now);
        final maxVal = chartBars.fold<double>(
          1.0,
          (m, e) => e.value > m ? e.value : m,
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Spending Reports')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  SegmentedButton<_ReportPeriod>(
                    segments: const [
                      ButtonSegment(
                        value: _ReportPeriod.weekly,
                        label: Text('Weekly (7d)'),
                      ),
                      ButtonSegment(
                        value: _ReportPeriod.monthly,
                        label: Text('Monthly (30d)'),
                      ),
                    ],
                    selected: {_period},
                    onSelectionChanged: (sel) =>
                        setState(() => _period = sel.first),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Spent',
                                  style: TextStyle(color: colors.onSurfaceVariant),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '\$${total.toStringAsFixed(2)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.deepGreen,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Avg. Purchase',
                                  style: TextStyle(color: colors.onSurfaceVariant),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '\$${avg.toStringAsFixed(2)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.primaryGreen,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _period == _ReportPeriod.weekly
                                ? 'Daily Spending Trend'
                                : 'Weekly Spending Breakdown',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: AppTheme.deepGreen,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 160,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: chartBars.map((bar) {
                                final ratio = (bar.value / maxVal).clamp(0.05, 1.0);
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Text(
                                          bar.value > 0
                                              ? '\$${bar.value.toStringAsFixed(0)}'
                                              : '',
                                          style: const TextStyle(fontSize: 10),
                                        ),
                                        const SizedBox(height: 4),
                                        Flexible(
                                          child: FractionallySizedBox(
                                            heightFactor: bar.value > 0 ? ratio : 0.04,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: bar.value > 0
                                                    ? AppTheme.primaryGreen
                                                    : AppTheme.mintTint,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          bar.key,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: colors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Category Breakdown',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: AppTheme.deepGreen,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (sortedCategories.isEmpty)
                            const Text('No purchases recorded in this period.')
                          else
                            ...sortedCategories.map((entry) {
                              final pct = total > 0 ? entry.value / total : 0.0;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          entry.key,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          '\$${entry.value.toStringAsFixed(2)} (${(pct * 100).toStringAsFixed(0)}%)',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.primaryGreen,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: pct,
                                        minHeight: 8,
                                        backgroundColor: AppTheme.mintTint,
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                          AppTheme.primaryGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<MapEntry<String, double>> _buildBars(
    List<dynamic> relevant,
    DateTime now,
  ) {
    if (_period == _ReportPeriod.weekly) {
      const labels = ['6d', '5d', '4d', '3d', '2d', 'Yest', 'Today'];
      final buckets = List<double>.filled(7, 0.0);
      for (final p in relevant) {
        final daysAgo = DateTime(now.year, now.month, now.day)
            .difference(
              DateTime(p.purchasedAt.year, p.purchasedAt.month, p.purchasedAt.day),
            )
            .inDays;
        if (daysAgo >= 0 && daysAgo < 7) {
          buckets[6 - daysAgo] += p.totalCost as double;
        }
      }
      return List.generate(7, (i) => MapEntry(labels[i], buckets[i]));
    } else {
      final buckets = List<double>.filled(4, 0.0);
      for (final p in relevant) {
        final daysAgo = now.difference(p.purchasedAt as DateTime).inDays;
        final weekIdx = (daysAgo ~/ 7).clamp(0, 3);
        buckets[3 - weekIdx] += p.totalCost as double;
      }
      return List.generate(4, (i) => MapEntry('Wk ${i + 1}', buckets[i]));
    }
  }
}
