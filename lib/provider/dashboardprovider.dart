

import 'package:carol_tracker/model/areacollection.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  bool _isLoading = false;
  String? _errorMessage;

  double _totalCollected = 0;
  double _expenses = 0;
  int _housesVisited = 0;
  int _totalHouses = 0;
  int _groupsOutTonight = 0;
  int _selectedNavIndex = 0;

  List<AreaCollection> _areaCollections = const [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get totalCollected => _totalCollected;
  double get expenses => _expenses;
  double get balance => _totalCollected - _expenses;
  int get housesVisited => _housesVisited;
  int get totalHouses => _totalHouses;
  int get remainingHouses =>
      (_totalHouses - _housesVisited).clamp(0, _totalHouses);
  int get groupsOutTonight => _groupsOutTonight;
  int get selectedNavIndex => _selectedNavIndex;
  List<AreaCollection> get areaCollections =>
      List.unmodifiable(_areaCollections);

  double get maxAreaAmount {
    if (_areaCollections.isEmpty) return 0;
    return _areaCollections
        .map((e) => e.amount)
        .reduce((a, b) => a > b ? a : b);
  }
  AreaCollection? get topPerformingArea {
    if (_areaCollections.isEmpty) return null;
    return _areaCollections
        .reduce((curr, next) => next.amount > curr.amount ? next : curr);
  }

  void setNavIndex(int index) {
    _selectedNavIndex = index;
    notifyListeners();
  }

  /// മണി ആഡ് ചെയ്യുമ്പോൾ ഡാഷ്ബോർഡ് തത്സമയം അപ്ഡേറ്റ് ചെയ്യാൻ
  Future<void> addCollection({
    required double amount,
    required String groupName,
    String wardLabel = '',
    bool incrementVisitedHouse = false,
    bool syncWithSupabase = false,
  }) async {
    if (amount <= 0) return;

    _totalCollected += amount;
    if (incrementVisitedHouse) {
      _housesVisited += 1;
    }

    final labelKey = wardLabel.trim().isNotEmpty ? wardLabel.trim() : groupName.trim();
    final index = _areaCollections.indexWhere(
      (item) => item.label.toLowerCase() == labelKey.toLowerCase(),
    );

    final updatedList = List<AreaCollection>.from(_areaCollections);
    if (index != -1) {
      final current = updatedList[index];
      updatedList[index] = current.copyWith(
        amount: current.amount + amount,
        groupName: groupName.trim(),
      );
    } else {
      updatedList.add(
        AreaCollection(
          label: labelKey,
          groupName: groupName.trim(),
          amount: amount,
        ),
      );
    }

    _areaCollections = updatedList;
    notifyListeners();

    if (syncWithSupabase) {
      try {
        await _supabase.from('donations').insert({
          'amount': amount,
          'group_name': groupName.trim(),
          'ward': labelKey,
          'created_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        _errorMessage = 'Supabase-ലേക്ക് സിങ്ക് ചെയ്യാൻ സാധിച്ചില്ല.';
        notifyListeners();
      }
    }
  }

  Future<void> addExpense({
    required double amount,
    String? note,
    bool syncWithSupabase = false,
  }) async {
    if (amount <= 0) return;

    _expenses += amount;
    notifyListeners();

    if (syncWithSupabase) {
      try {
        await _supabase.from('expenses').insert({
          'amount': amount,
          'note': note,
          'created_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        _errorMessage = 'Expense സിങ്ക് ചെയ്യാൻ സാധിച്ചില്ല.';
        notifyListeners();
      }
    }
  }
}