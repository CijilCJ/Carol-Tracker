import 'package:carol_tracker/provider/schedulprovider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  static const Color _bgColor = Color(0xFFF3F4F6);
  static const Color _greenPrimary = Color(0xFF1B5E20);

  Future<void> _pickCustomDate(
    BuildContext context,
    ScheduleProvider provider,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      await provider.addCustomDate(picked);
    }
  }

  void _openManualScheduleForm(
    BuildContext context,
    ScheduleProvider provider,
  ) {
    String selectedGroup = provider.groups.first;
    String selectedDate = provider.selectedDateId;
    final wardController = TextEditingController();
    final routeController = TextEditingController();
    final leaderController = TextEditingController();
    final singersController = TextEditingController(text: '8');
    final housesCountController = TextEditingController(text: '15');
    final housesNamesController = TextEditingController();
    final timeController = TextEditingController(text: '6:30 PM start');
    final unitsController = TextEditingController(text: 'Units 1-3');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Manual Carol Schedule',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Date & Group selectors
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedDate,
                              decoration: const InputDecoration(
                                labelText: 'Date',
                                filled: true,
                                fillColor: _bgColor,
                                border: OutlineInputBorder(),
                              ),
                              items: provider.days
                                  .map(
                                    (d) => DropdownMenuItem(
                                      value: d.id,
                                      child: Text(
                                        '${d.dayShort}, ${d.dayNumber} (${d.id})',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() => selectedDate = val);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedGroup,
                              decoration: const InputDecoration(
                                labelText: 'Group (1-19)',
                                filled: true,
                                fillColor: _bgColor,
                                border: OutlineInputBorder(),
                              ),
                              items: provider.groups
                                  .map(
                                    (g) => DropdownMenuItem(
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
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: wardController,
                        decoration: const InputDecoration(
                          labelText: 'Ward / Area',
                          filled: true,
                          fillColor: _bgColor,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Ward / Area നൽകുക'
                            : null,
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: routeController,
                        decoration: const InputDecoration(
                          labelText: 'Route Details (e.g. Church Junction → East Lane)',
                          filled: true,
                          fillColor: _bgColor,
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Route വിവരങ്ങൾ നൽകുക'
                            : null,
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: leaderController,
                        decoration: const InputDecoration(
                          labelText: 'Group Leader',
                          filled: true,
                          fillColor: _bgColor,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: housesCountController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Total Houses',
                                filled: true,
                                fillColor: _bgColor,
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: singersController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Singers Count',
                                filled: true,
                                fillColor: _bgColor,
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: timeController,
                              decoration: const InputDecoration(
                                labelText: 'Start Time',
                                filled: true,
                                fillColor: _bgColor,
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: unitsController,
                              decoration: const InputDecoration(
                                labelText: 'Units',
                                filled: true,
                                fillColor: _bgColor,
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      TextFormField(
                        controller: housesNamesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Scheduled Houses (comma separated)',
                          hintText: 'e.g. Kuriakose Villa, Mannel House, Puthenpurayil',
                          filled: true,
                          fillColor: _bgColor,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),

                      SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _greenPrimary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                          ),
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;

                            final houseNames = housesNamesController.text
                                .split(',')
                                .map((e) => e.trim())
                                .where((e) => e.isNotEmpty)
                                .toList();

                            final parsedTotal =
                                int.tryParse(housesCountController.text.trim()) ??
                                    houseNames.length;
                            final parsedSingers =
                                int.tryParse(singersController.text.trim()) ?? 0;

                            final ok = await provider.createManualSchedule(
                              scheduleDate: selectedDate,
                              groupName: selectedGroup,
                              wardLabel: wardController.text,
                              routeInfo: routeController.text,
                              leaderName: leaderController.text,
                              singersCount: parsedSingers,
                              totalHouses: parsedTotal,
                              startTime: timeController.text,
                              unitsLabel: unitsController.text,
                              scheduledHouses: houseNames,
                            );

                            if (sheetContext.mounted && ok) {
                              Navigator.pop(sheetContext);
                            }
                          },
                          child: const Text(
                            'Save to Supabase',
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

  @override
  Widget build(BuildContext context) {
    return Consumer<ScheduleProvider>(
      builder: (context, prov, _) {
        final items = prov.schedulesForSelectedDay;

        return Scaffold(
          backgroundColor: _bgColor,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header + Add Date & Add Schedule buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Schedule',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              'Live days · Manual group & route plan',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Add Date',
                        onPressed: () => _pickCustomDate(context, prov),
                        icon: const Icon(Icons.calendar_month_outlined),
                        color: _greenPrimary,
                      ),
                      const SizedBox(width: 4),
                      ElevatedButton.icon(
                        onPressed: () => _openManualScheduleForm(context, prov),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _greenPrimary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(Icons.add, size: 17),
                        label: const Text(
                          'Add',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),

                // Live Days horizontal strip
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: prov.days.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final day = prov.days[index];
                      final isSelected = day.id == prov.selectedDateId;

                      return GestureDetector(
                        onTap: () => prov.selectDay(day.id),
                        child: Container(
                          width: 62,
                          decoration: BoxDecoration(
                            color: isSelected ? _greenPrimary : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: day.isToday && !isSelected
                                  ? _greenPrimary
                                  : Colors.black12,
                              width: day.isToday ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                day.dayShort,
                                style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      isSelected ? Colors.white70 : Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                day.dayNumber,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      isSelected ? Colors.white : Colors.black87,
                                ),
                              ),
                              if (day.isToday)
                                Container(
                                  margin: const EdgeInsets.only(top: 3),
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color:
                                        isSelected ? Colors.white : _greenPrimary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Selected Day Summary
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            prov.selectedDay.fullDateLabel,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${items.length} groups · ${prov.totalHousesForSelectedDay} houses',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      if (prov.isLoading)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _greenPrimary,
                          ),
                        ),
                    ],
                  ),
                ),

                if (prov.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Text(
                      prov.errorMessage!,
                      style: const TextStyle(fontSize: 12, color: Colors.red),
                    ),
                  ),

                // Schedules ListView
                Expanded(
                  child: items.isEmpty
                      ? const Center(
                          child: Text(
                            'ഈ ദിവസം ഷെഡ്യൂളുകളൊന്നും ചേർത്തിട്ടില്ല. "Add" ക്ലിക്ക് ചെയ്ത് ചേർക്കാം.',
                            style: TextStyle(fontSize: 13, color: Colors.black54),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.black12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${item.groupName} · ${item.wardLabel}',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      Text(
                                        '${item.doneHouses}/${item.totalHouses} done',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: _greenPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Route: ${item.routeInfo}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  if (item.leaderName.isNotEmpty ||
                                      item.singersCount > 0) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      'Leader: ${item.leaderName} · ${item.singersCount} singers',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: item.progressRatio,
                                      minHeight: 6,
                                      backgroundColor: Colors.black12,
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        _greenPrimary,
                                      ),
                                    ),
                                  ),
                                  if (item.scheduledHouses.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      'Houses: ${item.scheduledHouses.join(", ")}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${item.startTime} · ${item.unitsLabel}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            visualDensity: VisualDensity.compact,
                                            onPressed: () => prov.updateDoneHouses(
                                              item,
                                              item.doneHouses - 1,
                                            ),
                                            icon: const Icon(
                                              Icons.remove_circle_outline,
                                              size: 18,
                                            ),
                                          ),
                                          IconButton(
                                            visualDensity: VisualDensity.compact,
                                            onPressed: () => prov.updateDoneHouses(
                                              item,
                                              item.doneHouses + 1,
                                            ),
                                            icon: const Icon(
                                              Icons.add_circle_outline,
                                              size: 18,
                                              color: _greenPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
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
        );
      },
    );
  }
}