import 'package:carol_tracker/model/family.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HousesProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  // All 19 groups as requested: Group 1 .. Group 19
  final List<String> allGroups = List.generate(
    19,
    (index) => 'Group ${index + 1}',
  );

  // Day-wise active groups mapping (e.g., Dec 13 -> Group 1 & Group 2)
  final Map<String, List<String>> scheduleByDate = const {
    'Dec 13': ['Group 1', 'Group 2'],
    'Dec 14': ['Group 3', 'Group 4'],
    'Dec 18': ['Group 1', 'Group 2', 'Group 3'],
  };

  String _selectedDate = 'Dec 13';
  String _selectedFilter = 'All'; // 'All' or 'Group 1' .. 'Group 19'
  bool _onlyScheduledToday = false;
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  List<FamilyHouse> _houses = const [
    FamilyHouse(
      id: '1',
      headOfFamily: 'Kuriakose',
      houseName: 'Kuriakose Villa',
      groupName: 'Group 1',
      phone: '9845211100',
      address: 'Ward 1, Unit 3, Near Church Junction',
      isVisited: true,
      visitedDateLabel: 'Visited',
      latitude: 9.3077,
      longitude: 76.6845,
    ),
    FamilyHouse(
      id: '2',
      headOfFamily: 'Mathew Thomas',
      houseName: 'Mannel House',
      groupName: 'Group 1',
      phone: '9411802233',
      address: 'Ward 1, Unit 3, East Lane',
      isVisited: true,
      visitedDateLabel: 'Dec 20',
      latitude: 9.3085,
      longitude: 76.6860,
    ),
    FamilyHouse(
      id: '3',
      headOfFamily: 'Varghese',
      houseName: 'Varghese Bhavan',
      groupName: 'Group 2',
      phone: '8577334455',
      address: 'Ward 2, Unit 1, School Road',
      isVisited: false,
      latitude: 9.3102,
      longitude: 76.6891,
    ),
    FamilyHouse(
      id: '4',
      headOfFamily: 'Joseph P. George',
      houseName: 'Puthenpurayil',
      groupName: 'Group 2',
      phone: '9909627788',
      address: 'Ward 2, Unit 4, Market View',
      isVisited: true,
      visitedDateLabel: 'Visited',
      latitude: 9.3114,
      longitude: 76.6905,
    ),
    FamilyHouse(
      id: '5',
      headOfFamily: 'Abraham',
      houseName: 'Abraham Cottage',
      groupName: 'Group 3',
      phone: '9733548899',
      address: 'Ward 3, Unit 2, Hill Top',
      isVisited: false,
      latitude: 9.3130,
      longitude: 76.6920,
    ),
    FamilyHouse(
      id: '6',
      headOfFamily: 'Philip Samuel',
      houseName: 'Samuel NIVAS',
      groupName: 'Group 19',
      phone: '9066181234',
      address: 'Ward 19, Unit 1, South Corner',
      isVisited: false,
      latitude: 9.3150,
      longitude: 76.6950,
    ),
  ];

  String get selectedDate => _selectedDate;
  String get selectedFilter => _selectedFilter;
  bool get onlyScheduledToday => _onlyScheduledToday;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<String> get activeGroupsForSelectedDate =>
      scheduleByDate[_selectedDate] ?? const ['Group 1', 'Group 2'];

  int get totalHousesCount => _houses.length;
  int get visitedHousesCount => _houses.where((h) => h.isVisited).length;

  List<FamilyHouse> get filteredHouses {
    final q = _searchQuery.trim().toLowerCase();
    final scheduledGroups = activeGroupsForSelectedDate;

    return _houses.where((house) {
      if (_onlyScheduledToday && !scheduledGroups.contains(house.groupName)) {
        return false;
      }

      if (_selectedFilter != 'All' && house.groupName != _selectedFilter) {
        return false;
      }

      if (q.isEmpty) return true;

      return house.headOfFamily.toLowerCase().contains(q) ||
          house.houseName.toLowerCase().contains(q) ||
          house.groupName.toLowerCase().contains(q) ||
          house.phone.toLowerCase().contains(q) ||
          house.address.toLowerCase().contains(q);
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  void setSelectedDate(String dateLabel) {
    _selectedDate = dateLabel;
    notifyListeners();
  }

  void toggleOnlyScheduledToday() {
    _onlyScheduledToday = !_onlyScheduledToday;
    notifyListeners();
  }

  void toggleVisitedStatus(String id) {
    _houses = _houses.map((house) {
      if (house.id != id) return house;
      final nextVisited = !house.isVisited;
      return house.copyWith(
        isVisited: nextVisited,
        visitedDateLabel: nextVisited ? 'Visited' : null,
      );
    }).toList();
    notifyListeners();
  }

  Future<void> addFamilyHouse({
    required String headOfFamily,
    required String houseName,
    required String phone,
    required String groupName,
    String address = '',
    bool syncWithSupabase = false,
  }) async {
    final newHouse = FamilyHouse(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      headOfFamily: headOfFamily.trim(),
      houseName: houseName.trim(),
      phone: phone.trim(),
      groupName: groupName.trim(),
      address: address.trim(),
      isVisited: false,
    );

    _houses = [newHouse, ..._houses];
    notifyListeners();

    if (syncWithSupabase) {
      try {
        await _supabase.from('houses').insert({
          'head_of_family': newHouse.headOfFamily,
          'house_name': newHouse.houseName,
          'phone': newHouse.phone,
          'group_name': newHouse.groupName,
          'address': newHouse.address,
          'is_visited': newHouse.isVisited,
        });
      } catch (e) {
        _errorMessage = 'Supabase-ലേക്ക് സേവ് ചെയ്യാൻ സാധിച്ചില്ല.';
        notifyListeners();
      }
    }
  }

  Future<void> fetchHousesFromSupabase() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // ആവശ്യാനുസരണം Supabase 'houses' ടേബിളിൽ നിന്നും fetch ചെയ്യാം
      // final rows = await _supabase.from('houses').select();
    } catch (e) {
      _errorMessage = 'വീടുകളുടെ ലിസ്റ്റ് ലോഡ് ചെയ്യാൻ സാധിച്ചില്ല.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}