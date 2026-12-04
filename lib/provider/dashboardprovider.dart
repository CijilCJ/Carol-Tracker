// import 'package:carol_tracker/model/areacollection.dart';
// import 'package:flutter/material.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';

// class DashboardProvider extends ChangeNotifier {
//   final SupabaseClient _supabase = Supabase.instance.client;

//   bool _isLoading = false;
//   String? _errorMessage;

//   String _dateRoleText = 'Fri, 18 Dec 2026. Admin';
//   double _totalCollected = 48250;
//   double _expenses = 6400;
//   int _housesVisited = 212;
//   int _totalHouses = 500;
//   int _groupsOutTonight = 6;
//   int _selectedNavIndex = 0; // 0: Home, 1: Houses, 2: Schedule, 3: Money

//   List<AreaCollection> _areaCollections = const [
//     AreaCollection(label: 'Ward 1', groupName: 'Group A', amount: 14200),
//     AreaCollection(label: 'Ward 2', groupName: 'Group B', amount: 11300),
//     AreaCollection(label: 'Ward 3', groupName: 'Group C', amount: 9550),
//     AreaCollection(label: 'Ward 4', groupName: 'Group D', amount: 7400),
//     AreaCollection(label: 'Ward 5', groupName: 'Group E', amount: 5800),
//   ];

//   bool get isLoading => _isLoading;
//   String? get errorMessage => _errorMessage;
//   String get dateRoleText => _dateRoleText;
//   double get totalCollected => _totalCollected;
//   double get expenses => _expenses;
//   double get balance => _totalCollected - _expenses;
//   int get housesVisited => _housesVisited;
//   int get totalHouses => _totalHouses;
//   int get remainingHouses =>
//       (_totalHouses - _housesVisited).clamp(0, _totalHouses);
//   int get groupsOutTonight => _groupsOutTonight;
//   int get selectedNavIndex => _selectedNavIndex;
//   List<AreaCollection> get areaCollections =>
//       List.unmodifiable(_areaCollections);

//   double get maxAreaAmount {
//     if (_areaCollections.isEmpty) return 1;
//     return _areaCollections
//         .map((e) => e.amount)
//         .reduce((a, b) => a > b ? a : b);
//   }

//   AreaCollection? get topPerformingArea {
//     if (_areaCollections.isEmpty) return null;
//     return _areaCollections
//         .reduce((curr, next) => next.amount > curr.amount ? next : curr);
//   }

//   void setNavIndex(int index) {
//     _selectedNavIndex = index;
//     notifyListeners();
//   }

//   /// Money മാനേജ്മെന്റിൽ നിന്നും പുതിയ Donation / Collection ചേർക്കുമ്പോൾ വിളിക്കുക
//   Future<void> addCollection({
//     required double amount,
//     required String wardLabel,
//     String? groupName,
//     bool incrementVisitedHouse = false,
//     bool syncWithSupabase = false,
//   }) async {
//     if (amount <= 0) return;

//     _totalCollected += amount;
//     if (incrementVisitedHouse && _housesVisited < _totalHouses) {
//       _housesVisited += 1;
//     }

//     final index = _areaCollections.indexWhere(
//       (item) => item.label.toLowerCase() == wardLabel.trim().toLowerCase(),
//     );

//     final updatedList = List<AreaCollection>.from(_areaCollections);
//     if (index != -1) {
//       final current = updatedList[index];
//       updatedList[index] = current.copyWith(
//         amount: current.amount + amount,
//         groupName: groupName ?? current.groupName,
//       );
//     } else {
//       updatedList.add(
//         AreaCollection(
//           label: wardLabel.trim(),
//           groupName: groupName?.trim().isNotEmpty == true
//               ? groupName!.trim()
//               : 'Group',
//           amount: amount,
//         ),
//       );
//     }

//     _areaCollections = updatedList;
//     notifyListeners();

//     if (syncWithSupabase) {
//       try {
//         await _supabase.from('donations').insert({
//           'amount': amount,
//           'ward': wardLabel.trim(),
//           'group_name': groupName,
//           'created_at': DateTime.now().toIso8601String(),
//         });
//       } catch (e) {
//         _errorMessage = 'Supabase-ലേക്ക് സിങ്ക് ചെയ്യാൻ സാധിച്ചില്ല.';
//         notifyListeners();
//       }
//     }
//   }

//   /// Money മാനേജ്മെന്റിൽ നിന്നും Expense ചേർക്കുമ്പോൾ വിളിക്കുക
//   Future<void> addExpense({
//     required double amount,
//     String? note,
//     bool syncWithSupabase = false,
//   }) async {
//     if (amount <= 0) return;

//     _expenses += amount;
//     notifyListeners();

//     if (syncWithSupabase) {
//       try {
//         await _supabase.from('expenses').insert({
//           'amount': amount,
//           'note': note,
//           'created_at': DateTime.now().toIso8601String(),
//         });
//       } catch (e) {
//         _errorMessage = 'Expense Supabase-ലേക്ക് സിങ്ക് ചെയ്യാൻ സാധിച്ചില്ല.';
//         notifyListeners();
//       }
//     }
//   }

