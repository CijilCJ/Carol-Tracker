import 'package:carol_tracker/model/moneymodel.dart';
import 'package:flutter/material.dart';

class MoneyAddProvider extends ChangeNotifier {
  final List<String> groups = const [
    'Group A',
    'Group B',
    'Group C',
    'Group D',
  ];

  String _selectedGroup = 'Group A';
  DateTime _selectedDate = DateTime.now();

  List<MoneyEntryModel> _entries = [
    MoneyEntryModel(
      id: '1',
      giverName: 'Kuriakose',
      houseName: 'Kuriakose Villa',
      groupName: 'Group A',
      dateText: _formatDate(DateTime.now()),
      amount: 500,
    ),
    MoneyEntryModel(
      id: '2',
      giverName: 'Joseph',
      houseName: 'Puthenpurayil',
      groupName: 'Group B',
      dateText: _formatDate(DateTime.now()),
      amount: 1000,
    ),
    MoneyEntryModel(
      id: '3',
      giverName: 'Mathew',
      houseName: 'Mannel House',
      groupName: 'Group A',
      dateText: _formatDate(DateTime.now()),
      amount: 250,
    ),
    MoneyEntryModel(
      id: '4',
      giverName: 'Thomas',
      houseName: 'Vattakkunnel',
      groupName: 'Group C',
      dateText: _formatDate(DateTime.now()),
      amount: 750,
    ),
  ];

  String get selectedGroup => _selectedGroup;
  DateTime get selectedDate => _selectedDate;
  String get formattedSelectedDate => _formatDate(_selectedDate);

  List<MoneyEntryModel> get allEntries => List.unmodifiable(_entries);

  /// അവസാനം പൈസ കൊടുത്ത 4 പേരുടെ ലിസ്റ്റ്
  List<MoneyEntryModel> get lastFourEntries => _entries.take(4).toList();

  /// ആകെ ലഭിച്ച തുക (മറ്റ് സ്ക്രീനുകളിലും ഉപയോഗിക്കാം)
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
  }) {
    if (giverName.trim().isEmpty || amount <= 0) return;

    final targetDate = date ?? _selectedDate;
    final newEntry = MoneyEntryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      giverName: giverName.trim(),
      houseName: houseName.trim(),
      groupName: groupName ?? _selectedGroup,
      dateText: _formatDate(targetDate),
      amount: amount,
    );

    // ഏറ്റവും പുതിയത് ആദ്യം വരുന്ന രീതിയിൽ ചേർക്കുന്നു
    _entries = [newEntry, ..._entries];
    notifyListeners();
  }

  static String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString();
    return '$d-$m-$y';
  }
}