import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/blur_card.dart';
import '../../../core/widgets/section_title.dart';
import '../../interactions/data/interaction_repository.dart';
import '../../interactions/domain/interaction.dart';
import '../../people/data/person_repository.dart';
import '../../people/domain/person.dart';
import '../../insights/domain/energy_analyzer.dart';

final energyAnalyzerProvider = Provider((ref) => EnergyAnalyzer());

final dashboardSummaryProvider = Provider<DashboardSummary>((ref) {
  final interactionsAsync = ref.watch(interactionsStreamProvider);
  final peopleAsync = ref.watch(peopleStreamProvider);

  final interactions = interactionsAsync.value ?? const <Interaction>[];
  final people = peopleAsync.value ?? const <Person>[];
  final analyzer = ref.watch(energyAnalyzerProvider);

  final recent = interactions.take(7).toList();
  final avg = analyzer.averageEnergy(recent);
  final positive = analyzer.positiveCount(recent);
  final negative = analyzer.negativeCount(recent);
  final perHour = analyzer.energyPerHour(recent);

  return DashboardSummary(
    totalInteractions: interactions.length,
    peopleCount: people.length,
    recentAverage: avg,
    positiveCount: positive,
    negativeCount: negative,
    energyPerHour: perHour,
    recentInteractions: recent,
  );
});

class DashboardSummary {
  const DashboardSummary({
    required this.totalInteractions,
    required this.peopleCount,
    required this.recentAverage,
    required this.positiveCount,
    required this.negativeCount,
    required this.energyPerHour,
    required this.recentInteractions,
  });

  final int totalInteractions;
  final int peopleCount;
  final double recentAverage;
  final int positiveCount;
  final int negativeCount;
  final double energyPerHour;
  final List<Interaction> recentInteractions;
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardSummaryProvider);
    final interactionsAsync = ref.watch(interactionsStreamProvider);
    final peopleAsync = ref.watch(peopleStreamProvider);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
          sliver: SliverToBoxAdapter(
            child: _HeroHeader(
              totalInteractions: summary.totalInteractions,
              peopleCount: summary.peopleCount,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    title: '7-day avg',
                    value: Formatters.oneDecimal.format(summary.recentAverage),
                    icon: Icons.bolt_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    title: 'Positive',
                    value: '${summary.positiveCount}',
                    icon: Icons.thumb_up_alt_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _MetricCard(
                    title: 'Negative',
                    value: '${summary.negativeCount}',
                    icon: Icons.thumb_down_alt_rounded,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
          sliver: SliverToBoxAdapter(
            child: BlurCard(
              child: Row(
                children: [
                  Expanded(
                    child: _PillStat(
                      label: 'People',
                      value: summary.peopleCount.toString(),
                    ),
                  ),
                  Container(width: 1, height: 44, color: Colors.white.withValues(alpha: 0.08)),
                  Expanded(
                    child: _PillStat(
                      label: 'Energy / hr',
                      value: Formatters.oneDecimal.format(summary.energyPerHour),
                    ),
                  ),
                  Container(width: 1, height: 44, color: Colors.white.withValues(alpha: 0.08)),
                  Expanded(
                    child: _PillStat(
                      label: 'Logs',
                      value: summary.totalInteractions.toString(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
          sliver: SliverToBoxAdapter(
            child: SectionTitle(
              title: 'Recent interactions',
              subtitle: 'A quick look at the latest energy shifts.',
              action: TextButton(
                onPressed: () => context.go('/insights'),
                child: const Text('View insights'),
              ),
            ),
          ),
        ),
        interactionsAsync.when(
          data: (items) {
            if (items.isEmpty) {
              return const SliverPadding(
                padding: EdgeInsets.all(18),
                sliver: SliverToBoxAdapter(child: _EmptyState()),
              );
            }
            final visible = items.take(5).toList();
            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final interaction = visible[index];
                  return Padding(
                    padding: EdgeInsets.fromLTRB(18, 0, 18, index == visible.length - 1 ? 0 : 12),
                    child: _InteractionTile(interaction: interaction),
                  );
                },
                childCount: visible.length,
              ),
            );
          },
          loading: () => const SliverPadding(
            padding: EdgeInsets.all(18),
            sliver: SliverToBoxAdapter(child: _ShimmerCard()),
          ),
          error: (e, _) => SliverPadding(
            padding: const EdgeInsets.all(18),
            sliver: SliverToBoxAdapter(
              child: BlurCard(child: Text('Failed to load: $e')),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 24, 18, 18),
          sliver: SliverToBoxAdapter(
            child: SectionTitle(
              title: 'People spotlight',
              subtitle: 'The people you interact with most often.',
            ),
          ),
        ),
        peopleAsync.when(
          data: (people) {
            if (people.isEmpty) {
              return const SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                sliver: SliverToBoxAdapter(
                  child: _EmptyPeoplePrompt(),
                ),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
              sliver: SliverToBoxAdapter(
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: people.take(6).map((person) {
                    return _PersonChip(
                      name: person.name,
                      onTap: () => context.push('/person/${person.id}'),
                    );
                  }).toList(),
                ),
              ),
            );
          },
          loading: () => const SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverToBoxAdapter(child: SizedBox.shrink()),
          ),
          error: (e, _) => SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverToBoxAdapter(
              child: BlurCard(child: Text('Failed to load people: $e')),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.totalInteractions,
    required this.peopleCount,
  });

  final int totalInteractions;
  final int peopleCount;

  @override
  Widget build(BuildContext context) {
    return BlurCard(
      radius: 32,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                child: const Icon(Icons.waves_rounded, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Social Energy',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    Text(
                      'Track how people affect your energy.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _HeroStat(label: 'Logs', value: '$totalInteractions'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HeroStat(label: 'People', value: '$peopleCount'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withValues(alpha: 0.08),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return BlurCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 14),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _PillStat extends StatelessWidget {
  const _PillStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _InteractionTile extends StatelessWidget {
  const _InteractionTile({required this.interaction});

  final Interaction interaction;

  Color _energyColor(BuildContext context) {
    if (interaction.energyDelta > 0) return const Color(0xFF22C55E);
    if (interaction.energyDelta < 0) return const Color(0xFFEF4444);
    return Theme.of(context).colorScheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    final color = _energyColor(context);
    return BlurCard(
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.9),
                  color.withValues(alpha: 0.45),
                ],
              ),
            ),
            child: Center(
              child: Text(
                Formatters.signedEnergy.format(interaction.energyDelta),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  interaction.personName ?? 'Unassigned',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  interaction.note?.isNotEmpty == true
                      ? interaction.note!
                      : (interaction.context?.isNotEmpty == true ? interaction.context! : 'No note'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  Formatters.fullDateTime.format(interaction.date),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonChip extends StatelessWidget {
  const _PersonChip({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      avatar: const Icon(Icons.person_rounded, size: 18),
      label: Text(name),
      backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0.20),
      side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return BlurCard(
      child: Column(
        children: [
          Icon(Icons.auto_awesome_motion_rounded,
              size: 52, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            'No interactions yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Start by logging your first social interaction.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _EmptyPeoplePrompt extends StatelessWidget {
  const _EmptyPeoplePrompt();

  @override
  Widget build(BuildContext context) {
    return BlurCard(
      child: Column(
        children: [
          Icon(Icons.group_off_rounded,
              size: 52, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            'No people yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add people when you log interactions, then see who energizes or drains you.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard();

  @override
  Widget build(BuildContext context) {
    return const BlurCard(
      child: SizedBox(height: 120, child: Center(child: CircularProgressIndicator())),
    );
  }
}
