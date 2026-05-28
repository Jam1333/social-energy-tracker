import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/blur_card.dart';
import '../../../core/widgets/section_title.dart';
import '../../interactions/data/interaction_repository.dart';
import '../../interactions/domain/interaction.dart';
import '../data/person_repository.dart';
import '../domain/person.dart';

class PeopleScreen extends ConsumerWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final peopleAsync = ref.watch(peopleStreamProvider);
    final interactionsAsync = ref.watch(interactionsStreamProvider);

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
                    'People',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'See who you meet and how they affect your energy.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
        peopleAsync.when(
          data: (people) {
            if (people.isEmpty) {
              return const SliverPadding(
                padding: EdgeInsets.all(18),
                sliver: SliverToBoxAdapter(child: _EmptyPeopleState()),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final person = people[index];
                    final allInteractions = interactionsAsync.value ?? const <Interaction>[];
                    final related = allInteractions.where((i) => i.personId == person.id).toList();
                    final average = related.isEmpty
                        ? 0.0
                        : related.fold<int>(0, (a, b) => a + b.energyDelta) / related.length;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PersonCard(
                        person: person,
                        interactionsCount: related.length,
                        averageEnergy: average,
                        onTap: () => context.push('/person/${person.id}'),
                      ),
                    );
                  },
                  childCount: people.length,
                ),
              ),
            );
          },
          loading: () => const SliverPadding(
            padding: EdgeInsets.all(18),
            sliver: SliverToBoxAdapter(
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (e, _) => SliverPadding(
            padding: const EdgeInsets.all(18),
            sliver: SliverToBoxAdapter(
              child: BlurCard(child: Text('Failed to load people: $e')),
            ),
          ),
        ),
      ],
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.person,
    required this.interactionsCount,
    required this.averageEnergy,
    required this.onTap,
  });

  final Person person;
  final int interactionsCount;
  final double averageEnergy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = averageEnergy > 0
        ? const Color(0xFF22C55E)
        : averageEnergy < 0
            ? const Color(0xFFEF4444)
            : Theme.of(context).colorScheme.primary;

    return BlurCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.9),
                  color.withValues(alpha: 0.45),
                ],
              ),
            ),
            child: const Icon(Icons.person_rounded, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$interactionsCount interactions',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Formatters.oneDecimal.format(averageEnergy),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: color,
                    ),
              ),
              const Text('avg energy'),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyPeopleState extends StatelessWidget {
  const _EmptyPeopleState();

  @override
  Widget build(BuildContext context) {
    return BlurCard(
      child: Column(
        children: [
          Icon(Icons.group_add_rounded, size: 52, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            'No people yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text('Log an interaction and add a person to start seeing patterns.'),
        ],
      ),
    );
  }
}
