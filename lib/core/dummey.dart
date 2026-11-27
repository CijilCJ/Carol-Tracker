 import 'package:flutter/material.dart';

int dummeyText =1000;


 enum MoneyType { donation, expense }

class MoneyEntry {
  final String id;
  final MoneyType type;
  final String title;
  final int amount;
  final DateTime date;
  final String collectedBy;

  MoneyEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.amount,
    required this.date,
    required this.collectedBy,
  });
}



class MoneyProvider extends ChangeNotifier {
  MoneyType _selectedType = MoneyType.donation;
  String _selectedFamily = 'Mathew Thomas · Ward 1, Unit 3';
  int _amount = 500;
  DateTime _selectedDate = DateTime(2026, 12, 18);
  String _collectedBy = 'Group A';

  final List<String> families = [
    'Mathew Thomas · Ward 1, Unit 3',
    'Kuriakose family · Ward 1, Unit 2',
    'Joseph P. George · Ward 2, Unit 1',
  ];

  final List<int> quickAmounts = [100, 200, 500, 1000];
  final List<String> collectors = ['Group A', 'Group B', 'Group C'];

  final List<MoneyEntry> _recentEntries = [
    MoneyEntry(
      id: '1',
      type: MoneyType.donation,
      title: 'Kuriakose family',
      amount: 300,
      date: DateTime(2026, 12, 17),
      collectedBy: 'Group A',
    ),
    MoneyEntry(
      id: '2',
      type: MoneyType.donation,
      title: 'Joseph P. George',
      amount: 1000,
      date: DateTime(2026, 12, 16),
      collectedBy: 'Group A',
    ),
  ];

  MoneyType get selectedType => _selectedType;
  String get selectedFamily => _selectedFamily;
  int get amount => _amount;
  DateTime get selectedDate => _selectedDate;
  String get collectedBy => _collectedBy;
  List<MoneyEntry> get recentEntries => List.unmodifiable(_recentEntries);

  // String get formattedDate => DateFormat('dd MMM yyyy').format(_selectedDate);

  void setType(MoneyType type) {
    if (_selectedType == type) return;
    _selectedType = type;
    notifyListeners();
  }

  void setFamily(String family) {
    _selectedFamily = family;
    notifyListeners();
  }

  void setAmountFromText(String value) {
    final parsed = int.tryParse(value.replaceAll(',', '').trim()) ?? 0;
    _amount = parsed;
    notifyListeners();
  }

  void selectQuickAmount(int value) {
    _amount = value;
    notifyListeners();
  }

  void setDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setCollectedBy(String collector) {
    _collectedBy = collector;
    notifyListeners();
  }

  bool saveEntry() {
    if (_amount <= 0) return false;

    final shortName = _selectedFamily.split('·').first.trim();
    _recentEntries.insert(
      0,
      MoneyEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: _selectedType,
        title: shortName,
        amount: _amount,
        date: _selectedDate,
        collectedBy: _collectedBy,
      ),
    );
    notifyListeners();
    return true;
  }
}