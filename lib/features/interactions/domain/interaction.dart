class Interaction {
  const Interaction({
    required this.id,
    required this.date,
    required this.energyDelta,
    required this.createdAt,
    this.personId,
    this.personName,
    this.note,
    this.durationMinutes,
    this.context,
  });

  final String id;
  final DateTime date;
  final String? personId;
  final String? personName;
  final int energyDelta;
  final String? note;
  final int createdAt;
  final int? durationMinutes;
  final String? context;

  Interaction copyWith({
    String? id,
    DateTime? date,
    String? personId,
    String? personName,
    int? energyDelta,
    String? note,
    int? createdAt,
    int? durationMinutes,
    String? context,
  }) {
    return Interaction(
      id: id ?? this.id,
      date: date ?? this.date,
      personId: personId ?? this.personId,
      personName: personName ?? this.personName,
      energyDelta: energyDelta ?? this.energyDelta,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      context: context ?? this.context,
    );
  }

  static int clampEnergy(int value) => value.clamp(-5, 5);
}
