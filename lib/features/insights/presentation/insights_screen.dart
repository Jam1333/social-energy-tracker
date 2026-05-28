import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/blur_card.dart';
import '../../../core/widgets/section_title.dart';
import '../../interactions/data/interaction_repository.dart';
import '../../interactions/domain/interaction.dart';
import '../../people/data/person_repository.dart';
import '../domain/energy_analyzer.dart';

final insightsSummaryProvider = Provider<InsightsSummary>((ref) {
  final interactions = ref.watch(interactionsStreamProvider).value ?? const <Interaction>[];
  final people = ref.watch(peopleStreamProvider).value ?? const [];
  final analyzer = EnergyAnalyzer();

  final thisWeek = analyzer.lastDays(interactions, 7);
  final thisMonth = analyzer.lastDays(interactions, 30);

  final byDay = <int, double>{};
  for (var i = 0; i < 7; i++) {
    final day = DateTime.now().subtract(Duration(days: 6 - i));
    byDay[i] = analyzer.dailyAverage(interactions, day);
  }

  final sortedPeople = people.map((person) {
    final related = interactions.where((i) => i.personId == person.id).toList();
    final avg = related.isEmpty ? 0.0 : related.fold<int>(0, (a, b) => a + b.energyDelta) / related.length;
    return PersonInsight(person.name, avg, related.length);
  }).toList()
    ..sort((a, b) => b.average.compareTo(a.average));

  return InsightsSummary(
    weeklyAverage: analyzer.averageEnergy(thisWeek),
    monthlyAverage: analyzer.averageEnergy(thisMonth),
    dailyAvgs: byDay.values.toList(),
    topPeople: sortedPeople.take(5).toList(),
  );
});

class InsightsSummary {
  const InsightsSummary({
    required this.weeklyAverage,
    required this.monthlyAverage,
    required this.dailyAvgs,
    required this.topPeople,
  });

  final double weeklyAverage;
  final double monthlyAverage;
  final List<double> dailyAvgs;
  final List<PersonInsight> topPeople;
}

class PersonInsight {
  PersonInsight(this.name, this.average, this.count);

  final String name;
  final double average;
  final int count;
}

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(insightsSummaryProvider);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
          sliver: SliverToBoxAdapter(
            child: BlurCard(
              radius: 32,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Insights',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Patterns that help you understand your social energy.'),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: _StatBlock(
                    label: 'Weekly avg',
                    value: summary.weeklyAverage,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatBlock(
                    label: 'Monthly avg',
                    value: summary.monthlyAverage,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
          sliver: SliverToBoxAdapter(
            child: SectionTitle(
              title: 'Weekly trend',
              subtitle: 'Average energy over the last 7 days.',
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverToBoxAdapter(
            child: BlurCard(
              child: SizedBox(
                height: 240,
                child: BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          getTitlesWidget: (value, meta) => Text(value.toInt().toString()),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                            final index = value.toInt().clamp(0, days.length - 1);
                            return Text(days[index]);
                          },
                        ),
                      ),
                    ),
                    minY: -5,
                    maxY: 5,
                    borderData: FlBorderData(show: false),
                    barGroups: [
                      for (var i = 0; i < summary.dailyAvgs.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: summary.dailyAvgs[i],
                              width: 14,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
          sliver: SliverToBoxAdapter(
            child: SectionTitle(
              title: 'Top people',
              subtitle: 'Who lifts you up the most, on average.',
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final person = summary.topPeople[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: BlurCard(
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF8C7BFF), Color(0xFF42D3B3)],
                            ),
                          ),
                          child: const Icon(Icons.emoji_events_rounded, color: Colors.white),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(person.name, style: Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Text('${person.count} interactions'),
                            ],
                          ),
                        ),
                        Text(
                          person.average.toStringAsFixed(1),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              childCount: summary.topPeople.length,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return BlurCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          const SizedBox(height: 10),
          Text(
            value.toStringAsFixed(1),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
        ],
      ),
    );
  }
}
