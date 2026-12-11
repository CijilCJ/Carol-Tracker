import 'package:carol_tracker/model/moneymodel.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef OnHouseVisitedCallback = Future<void> Function({
  required String headOfFamily,
  required String houseName,
  required String groupName,
  required String dateLabel,
});

typedef OnDashboardMoneyCallback = Future<void> Function({
  required MoneyEntryType type,
  required double amount,
  required String groupName,
  required String label,
  required bool markHouseVisited,
});

class MoneyProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  MoneyEntryType _selectedType = MoneyEntryType.donation;
  String _selectedGroup = 'Group 1';
  late String _selectedDate = formatDecemberDate(_initialDecemberDate());
  DateTime _selectedDateTime = _initialDecemberDate();
  bool _isSaving = false;
  String? _errorMessage;

  final List<String> groups = List.generate(
    19,
    (index) => 'Group ${index + 1}',
  );

  static DateTime _initialDecemberDate() {
    final now = DateTime.now();
    return now.month == 12
        ? DateTime(now.year, 12, now.day)
        : DateTime(now.year, 12, 1);
  }

  List<String> get dates {
    final now = DateTime.now();
    final year = now.year;
    final startDay = now.month == 12 ? now.day : 1;
    final list = <String>[];

    for (int day = startDay; day <= 31; day++) {
      list.add(formatDecemberDate(DateTime(year, 12, day)));
    }

    if (!list.contains(_selectedDate)) {
      list.insert(0, _selectedDate);
    }
    return list;
  }

  List<MoneyEntryItem> _entries = [];

  MoneyEntryType get selectedType => _selectedType;
  String get selectedGroup => _selectedGroup;
  String get selectedDate => _selectedDate;
  DateTime get selectedDateTime => _selectedDateTime;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  List<MoneyEntryItem> get allEntries => List.unmodifiable(_entries);
  List<MoneyEntryItem> get recentFourEntries => _entries.take(4).toList();

  double get totalDonations => _entries
      .where((e) => e.type == MoneyEntryType.donation)
      .fold(0.0, (sum, e) => sum + e.amount);

  double get totalExpenses => _entries
      .where((e) => e.type == MoneyEntryType.expense)
      .fold(0.0, (sum, e) => sum + e.amount);

  static String formatDecemberDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    return '$day Dec ${date.year}';
  }

  void selectType(MoneyEntryType type) {
    if (_selectedType == type) return;
    _selectedType = type;
    _errorMessage = null;
    notifyListeners();
  }

  void selectGroup(String group) {
    _selectedGroup = group;
    notifyListeners();
  }

  void selectDate(String date) {
    _selectedDate = date;
    notifyListeners();
  }

  void selectDateTime(DateTime dateTime) {
    if (dateTime.month != 12) return;
    _selectedDateTime = dateTime;
    _selectedDate = formatDecemberDate(dateTime);
    notifyListeners();
  }

  Future<void> pickDecemberDate(BuildContext context) async {
    final year = _selectedDateTime.year;
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(year, 12, 1),
      lastDate: DateTime(year, 12, 31),
    );
    if (picked != null) {
      selectDateTime(picked);
    }
  }

  Future<bool> saveEntry({
    required String headOfFamily,
    required String houseName,
    required double amount,
    String? groupName,
    String? dateLabel,
    bool syncWithSupabase = true,
    OnDashboardMoneyCallback? onDashboardUpdate,
    OnHouseVisitedCallback? onHouseVisited,
  }) async {
    if (amount <= 0) {
      _errorMessage = 'ശരിയായ തുക നൽകുക.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    final finalGroup = (groupName != null && groupName.trim().isNotEmpty)
        ? groupName.trim()
        : _selectedGroup;
    final finalDate = (dateLabel != null && dateLabel.trim().isNotEmpty)
        ? dateLabel.trim()
        : _selectedDate;
    final cleanHead = headOfFamily.trim();
    final cleanHouse = houseName.trim();

    final hasHouseOrFamily = cleanHouse.isNotEmpty || cleanHead.isNotEmpty;
    final shouldMarkVisited =
        _selectedType == MoneyEntryType.donation && hasHouseOrFamily;

    final newItem = MoneyEntryItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: _selectedType,
      headOfFamily: cleanHead,
      houseName: cleanHouse,
      groupName: finalGroup,
      dateLabel: finalDate,
      amount: amount,
    );

    if (syncWithSupabase) {
      try {
        final table =
            _selectedType == MoneyEntryType.donation ? 'donations' : 'expenses';
        await _supabase.from(table).insert({
          'head_of_family': newItem.headOfFamily,
          'house_name': newItem.houseName,
          'group_name': newItem.groupName,
          'entry_date': newItem.dateLabel,
          'amount': newItem.amount,
          'type': newItem.type.name,
          'is_visited': shouldMarkVisited,
        });

        if (shouldMarkVisited) {
          final query = _supabase.from('family').update({
            'is_visited': true,
            'group_name': finalGroup,
            'visited_date_label': finalDate,
          });
          if (cleanHouse.isNotEmpty) {
            await query.eq('house_name', cleanHouse);
          } else {
            await query.eq('head_of_family', cleanHead);
          }
        }
      } catch (e) {
        _errorMessage = 'Supabase-ലേക്ക് ഡാറ്റ സേവ് ചെയ്യാൻ സാധിച്ചില്ല.';
        _isSaving = false;
        notifyListeners();
        return false;
      }
    }

    _entries = [newItem, ..._entries];

    if (onDashboardUpdate != null) {
      await onDashboardUpdate(
        type: _selectedType,
        amount: amount,
        groupName: finalGroup,
        label: cleanHouse.isNotEmpty ? cleanHouse : cleanHead,
        markHouseVisited: shouldMarkVisited,
      );
    }

    if (shouldMarkVisited && onHouseVisited != null) {
      await onHouseVisited(
        headOfFamily: cleanHead,
        houseName: cleanHouse,
        groupName: finalGroup,
        dateLabel: finalDate,
      );
    }

    _isSaving = false;
    notifyListeners();
    return true;
  }
}