//   /// Supabase ടേബിളുകളിൽ നിന്ന് ലൈവ് ഡാറ്റ ലോഡ് ചെയ്യാൻ
//   Future<void> fetchDashboardData() async {
//     _isLoading = true;
//     _errorMessage = null;
//     notifyListeners();

//     try {
//       // ആവശ്യാനുസരണം നിങ്ങളുടെ Supabase ടേബിളുകളിലെ ഡാറ്റ ഇവിടെ fetch ചെയ്യാം
//       // ഉദാഹരണം: final rows = await _supabase.from('donations').select();
//       _dateRoleText = 'Fri, 18 Dec 2026. Admin';
//       _isLoading = false;
//       notifyListeners();
//     } catch (e) {
//       _isLoading = false;
//       _errorMessage = 'ഡാഷ്ബോർഡ് വിവരങ്ങൾ ലോഡ് ചെയ്യാൻ കഴിഞ്ഞില്ല.';
//       notifyListeners();
//     }
//   }
// }





import 'package:carol_tracker/model/areacollection.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  bool _isLoading = false;
  String? _errorMessage;

  String _dateRoleText = 'Fri, 18 Dec 2026. Admin';
  String _avatarInitials = 'AD';
  bool _isAdmin = true;

  double _totalCollected = 48250;
  double _expenses = 6400;
  int _housesVisited = 212;
  int _totalHouses = 500;
  int _groupsOutTonight = 6;
  int _selectedNavIndex = 0; // 0: Home, 1: Houses, 2: Schedule, 3: Money

  List<AreaCollection> _areaCollections = const [
    AreaCollection(label: 'Ward 1', groupName: 'Group A', amount: 14200),
    AreaCollection(label: 'Ward 2', groupName: 'Group B', amount: 11300),
    AreaCollection(label: 'Ward 3', groupName: 'Group C', amount: 9550),
    AreaCollection(label: 'Ward 4', groupName: 'Group D', amount: 7400),
    AreaCollection(label: 'Ward 5', groupName: 'Group E', amount: 5800),
  ];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get dateRoleText => _dateRoleText;
  String get avatarInitials => _avatarInitials;
  bool get isAdmin => _isAdmin;

  double get totalCollected => _totalCollected;
  double get expenses => _expenses;
  double get balance => _totalCollected - _expenses;
  int get housesVisited => _housesVisited;
  int get totalHouses => _totalHouses;
  int get remainingHouses =>
      (_totalHouses - _housesVisited).clamp(0, _totalHouses);
  double get visitedRatio =>
      _totalHouses == 0 ? 0.0 : (_housesVisited / _totalHouses).clamp(0.0, 1.0);
  int get groupsOutTonight => _groupsOutTonight;
  int get selectedNavIndex => _selectedNavIndex;

  List<AreaCollection> get areaCollections =>
      List.unmodifiable(_areaCollections);

  double get maxAreaAmount {
    if (_areaCollections.isEmpty) return 1;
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

  /// Money മാനേജ്മെന്റിൽ പുതിയ കളക്ഷൻ ചേർക്കുമ്പോൾ ഡാഷ്ബോർഡ് തത്സമയം അപ്ഡേറ്റ് ചെയ്യാൻ
  Future<void> addCollection({
    required double amount,
    required String wardLabel,
    String? groupName,
    bool incrementVisitedHouse = false,
    bool syncWithSupabase = false,
  }) async {
    if (amount <= 0) return;

    _totalCollected += amount;
    if (incrementVisitedHouse && _housesVisited < _totalHouses) {
      _housesVisited += 1;
    }

    final index = _areaCollections.indexWhere(
      (item) => item.label.toLowerCase() == wardLabel.trim().toLowerCase(),
    );

    final updatedList = List<AreaCollection>.from(_areaCollections);
    if (index != -1) {
      final current = updatedList[index];
      updatedList[index] = current.copyWith(
        amount: current.amount + amount,
        groupName: groupName ?? current.groupName,
      );
    } else {
      updatedList.add(
        AreaCollection(
          label: wardLabel.trim(),
          groupName: groupName?.trim().isNotEmpty == true
              ? groupName!.trim()
              : 'Group',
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
          'ward': wardLabel.trim(),
          'group_name': groupName,
          'created_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        _errorMessage = 'Supabase-ലേക്ക് സിങ്ക് ചെയ്യാൻ സാധിച്ചില്ല.';
        notifyListeners();
      }
    }
  }

  /// Expense ചേർക്കുമ്പോൾ ഡാഷ്ബോർഡ് അപ്ഡേറ്റ് ചെയ്യാൻ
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

  /// Supabase-ൽ നിന്ന് യൂസർ റോൾ (Admin ആണോ എന്ന്) & ലൈവ് ഡാറ്റ ചെക്ക് ചെയ്യാൻ
  Future<void> fetchDashboardData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      final role = user?.userMetadata?['role']?.toString();
      _isAdmin = role == null || role.toLowerCase() == 'admin';
      _avatarInitials = _isAdmin ? 'AD' : 'VL';
      _dateRoleText =
          'Fri, 18 Dec 2026. ${_isAdmin ? 'Admin' : 'Volunteer'}';
    } catch (e) {
      _errorMessage = 'വിവരങ്ങൾ ലോഡ് ചെയ്യാൻ സാധിച്ചില്ല.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }}