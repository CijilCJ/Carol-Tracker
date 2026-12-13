import 'package:supabase_flutter/supabase_flutter.dart';

class FamilySupabaseService {
  final SupabaseClient _client;
  final String tableName;

  FamilySupabaseService({
    SupabaseClient? client,
    this.tableName = 'family',
  }) : _client = client ?? Supabase.instance.client;

  Future<List> fetchAllFamilies() async {
    final res = await _client
        .from(tableName)
        .select()
        .order('group_name', ascending: true)
        .order('head_of_family', ascending: true);

    final rows = res as List<dynamic>;
    return rows
        .map((item) => Map<String, dynamic>.from(item as Map<dynamic, dynamic>))
        .toList();
  }

  Future addFamily({
    required String headOfFamily,
    required String houseName,
    required String groupName,
    String phone = '',
    String address = 'Pariyaram, Mallappally',
    bool isVisited = false,
    String? visitedDateLabel,
  }) async {
    final inserted = await _client
        .from(tableName)
        .insert({
          'head_of_family': headOfFamily.trim(),
          'house_name': houseName.trim(),
          'group_name': groupName.trim(),
          'phone': phone.trim(),
          'address': address.trim(),
          'is_visited': isVisited,
          if (visitedDateLabel != null) 'visited_date_label': visitedDateLabel,
        })
        .select()
        .single();

    return Map<String, dynamic>.from(inserted as Map<dynamic, dynamic>);
  }

  Future<void> setVisitedStatus({
    required String id,
    required bool isVisited,
    String? visitedDateLabel,
  }) async {
    await _client.from(tableName).update({
      'is_visited': isVisited,
      'visited_date_label': isVisited ? (visitedDateLabel ?? 'Visited') : null,
    }).eq('id', id);
  }

  Future<void> markHouseVisitedByName({
    required String groupName,
    String? houseName,
    String? headOfFamily,
    required String visitedDateLabel,
  }) async {
    final updateData = {
      'is_visited': true,
      'group_name': groupName.trim(),
      'visited_date_label': visitedDateLabel.trim(),
    };

    if (houseName != null && houseName.trim().isNotEmpty) {
      await _client
          .from(tableName)
          .update(updateData)
          .eq('house_name', houseName.trim());
    } else if (headOfFamily != null && headOfFamily.trim().isNotEmpty) {
      await _client
          .from(tableName)
          .update(updateData)
          .eq('head_of_family', headOfFamily.trim());
    }
  }

  Future<void> deleteFamily(String id) async {
    await _client.from(tableName).delete().eq('id', id);
  }
}

class MoneySupabaseService {
  final SupabaseClient _client;
  final String donationsTable;
  final String expensesTable;

  MoneySupabaseService({
    SupabaseClient? client,
    this.donationsTable = 'donations',
    this.expensesTable = 'expenses',
  }) : _client = client ?? Supabase.instance.client;

  Future<List> fetchDonations() async {
    final res = await _client
        .from(donationsTable)
        .select()
        .order('created_at', ascending: false);

    final rows = res as List<dynamic>;
    return rows
        .map((item) => Map<String, dynamic>.from(item as Map<dynamic, dynamic>))
        .toList();
  }

  Future<List> fetchExpenses() async {
    final res = await _client
        .from(expensesTable)
        .select()
        .order('created_at', ascending: false);

    final rows = res as List<dynamic>;
    return rows
        .map((item) => Map<String, dynamic>.from(item as Map<dynamic, dynamic>))
        .toList();
  }

  Future addDonation({
    required String headOfFamily,
    required String houseName,
    required String groupName,
    required String entryDate,
    required double amount,
    bool isVisited = true,
  }) async {
    final inserted = await _client
        .from(donationsTable)
        .insert({
          'head_of_family': headOfFamily.trim(),
          'house_name': houseName.trim(),
          'group_name': groupName.trim(),
          'entry_date': entryDate.trim(),
          'amount': amount,
          'type': 'donation',
          'is_visited': isVisited,
        })
        .select()
        .single();

    return Map<String, dynamic>.from(inserted as Map<dynamic, dynamic>);
  }

  Future addExpense({
    required String titleOrHead,
    String noteOrHouse = '',
    required String groupName,
    required String entryDate,
    required double amount,
  }) async {
    final inserted = await _client
        .from(expensesTable)
        .insert({
          'head_of_family': titleOrHead.trim(),
          'house_name': noteOrHouse.trim(),
          'note': noteOrHouse.trim(),
          'group_name': groupName.trim(),
          'entry_date': entryDate.trim(),
          'amount': amount,
          'type': 'expense',
        })
        .select()
        .single();

    return Map<String, dynamic>.from(inserted as Map<dynamic, dynamic>);
  }
}

class ScheduleSupabaseService {
  final SupabaseClient _client;
  final String tableName;

  ScheduleSupabaseService({
    SupabaseClient? client,
    this.tableName = 'schedules',
  }) : _client = client ?? Supabase.instance.client;

