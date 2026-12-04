import 'package:carol_tracker/model/family.dart';
import 'package:carol_tracker/provider/houseprovider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class HousesList extends StatefulWidget {
  final int currentNavIndex;

  const HousesList({
    super.key,
    this.currentNavIndex = 1,
  });

  @override
  State<HousesList> createState() => _HousesListState();
}

class _HousesListState extends State<HousesList> {
  static const Color _bgSurfaceColor = Color(0xFFF3F4F6);
  static const Color _primaryGreen = Color(0xFF1B5E20);

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddFamilySheet(BuildContext context) {
    final provider = context.read<HousesProvider>();
    final headController = TextEditingController();
    final houseNameController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();
    String selectedGroup = provider.allGroups.first;
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 18,
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Add Family',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: headController,
                        decoration: const InputDecoration(
                          labelText: 'ഗൃഹനാഥന്റെ പേര് (Head of family) *',
                          filled: true,
                          fillColor: _bgSurfaceColor,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'ഗൃഹനാഥന്റെ പേര് നൽകുക'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: houseNameController,
                        decoration: const InputDecoration(
                          labelText: 'വീട്ടുപേര് (House name) *',
                          filled: true,
                          fillColor: _bgSurfaceColor,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'വീട്ടുപേര് നൽകുക'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'ഫോൺ നമ്പർ (Phone) *',
                          filled: true,
                          fillColor: _bgSurfaceColor,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'ഫോൺ നമ്പർ നൽകുക'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedGroup,
                        decoration: const InputDecoration(
                          labelText: 'ഗ്രൂപ്പ് (Group 1 - 19) *',
                          filled: true,
                          fillColor: _bgSurfaceColor,
                          border: OutlineInputBorder(),
                        ),
                        items: provider.allGroups
                            .map(
                              (g) => DropdownMenuItem<String>(
                                value: g,
                                child: Text(g),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => selectedGroup = val);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: addressController,
                        decoration: const InputDecoration(
                          labelText: 'അഡ്രസ്സ് (Optional)',
                          filled: true,
                          fillColor: _bgSurfaceColor,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryGreen,
                            foregroundColor: Colors.white,
                            elevation: 0,
                          ),
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            await provider.addFamilyHouse(
                              headOfFamily: headController.text,
                              houseName: houseNameController.text,
                              phone: phoneController.text,
                              groupName: selectedGroup,
                              address: addressController.text,
                            );
                            if (sheetContext.mounted) {
                              Navigator.pop(sheetContext);
                            }
                          },
                          child: const Text(
                            'Save',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openLocationSheet(BuildContext context, FamilyHouse house) {
    final shareSummary =
        '${house.headOfFamily} (${house.houseName}) - ${house.groupName}\nLocation: ${house.locationText}';

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '${house.headOfFamily} · ${house.houseName}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Group: ${house.groupName} · Phone: ${house.phone}',
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _bgSurfaceColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.black12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.location_on_outlined, color: _primaryGreen),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        house.locationText,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: shareSummary),
                        );
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('ലൊക്കേഷൻ വിവരങ്ങൾ കോപ്പി ചെയ്തു'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.share_outlined, size: 18),
                      label: const Text('Share Location'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryGreen,
                        foregroundColor: Colors.white,
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Navigating to ${house.locationText}',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.directions_outlined, size: 18),
                      label: const Text('Go to House'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HousesProvider>(
      builder: (context, housesProv, _) {
        final visibleHouses = housesProv.filteredHouses;
        final scheduledToday = housesProv.activeGroupsForSelectedDate;

        return Scaffold(
          backgroundColor: _bgSurfaceColor,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Heading & Count
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Houses',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            '${housesProv.totalHousesCount} families  ${housesProv.visitedHousesCount} visited',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Colors.black54,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // 2. Search Bar (Head of family, House name, Group)
                      TextField(
                        controller: _searchController,
                        onChanged: housesProv.setSearchQuery,
                        decoration: InputDecoration(
                          hintText: 'Search head name, house name or group',
                          hintStyle: const TextStyle(
                            fontSize: 13,
                            color: Colors.black45,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            size: 20,
                            color: Colors.black54,
                          ),
                          suffixIcon: housesProv.searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    housesProv.setSearchQuery('');
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: Colors.white,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Colors.black12),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(color: Colors.black12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 3. Scrollable Filter Row: All + Group 1 .. Group 19
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: 1 + housesProv.allGroups.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final label =
                          index == 0 ? 'All' : housesProv.allGroups[index - 1];
                      final isSelected = housesProv.selectedFilter == label;
                      final isScheduledToday =
                          label != 'All' && scheduledToday.contains(label);

                      return ChoiceChip(
                        label: Text(
                          isScheduledToday
                              ? '$label (${housesProv.selectedDate})'
                              : label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: _primaryGreen,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: isScheduledToday && !isSelected
                              ? _primaryGreen
                              : Colors.black12,
                        ),
                        onSelected: (_) => housesProv.selectFilter(label),
                      );
                    },
                  ),
                ),

                // Date Active Groups Banner (e.g., Dec 13 -> Group 1, Group 2)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${housesProv.selectedDate} active: ${scheduledToday.join(", ")}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: housesProv.toggleOnlyScheduledToday,
                        child: Text(
                          housesProv.onlyScheduledToday
                              ? 'Show all groups'
                              : 'Today\'s groups only',
                          style: const TextStyle(
                            fontSize: 12,
                            color: _primaryGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 4. Houses List with Visited/Pending status & Location GestureDetector
                Expanded(
                  child: visibleHouses.isEmpty
                      ? const Center(
                          child: Text(
                            'വീടുകൾ ഒന്നും കണ്ടെത്താനായില്ല',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: Colors.black54,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 84),
                          itemCount: visibleHouses.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final house = visibleHouses[index];
                            final statusText = house.isVisited
                                ? (house.visitedDateLabel ?? 'Visited')
                                : 'Pending';

                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.black12),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => housesProv
                                          .toggleVisitedStatus(house.id),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Title with Head name + Visited / Pending status
                                          Text(
                                            '${house.headOfFamily} · $statusText',
                                            style: TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w700,
                                              color: house.isVisited
                                                  ? _primaryGreen
                                                  : Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${house.houseName} · ${house.groupName}',
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              color: Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            house.phone,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  // GestureDetector on Location button to view / share location
                                  GestureDetector(
                                    onTap: () =>
                                        _openLocationSheet(context, house),
                                    behavior: HitTestBehavior.opaque,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _bgSurfaceColor,
                                        borderRadius: BorderRadius.circular(8),
                                        border:
                                            Border.all(color: Colors.black12),
                                      ),
                                      child: const Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.location_on_outlined,
                                            size: 18,
                                            color: _primaryGreen,
                                          ),
                                          SizedBox(height: 2),
                                          Text(
                                            'Location',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black87,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),

          // 5. FloatingActionButton (+) to add a new family
          floatingActionButton: FloatingActionButton(
            onPressed: () => _openAddFamilySheet(context),
            backgroundColor: _primaryGreen,
            foregroundColor: Colors.white,
            elevation: 1,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}