import 'package:carol_tracker/model/schedul.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ScheduleProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  final List<String> groups = List.generate(
    19,
    (index) => 'Group ${index + 1}',
  );

  bool _isLoading = false;
  String? _errorMessage;
  late String _selectedDateId;
  late List<ScheduleDayItem> _days;
  List<CarolScheduleEntry> _schedules = [];

  ScheduleProvider() {
    final now = DateTime.now();
    final todayId = _formatDateId(now);
    _selectedDateId = todayId;

    // ഇന്നത്തെ ദിവസം മുതൽ 14 ദിവസത്തെ ലൈവ് ഡേയ്സ് ലിസ്റ്റ്
    _days = List.generate(14, (index) {
      final dt = DateTime(now.year, now.month, now.day + index);
      return _buildDayItem(dt, isToday: index == 0);
    });

    fetchSchedulesForDate(todayId);
  }

  String _formatDateId(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  ScheduleDayItem _buildDayItem(DateTime dt, {bool isToday = false}) {
    final dayShort = _weekdays[dt.weekday - 1];
    final monthShort = _months[dt.month - 1];
    return ScheduleDayItem(
      id: _formatDateId(dt),
      dayShort: dayShort,
      dayNumber: dt.day.toString(),
      fullDateLabel: '$dayShort, ${dt.day} $monthShort ${dt.year}',
      isToday: isToday,
    );
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedDateId => _selectedDateId;
  List<ScheduleDayItem> get days => List.unmodifiable(_days);

  ScheduleDayItem get selectedDay => _days.firstWhere(
        (d) => d.id == _selectedDateId,
        orElse: () => _days.first,
      );

  List<CarolScheduleEntry> get schedulesForSelectedDay =>
      _schedules.where((s) => s.scheduleDate == _selectedDateId).toList();

  List<CarolScheduleEntry> get todaySchedules {
    final todayId = _formatDateId(DateTime.now());
    return _schedules.where((s) => s.scheduleDate == todayId).toList();
  }

  int get totalHousesForSelectedDay => schedulesForSelectedDay.fold(
        0,
        (sum, item) => sum + item.totalHouses,
      );

  int get totalHousesToday => todaySchedules.fold(
        0,
        (sum, item) => sum + item.totalHouses,
      );

  int get doneHousesToday => todaySchedules.fold(
        0,
        (sum, item) => sum + item.doneHouses,
      );

  Future<void> selectDay(String dateId) async {
    _selectedDateId = dateId;
    notifyListeners();
    await fetchSchedulesForDate(dateId);
  }

  /// പുതിയ ദിവസം മാനുവലായി ലിസ്റ്റിലേക്ക് ചേർക്കാൻ
  Future<void> addCustomDate(DateTime pickedDate) async {
    final id = _formatDateId(pickedDate);
    final exists = _days.any((d) => d.id == id);
    if (!exists) {
      final now = DateTime.now();
      final isToday = _formatDateId(now) == id;
      _days = [..._days, _buildDayItem(pickedDate, isToday: isToday)]
        ..sort((a, b) => a.id.compareTo(b.id));
    }
    _selectedDateId = id;
    notifyListeners();
    await fetchSchedulesForDate(id);
  }

  Future<void> fetchSchedulesForDate(String dateId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rows = await _supabase
          .from('schedules')
          .select()
          .eq('schedule_date', dateId)
          .order('created_at', ascending: true);

      final fetched = (rows as List)
          .map((row) => CarolScheduleEntry.fromMap(
                Map<String, dynamic>.from(row as Map),
              ))
          .toList();

      _schedules = [
        ..._schedules.where((s) => s.scheduleDate != dateId),
        ...fetched,
      ];
    } catch (e) {
      _errorMessage = 'Supabase-ൽ നിന്ന് ഷെഡ്യൂൾ ലോഡ് ചെയ്യാൻ സാധിച്ചില്ല: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// മാനുവൽ ഷെഡ്യൂൾ ഫോമിൽ നിന്ന് ഡാറ്റ Supabase-ലേക്ക് സ്റ്റോർ ചെയ്യാൻ
  Future<bool> createManualSchedule({
    required String scheduleDate,
    required String groupName,
    required String wardLabel,
    required String routeInfo,
    required String leaderName,
    required int singersCount,
    required int totalHouses,
    required String startTime,
    required String unitsLabel,
    required List<String> scheduledHouses,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cleanHouses =
          scheduledHouses.map((h) => h.trim()).where((h) => h.isNotEmpty).toList();
      final effectiveTotalHouses =
          totalHouses > 0 ? totalHouses : cleanHouses.length;

      final payload = {
        'schedule_date': scheduleDate,
        'group_name': groupName.trim(),
        'ward_label': wardLabel.trim(),
        'route_info': routeInfo.trim(),
        'leader_name': leaderName.trim(),
        'singers_count': singersCount,
        'done_houses': 0,
        'total_houses': effectiveTotalHouses,
        'start_time': startTime.trim(),
        'units_label': unitsLabel.trim(),
        'scheduled_houses': cleanHouses,
      };

      final inserted = await _supabase
          .from('schedules')
          .insert(payload)
          .select()
          .single();

      final created = CarolScheduleEntry.fromMap(
        Map<String, dynamic>.from(inserted),
      );

      _schedules = [..._schedules, created];
      _selectedDateId = scheduleDate;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'ഷെഡ്യൂൾ Supabase-ലേക്ക് സേവ് ചെയ്യാൻ സാധിച്ചില്ല: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> updateDoneHouses(CarolScheduleEntry entry, int nextDone) async {
    final clampedDone = nextDone.clamp(0, entry.totalHouses);
    try {
      await _supabase
          .from('schedules')
          .update({'done_houses': clampedDone})
          .eq('id', entry.id);

      _schedules = _schedules.map((s) {
        if (s.id != entry.id) return s;
        return CarolScheduleEntry(
          id: s.id,
          scheduleDate: s.scheduleDate,
          groupName: s.groupName,
          wardLabel: s.wardLabel,
          routeInfo: s.routeInfo,
          leaderName: s.leaderName,
          singersCount: s.singersCount,
          doneHouses: clampedDone,
          totalHouses: s.totalHouses,
          startTime: s.startTime,
          unitsLabel: s.unitsLabel,
          scheduledHouses: s.scheduledHouses,
        );
      }).toList();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'പ്രോഗ്രസ് അപ്ഡേറ്റ് ചെയ്യാൻ സാധിച്ചില്ല: $e';
      notifyListeners();
    }
  }
}