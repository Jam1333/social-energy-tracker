import '../../interactions/domain/interaction.dart';

class EnergyAnalyzer {
  double averageEnergy(List<Interaction> items) {
    if (items.isEmpty) return 0;
    final sum = items.fold<int>(0, (a, b) => a + b.energyDelta);
    return sum / items.length;
  }

  double energyPerHour(List<Interaction> items) {
    final minutes = items
        .where((i) => i.durationMinutes != null && i.durationMinutes! > 0)
        .fold<int>(0, (a, b) => a + b.durationMinutes!);
    if (minutes == 0) return 0;
    final sum = items.fold<int>(0, (a, b) => a + b.energyDelta);
    return sum / (minutes / 60.0);
  }

  List<Interaction> lastDays(List<Interaction> items, int days) {
    final since = DateTime.now().subtract(Duration(days: days));
    return items.where((i) => i.date.isAfter(since)).toList();
  }

  int positiveCount(List<Interaction> items) =>
      items.where((i) => i.energyDelta > 0).length;

  int negativeCount(List<Interaction> items) =>
      items.where((i) => i.energyDelta < 0).length;

  double dailyAverage(List<Interaction> items, DateTime day) {
    final sameDay = items.where((i) =>
        i.date.year == day.year &&
        i.date.month == day.month &&
        i.date.day == day.day);
    if (sameDay.isEmpty) return 0;
    return sameDay.fold<int>(0, (a, b) => a + b.energyDelta) / sameDay.length;
  }
}
