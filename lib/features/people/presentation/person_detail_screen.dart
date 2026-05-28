import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/blur_card.dart';
import '../../interactions/data/interaction_repository.dart';
import '../../interactions/domain/interaction.dart';
import '../data/person_repository.dart';
import '../domain/person.dart';

class PersonDetailScreen extends ConsumerWidget {
  const PersonDetailScreen({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personAsync = ref.watch(personStreamProvider(personId));
    final interactionsAsync = ref.watch(interactionsStreamProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Person detail')),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: personAsync.when(
          data: (person) {
            if (person == null) {
              return const Center(child: Text('Person not found'));
            }
            final interactions = interactionsAsync.value
                    ?.where((i) => i.personId == person.id)
                    .toList() ??
                const [];
            final average = interactions.isEmpty
                ? 0.0
                : interactions.fold<int>(0, (a, b) => a + b.energyDelta) / interactions.length;

            return ListView(
              children: [
                BlurCard(
                  radius: 32,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        person.name,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text('${interactions.length} interactions'),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _DetailMetric(
                              label: 'Average energy',
                              value: Formatters.oneDecimal.format(average),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _DetailMetric(
                              label: 'Created',
                              value: Formatters.dayMonth
                                  .format(DateTime.fromMillisecondsSinceEpoch(person.createdAt)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Recent interactions',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                if (interactions.isEmpty)
                  const BlurCard(child: Text('No interactions yet for this person.'))
                else
                  ...interactions.take(10).map(
                        (interaction) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: BlurCard(
                            child: Row(
                              children: [
                                Text(
                                  Formatters.signedEnergy.format(interaction.energyDelta),
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        color: interaction.energyDelta > 0
                                            ? const Color(0xFF22C55E)
                                            : interaction.energyDelta < 0
                                                ? const Color(0xFFEF4444)
                                                : Theme.of(context).colorScheme.primary,
                                      ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(interaction.note ?? interaction.context ?? 'No note'),
                                      const SizedBox(height: 4),
                                      Text(
                                        Formatters.fullDateTime.format(interaction.date),
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Failed to load person: $e')),
        ),
      ),
    );
  }
}

final personStreamProvider = StreamProvider.family<Person?, String>((ref, id) async* {
  final repo = ref.watch(personRepositoryProvider);
  yield await repo.getById(id);
});

class _DetailMetric extends StatelessWidget {
  const _DetailMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70)),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
        ],
      ),
    );
  }
}