  Future<List> fetchSchedulesByDate(
    String scheduleDate,
  ) async {
    final res = await _client
        .from(tableName)
        .select()
        .eq('schedule_date', scheduleDate)
        .order('created_at', ascending: true);

    final rows = res as List<dynamic>;
    return rows
        .map((item) => Map<String, dynamic>.from(item as Map<dynamic, dynamic>))
        .toList();
  }

  Future createSchedule({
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
    final inserted = await _client
        .from(tableName)
        .insert({
          'schedule_date': scheduleDate.trim(),
          'group_name': groupName.trim(),
          'ward_label': wardLabel.trim(),
          'route_info': routeInfo.trim(),
          'leader_name': leaderName.trim(),
          'singers_count': singersCount,
          'done_houses': 0,
          'total_houses': totalHouses,
          'start_time': startTime.trim(),
          'units_label': unitsLabel.trim(),
          'scheduled_houses': scheduledHouses,
        })
        .select()
        .single();

    return Map<String, dynamic>.from(inserted as Map<dynamic, dynamic>);
  }

  Future<void> updateDoneHouses({
    required String scheduleId,
    required int doneHouses,
  }) async {
    await _client
        .from(tableName)
        .update({'done_houses': doneHouses})
        .eq('id', scheduleId);
  }

  Future<void> deleteSchedule(String scheduleId) async {
    await _client.from(tableName).delete().eq('id', scheduleId);
  }
}

class DashboardSummary {
  final double totalCollected;
  final double totalExpenses;
  final int totalHouses;
  final int visitedHouses;
  final int todayGroupsCount;
  final int todayScheduledHouses;
  final Map<String, double> groupCollections;

  const DashboardSummary({
    required this.totalCollected,
    required this.totalExpenses,
    required this.totalHouses,
    required this.visitedHouses,
    required this.todayGroupsCount,
    required this.todayScheduledHouses,
    required this.groupCollections,
  });

  double get balance => totalCollected - totalExpenses;
  int get remainingHouses => (totalHouses - visitedHouses).clamp(0, totalHouses);
}

class DashboardSupabaseService {
  final SupabaseClient _client;

  DashboardSupabaseService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  Future<DashboardSummary> fetchDashboardSummary({
    required String todayDateId,
  }) async {
    final familiesRes = await _client.from('family').select('id, is_visited');
    final donationsRes =
        await _client.from('donations').select('amount, group_name');
    final expensesRes = await _client.from('expenses').select('amount');
    final schedulesRes = await _client
        .from('schedules')
        .select('total_houses')
        .eq('schedule_date', todayDateId);

    final families = (familiesRes as List<dynamic>)
        .map((item) => Map<String, dynamic>.from(item as Map<dynamic, dynamic>))
        .toList();
    final donations = (donationsRes as List<dynamic>)
        .map((item) => Map<String, dynamic>.from(item as Map<dynamic, dynamic>))
        .toList();
    final expenses = (expensesRes as List<dynamic>)
        .map((item) => Map<String, dynamic>.from(item as Map<dynamic, dynamic>))
        .toList();
    final todaySchedules = (schedulesRes as List<dynamic>)
        .map((item) => Map<String, dynamic>.from(item as Map<dynamic, dynamic>))
        .toList();

    final totalHouses = families.length;
    final visitedHouses =
        families.where((row) => row['is_visited'] == true).length;

    double totalCollected = 0;
    final Map<String, double> groupCollections = {};

    for (final d in donations) {
      final amt = (d['amount'] as num?)?.toDouble() ?? 0.0;
      final grp = (d['group_name'] ?? 'Group').toString();
      totalCollected += amt;
      groupCollections[grp] = (groupCollections[grp] ?? 0.0) + amt;
    }

    double totalExpenses = 0;
    for (final e in expenses) {
      totalExpenses += (e['amount'] as num?)?.toDouble() ?? 0.0;
    }

    int todayScheduledHouses = 0;
    for (final s in todaySchedules) {
      todayScheduledHouses += (s['total_houses'] as num?)?.toInt() ?? 0;
    }

    return DashboardSummary(
      totalCollected: totalCollected,
      totalExpenses: totalExpenses,
      totalHouses: totalHouses,
      visitedHouses: visitedHouses,
      todayGroupsCount: todaySchedules.length,
      todayScheduledHouses: todayScheduledHouses,
      groupCollections: groupCollections,
    );
  }
}

class CarolSupabaseService {
  final FamilySupabaseService families;
  final MoneySupabaseService money;
  final ScheduleSupabaseService schedules;
  final DashboardSupabaseService dashboard;

  CarolSupabaseService({SupabaseClient? client})
      : families = FamilySupabaseService(client: client),
        money = MoneySupabaseService(client: client),
        schedules = ScheduleSupabaseService(client: client),
        dashboard = DashboardSupabaseService(client: client);
}