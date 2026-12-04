import 'package:carol_tracker/model/schedul.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ScheduleProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  bool _isLoading = false;
  String? _errorMessage;
  String _selectedDateId = '2026-12-18';

  final List<ScheduleDay> _days = const [
    ScheduleDay(
      id: '2026-12-18',
      dayShort: 'Fri',
      dayNumber: '18',
      fullDateLabel: 'Friday 18 Dec',
      isCurrentDay: true,
    ),
    ScheduleDay(
      id: '2026-12-19',
      dayShort: 'Sat',
      dayNumber: '19',
      fullDateLabel: 'Saturday 19 Dec',
    ),
    ScheduleDay(
      id: '2026-12-20',
      dayShort: 'Sun',
      dayNumber: '20',
      fullDateLabel: 'Sunday 20 Dec',
    ),
    ScheduleDay(
      id: '2026-12-21',
      dayShort: 'Mon',
      dayNumber: '21',
      fullDateLabel: 'Monday 21 Dec',
    ),
    ScheduleDay(
      id: '2026-12-22',
      dayShort: 'Tue',
      dayNumber: '22',
      fullDateLabel: 'Tuesday 22 Dec',
    ),
  ];

  List<GroupScheduleItem> _schedules = const [
    GroupScheduleItem(
      id: 's1',
      dateId: '2026-12-18',
      groupName: 'Group A',
      wardLabel: 'Ward 1',
      leaderName: 'Sample Leader',
      singersCount: 8,
      doneHouses: 6,
      totalHouses: 20,
      startTime: '6:30 PM start',
      unitsLabel: 'Units 1-3',
      scheduledHouseNames: [
        'Kuriakose family',
        'Mathew Thomas',
        'Chacko family',
        'Daniel Itty',
      ],
    ),
    GroupScheduleItem(
      id: 's2',
      dateId: '2026-12-18',
      groupName: 'Group B',
      wardLabel: 'Ward 2',
      leaderName: 'Sample Leader',
      singersCount: 7,
      doneHouses: 11,
      totalHouses: 22,
      startTime: '6:30 PM start',
      unitsLabel: 'Units 1-4',
      scheduledHouseNames: [
        'Varghese family',
        'Joseph P. George',
      ],
    ),
    GroupScheduleItem(
      id: 's3',
      dateId: '2026-12-18',
      groupName: 'Group C',
      wardLabel: 'Ward 3',
      leaderName: 'Sample Leader',
      singersCount: 9,
      doneHouses: 0,
      totalHouses: 18,
      startTime: '7:00 PM start',
      unitsLabel: 'Units 2, 5',
      scheduledHouseNames: [
        'Abraham family',
        'Philip Samuel',
      ],
    ),
    GroupScheduleItem(
      id: 's4',
      dateId: '2026-12-19',
      groupName: 'Group D',
      wardLabel: 'Ward 4',
      leaderName: 'Sample Leader',
      singersCount: 8,
      doneHouses: 0,
      totalHouses: 16,
      startTime: '6:30 PM start',
      unitsLabel: 'Units 1-2',
      scheduledHouseNames: ['Thomas Kutty', 'Geevarghese'],
    ),
  ];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedDateId => _selectedDateId;
  List<ScheduleDay> get days => List.unmodifiable(_days);

  ScheduleDay get selectedDay => _days.firstWhere(
        (d) => d.id == _selectedDateId,
        orElse: () => _days.first,
      );

  List<GroupScheduleItem> get schedulesForSelectedDay =>
      _schedules.where((item) => item.dateId == _selectedDateId).toList();

  int get totalScheduledHousesForSelectedDay => schedulesForSelectedDay.fold(
        0,
        (sum, item) => sum + item.totalHouses,
      );

  void selectDay(String dateId) {
    _selectedDateId = dateId;
    notifyListeners();
  }

  String buildShareText() {
    final day = selectedDay;
    final items = schedulesForSelectedDay;
    if (items.isEmpty) {
      return 'Carol Schedule - ${day.fullDateLabel}: No groups scheduled.';
    }
    final buffer = StringBuffer()
      ..writeln('Carol Schedule - ${day.fullDateLabel}')
      ..writeln('${items.length} groups out · $totalScheduledHousesForSelectedDay houses');
    for (final item in items) {
      buffer.writeln(
        '• ${item.groupName} (${item.wardLabel}) - ${item.startTime}, ${item.unitsLabel} (${item.doneHouses}/${item.totalHouses} done)',
      );
    }
    return buffer.toString().trim();
  }

  /// Supabase 'schedules' ടേബിളിൽ നിന്ന് ലൈവ് ഷെഡ്യൂൾ ഡാറ്റ എടുക്കാൻ
  Future<void> fetchSchedulesFromSupabase() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rows = await _supabase
          .from('schedules')
          .select()
          .eq('schedule_date', _selectedDateId);

      if (rows.isNotEmpty) {
        final fetched = rows.map<GroupScheduleItem>((row) {
          final housesList = (row['scheduled_houses'] as List<dynamic>?)
                  ?.map((e) => e.toString())
                  .toList() ??
              <String>[];
          return GroupScheduleItem(
            id: row['id'].toString(),
            dateId: row['schedule_date']?.toString() ?? _selectedDateId,
            groupName: row['group_name']?.toString() ?? 'Group',
            wardLabel: row['ward_label']?.toString() ?? '',
            leaderName: row['leader_name']?.toString() ?? 'Leader',
            singersCount: (row['singers_count'] as num?)?.toInt() ?? 0,
            doneHouses: (row['done_houses'] as num?)?.toInt() ?? 0,
            totalHouses: (row['total_houses'] as num?)?.toInt() ?? 0,
            startTime: row['start_time']?.toString() ?? '6:30 PM start',
            unitsLabel: row['units_label']?.toString() ?? '',
            scheduledHouseNames: housesList,
          );
        }).toList();

        _schedules = [
          ..._schedules.where((s) => s.dateId != _selectedDateId),
          ...fetched,
        ];
      }
    } catch (e) {
      _errorMessage = 'ഷെഡ്യൂൾ വിവരങ്ങൾ ലോഡ് ചെയ്യാൻ സാധിച്ചില്ല.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// പുതിയ ഗ്രൂപ്പ് ഷെഡ്യൂൾ Supabase-ലേക്കും പ്രൊവൈഡറിലേക്കും ചേർക്കാൻ
  Future<void> addGroupSchedule({
    required String groupName,
    required String wardLabel,
    required String leaderName,
    required int singersCount,
    required int totalHouses,
    required String startTime,
    required String unitsLabel,
    List<String> scheduledHouseNames = const [],
    bool syncWithSupabase = true,
  }) async {
    final newItem = GroupScheduleItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      dateId: _selectedDateId,
      groupName: groupName.trim(),
      wardLabel: wardLabel.trim(),
      leaderName: leaderName.trim(),
      singersCount: singersCount,
      doneHouses: 0,
      totalHouses: totalHouses,
      startTime: startTime.trim(),
      unitsLabel: unitsLabel.trim(),
      scheduledHouseNames: scheduledHouseNames,
    );

    _schedules = [..._schedules, newItem];
    notifyListeners();

    if (syncWithSupabase) {
      try {
        await _supabase.from('schedules').insert({
          'schedule_date': newItem.dateId,
          'group_name': newItem.groupName,
          'ward_label': newItem.wardLabel,
          'leader_name': newItem.leaderName,
          'singers_count': newItem.singersCount,
          'done_houses': newItem.doneHouses,
          'total_houses': newItem.totalHouses,
          'start_time': newItem.startTime,
          'units_label': newItem.unitsLabel,
          'scheduled_houses': newItem.scheduledHouseNames,
        });
      } catch (e) {
        _errorMessage = 'Supabase-ലേക്ക് ഷെഡ്യൂൾ സേവ് ചെയ്യാൻ സാധിച്ചില്ല.';
        notifyListeners();
      }
    }
  }
}