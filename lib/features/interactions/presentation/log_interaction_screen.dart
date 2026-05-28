import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/blur_card.dart';
import '../../people/data/person_repository.dart';
import '../data/interaction_repository.dart';

class LogInteractionScreen extends ConsumerStatefulWidget {
  const LogInteractionScreen({super.key});

  @override
  ConsumerState<LogInteractionScreen> createState() => _LogInteractionScreenState();
}

class _LogInteractionScreenState extends ConsumerState<LogInteractionScreen> {
  final _noteController = TextEditingController();
  final _contextController = TextEditingController();
  final _durationController = TextEditingController();

  DateTime _date = DateTime.now();
  int _energyDelta = 0;
  String? _personId;
  bool _saving = false;

  @override
  void dispose() {
    _noteController.dispose();
    _contextController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(interactionRepositoryProvider).addInteraction(
            personId: _personId,
            date: _date,
            energyDelta: _energyDelta,
            note: _noteController.text,
            durationMinutes: int.tryParse(_durationController.text.trim()),
            context: _contextController.text,
          );
      if (!mounted) return;
      context.pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addNewPerson() async {
    final nameController = TextEditingController();
    final created = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _CreatePersonSheet(controller: nameController);
      },
    );

    if (created != null && mounted) {
      final person = await ref.read(personRepositoryProvider).upsertPerson(name: created);
      setState(() => _personId = person.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final peopleAsync = ref.watch(peopleStreamProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Log interaction'),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: Stack(
        children: [
          const _LogBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BlurCard(
                    radius: 32,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How did it feel?',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 8),
                        const Text('Capture the energy impact in a few quick taps.'),
                        const SizedBox(height: 24),
                        _EnergyPicker(
                          value: _energyDelta,
                          onChanged: (value) => setState(() => _energyDelta = value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  BlurCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Person',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 12),
                        peopleAsync.when(
                          data: (people) {
                            return DropdownButtonFormField<String?>(
                              value: _personId,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                hintText: 'Choose a person (optional)',
                              ),
                              items: [
                                const DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text('No person'),
                                ),
                                ...people.map(
                                  (person) => DropdownMenuItem<String?>(
                                    value: person.id,
                                    child: Text(person.name),
                                  ),
                                ),
                              ],
                              onChanged: (value) => setState(() => _personId = value),
                            );
                          },
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (e, _) => Text('Failed to load people: $e'),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _addNewPerson,
                            icon: const Icon(Icons.person_add_alt_1_rounded),
                            label: const Text('Add new person'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _FieldCard(
                    title: 'Duration (minutes)',
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    hintText: 'Optional',
                    icon: Icons.schedule_rounded,
                  ),
                  const SizedBox(height: 16),
                  _FieldCard(
                    title: 'Context',
                    controller: _contextController,
                    hintText: 'Zoom, office, café, family dinner...',
                    icon: Icons.place_rounded,
                  ),
                  const SizedBox(height: 16),
                  _FieldCard(
                    title: 'Note',
                    controller: _noteController,
                    hintText: 'What stood out?',
                    icon: Icons.edit_note_rounded,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 18),
                  _DatePickerCard(
                    date: _date,
                    onPick: () async {
                      final picked = await showDatePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now().add(const Duration(days: 1)),
                        initialDate: _date,
                      );
                      if (picked != null) setState(() => _date = picked);
                    },
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(_saving ? 'Saving...' : 'Save interaction'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EnergyPicker extends StatelessWidget {
  const _EnergyPicker({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  Color _colorFor(int value) {
    if (value > 0) return const Color(0xFF22C55E);
    if (value < 0) return const Color(0xFFEF4444);
    return const Color(0xFF8C7BFF);
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(value);
    return Column(
      children: [
        Text(
          value.toString(),
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w900,
                color: color,
              ),
        ),
        const SizedBox(height: 8),
        Slider(
          min: -5,
          max: 5,
          divisions: 10,
          value: value.toDouble(),
          label: value.toString(),
          onChanged: (v) => onChanged(v.round()),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text('Draining'),
            Text('Neutral'),
            Text('Energizing'),
          ],
        ),
      ],
    );
  }
}

class _FieldCard extends StatelessWidget {
  const _FieldCard({
    required this.title,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
  });

  final String title;
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return BlurCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(hintText: hintText),
          ),
        ],
      ),
    );
  }
}

class _DatePickerCard extends StatelessWidget {
  const _DatePickerCard({required this.date, required this.onPick});

  final DateTime date;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return BlurCard(
      child: Row(
        children: [
          Icon(Icons.event_rounded, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          TextButton(onPressed: onPick, child: const Text('Change')),
        ],
      ),
    );
  }
}

class _CreatePersonSheet extends StatefulWidget {
  const _CreatePersonSheet({required this.controller});

  final TextEditingController controller;

  @override
  State<_CreatePersonSheet> createState() => _CreatePersonSheetState();
}

class _CreatePersonSheetState extends State<_CreatePersonSheet> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 18,
        right: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 18,
      ),
      child: BlurCard(
        radius: 32,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Add person',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: widget.controller,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Enter name',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      final text = widget.controller.text.trim();
                      if (text.isNotEmpty) Navigator.pop(context, text);
                    },
                    child: const Text('Create'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LogBackground extends StatelessWidget {
  const _LogBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.20),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}
