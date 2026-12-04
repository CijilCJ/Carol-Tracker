class ScheduleDay {
  final String id; // e.g. '2026-12-18'
  final String dayShort; // e.g. 'Fri'
  final String dayNumber; // e.g. '18'
  final String fullDateLabel; // e.g. 'Friday 18 Dec'
  final bool isCurrentDay;

  const ScheduleDay({
    required this.id,
    required this.dayShort,
    required this.dayNumber,
    required this.fullDateLabel,
    this.isCurrentDay = false,
  });
}

class GroupScheduleItem {
  final String id;
  final String dateId;
  final String groupName; // e.g. 'Group A'
  final String wardLabel; // e.g. 'Ward 1'
  final String leaderName;
  final int singersCount;
  final int doneHouses;
  final int totalHouses;
  final String startTime;
  final String unitsLabel;
  final List<String> scheduledHouseNames;

  const GroupScheduleItem({
    required this.id,
    required this.dateId,
    required this.groupName,
    required this.wardLabel,
    required this.leaderName,
    required this.singersCount,
    required this.doneHouses,
    required this.totalHouses,
    required this.startTime,
    required this.unitsLabel,
    this.scheduledHouseNames = const [],
  });

  double get progressRatio =>
      totalHouses == 0 ? 0.0 : (doneHouses / totalHouses).clamp(0.0, 1.0);
}