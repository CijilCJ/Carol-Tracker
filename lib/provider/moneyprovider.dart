import 'package:carol_tracker/model/moneymodel.dart';
import 'package:carol_tracker/provider/dashboardprovider.dart';
import 'package:flutter/material.dart';


class MoneyAddProvider extends ChangeNotifier {
  final List<String> groups = List.generate(
    19,
    (index) => 'Group ${index + 1}',
  );

  String _selectedGroup = 'Group 1';
  DateTime _selectedDate = DateTime.now();
  List<MoneyEntryModel> _entries = [];

  String get selectedGroup => _selectedGroup;
  DateTime get selectedDate => _selectedDate;
  String get formattedSelectedDate => _formatDate(_selectedDate);

  List<MoneyEntryModel> get allEntries => List.unmodifiable(_entries);

  /// അവസാനം പൈസ കൊടുത്ത 4 പേരുടെ ലിസ്റ്റ്
  List<MoneyEntryModel> get lastFourEntries => _entries.take(4).toList();

  /// ആകെ ലഭിച്ച തുക (ആഡ് ചെയ്തിട്ടില്ലെങ്കിൽ 0)
  double get totalAmount =>
      _entries.fold(0.0, (sum, item) => sum + item.amount);

  void setGroup(String group) {
    _selectedGroup = group;
    notifyListeners();
  }

  void setDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void addMoneyEntry({
    required String giverName,
    required String houseName,
    required double amount,
    String? groupName,
    DateTime? date,
    DashboardProvider? dashboardProvider,
    bool syncWithSupabase = false,
  }) {
    if (giverName.trim().isEmpty || amount <= 0) return;

    final targetGroup = (groupName != null && groupName.trim().isNotEmpty)
        ? groupName.trim()
        : _selectedGroup;
    final targetDate = date ?? _selectedDate;

    final newEntry = MoneyEntryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      giverName: giverName.trim(),
      houseName: houseName.trim(),
      groupName: targetGroup,
      dateText: _formatDate(targetDate),
      amount: amount,
    );

    _entries = [newEntry, ..._entries];
    notifyListeners();

    // ഹോം / ഡാഷ്ബോർഡ് സ്ക്രീനിലും തത്സമയം അപ്ഡേറ്റ് ചെയ്യാൻ
    dashboardProvider?.addCollection(
      amount: amount,
      groupName: targetGroup,
      wardLabel: targetGroup,
      syncWithSupabase: syncWithSupabase,
    );
  }

  static String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$d-$m-$y';
  }
}