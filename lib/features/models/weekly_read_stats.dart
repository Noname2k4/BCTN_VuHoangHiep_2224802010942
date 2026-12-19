/// All reporting weeks use Vietnam time, independent of the device timezone.
class WeeklyReadStats {
  static const offset = Duration(hours: 7);

  static DateTime weekStart(DateTime instant) {
    final local = instant.toUtc().add(offset);
    return DateTime.utc(
      local.year,
      local.month,
      local.day - local.weekday + 1,
    ).subtract(offset);
  }

  static List<int> dailyCounts(
    Iterable<Map<String, dynamic>> reads,
    Set<String> existingUsers,
    DateTime start,
  ) {
    final end = start.add(const Duration(days: 7));
    final earliest = <(String, String), DateTime>{};
    for (final read in reads) {
      final user = read['userId'];
      final article = read['articleId'];
      final at = read['at'];
      if (user is! String ||
          article is! String ||
          article.isEmpty ||
          !existingUsers.contains(user) ||
          at is! DateTime ||
          at.isBefore(start) ||
          !at.isBefore(end)) {
        continue;
      }
      final key = (user, article);
      if (!earliest.containsKey(key) || at.isBefore(earliest[key]!)) {
        earliest[key] = at;
      }
    }
    final counts = List<int>.filled(7, 0);
    for (final at in earliest.values) {
      counts[at.difference(start).inDays]++;
    }
    return counts;
  }
}
