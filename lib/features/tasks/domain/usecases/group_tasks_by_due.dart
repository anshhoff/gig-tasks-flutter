import '../task.dart';

enum DueSection {
  earlier('Earlier'),
  today('Today'),
  tomorrow('Tomorrow'),
  thisWeek('This week'),
  later('Later');

  const DueSection(this.label);
  final String label;
}

DueSection sectionFor(DateTime due, DateTime now) {
  // UTC dates so the day difference is never thrown off by daylight saving.
  final days = DateTime.utc(
    due.year,
    due.month,
    due.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  if (days < 0) return DueSection.earlier;
  if (days == 0) return DueSection.today;
  if (days == 1) return DueSection.tomorrow;
  if (days <= 6) return DueSection.thisWeek;
  return DueSection.later;
}

/// [sorted] must already be in due-date order; order is preserved.
Map<DueSection, List<Task>> groupTasksByDue(List<Task> sorted, DateTime now) {
  final groups = <DueSection, List<Task>>{};
  for (final section in DueSection.values) {
    final inSection = sorted
        .where((t) => sectionFor(t.dueDate, now) == section)
        .toList();
    if (inSection.isNotEmpty) groups[section] = inSection;
  }
  return groups;
}
