class ScheduleDayItem {
  final String id; // YYYY-MM-DD
  final String dayShort; // Sun, Mon...
  final String dayNumber; // 13, 14...
  final String fullDateLabel; // Sun, 13 Dec 2026
  final bool isToday;

  const ScheduleDayItem({
    required this.id,
    required this.dayShort,
    required this.dayNumber,
    required this.fullDateLabel,
    this.isToday = false,
  });
}

class CarolScheduleEntry {
  final String id;
  final String scheduleDate; // YYYY-MM-DD
  final String groupName; // Group 1 .. Group 19
  final String wardLabel; // Ward / Area
  final String routeInfo; // Route details
  final String leaderName;
  final int singersCount;
  final int doneHouses;
  final int totalHouses;
  final String startTime;
  final String unitsLabel;
  final List<String> scheduledHouses;

  const CarolScheduleEntry({
    required this.id,
    required this.scheduleDate,
    required this.groupName,
    required this.wardLabel,
    required this.routeInfo,
    required this.leaderName,
    required this.singersCount,
    required this.doneHouses,
    required this.totalHouses,
    required this.startTime,
    required this.unitsLabel,
    this.scheduledHouses = const [],
  });

  double get progressRatio =>
      totalHouses == 0 ? 0.0 : (doneHouses / totalHouses).clamp(0.0, 1.0);

  factory CarolScheduleEntry.fromMap(Map<String, dynamic> map) {
    final rawHouses = map['scheduled_houses'];
    final housesList = rawHouses is List
        ? rawHouses.map((e) => e.toString()).where((s) => s.isNotEmpty).toList()
        : <String>[];

    return CarolScheduleEntry(
      id: map['id'].toString(),
      scheduleDate: (map['schedule_date'] ?? '').toString(),
      groupName: (map['group_name'] ?? 'Group 1').toString(),
      wardLabel: (map['ward_label'] ?? '').toString(),
      routeInfo: (map['route_info'] ?? '').toString(),
      leaderName: (map['leader_name'] ?? '').toString(),
      singersCount: (map['singers_count'] as num?)?.toInt() ?? 0,
      doneHouses: (map['done_houses'] as num?)?.toInt() ?? 0,
      totalHouses: (map['total_houses'] as num?)?.toInt() ?? housesList.length,
      startTime: (map['start_time'] ?? '6:30 PM start').toString(),
      unitsLabel: (map['units_label'] ?? '').toString(),
      scheduledHouses: housesList,
    );
  }
}