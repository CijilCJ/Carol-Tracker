import 'package:carol_tracker/provider/dashboardprovider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  final ValueChanged<int>? onNavigateTab;

  const HomePage({
    super.key,
    this.onNavigateTab,
  });

  static const Color _greenHeaderColor = Color(0xFF1B5E20);
  static const Color _sharedSurfaceColor = Color(0xFFF3F4F6);

  String _formatNumber(num value) {
    final isWhole = value % 1 == 0;
    final raw = isWhole ? value.toInt().toString() : value.toStringAsFixed(0);
    final chars = raw.split('').reversed.toList();
    final buffer = StringBuffer();
    for (int i = 0; i < chars.length; i++) {
      if (i > 0 && i % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(chars[i]);
    }
    return buffer.toString().split('').reversed.join();
  }

  void _openQuickMoneyDialog(BuildContext context, {required bool isExpense}) {
    final amountController = TextEditingController();
    String selectedWard = 'Ward 1';
    String selectedGroup = 'Group A';

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: _sharedSurfaceColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Colors.black26),
              ),
              title: Text(
                isExpense ? 'Add Expense' : 'Add Collection',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Amount (₹)',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (!isExpense) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedWard,
                      decoration: const InputDecoration(
                        labelText: 'Ward',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Ward 1', child: Text('Ward 1')),
                        DropdownMenuItem(value: 'Ward 2', child: Text('Ward 2')),
                        DropdownMenuItem(value: 'Ward 3', child: Text('Ward 3')),
                        DropdownMenuItem(value: 'Ward 4', child: Text('Ward 4')),
                        DropdownMenuItem(value: 'Ward 5', child: Text('Ward 5')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => selectedWard = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedGroup,
                      decoration: const InputDecoration(
                        labelText: 'Group',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Group A', child: Text('Group A')),
                        DropdownMenuItem(value: 'Group B', child: Text('Group B')),
                        DropdownMenuItem(value: 'Group C', child: Text('Group C')),
                        DropdownMenuItem(value: 'Group D', child: Text('Group D')),
                        DropdownMenuItem(value: 'Group E', child: Text('Group E')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => selectedGroup = val);
                      },
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _sharedSurfaceColor,
                    foregroundColor: Colors.black87,
                    elevation: 0,
                    side: const BorderSide(color: Colors.black26),
                  ),
                  onPressed: () {
                    final parsed = double.tryParse(amountController.text.trim());
                    if (parsed != null && parsed > 0) {
                      final provider = context.read<DashboardProvider>();
                      if (isExpense) {
                        provider.addExpense(amount: parsed);
                      } else {
                        provider.addCollection(
                          amount: parsed,
                          wardLabel: selectedWard,
                          groupName: selectedGroup,
                        );
                      }
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, dash, _) {
        final topArea = dash.topPerformingArea;
        final maxVal = dash.maxAreaAmount;

        return Scaffold(
          backgroundColor: _sharedSurfaceColor,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Top Green Container (bottom-left & bottom-right radius only)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 18,
                    left: 20,
                    right: 20,
                    bottom: 20,
                  ),
                  decoration: const BoxDecoration(
                    color: _greenHeaderColor,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(24),
                      bottomRight: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dash.dateRoleText,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Dashboard',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Row(
                            children: [
                              _HeaderActionChip(
                                label: '+ Money',
                                onTap: () => _openQuickMoneyDialog(
                                  context,
                                  isExpense: false,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _HeaderActionChip(
                                label: '- Expense',
                                onTap: () => _openQuickMoneyDialog(
                                  context,
                                  isExpense: true,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 2. Lower Container with same background color & no shadow
                Container(
                  width: double.infinity,
                  color: _sharedSurfaceColor,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Row 1: Total collected & Expenses
                      Row(
                        children: [
                          Expanded(
                            child: _MetricBox(
                              title: 'Total collected',
                              value: _formatNumber(dash.totalCollected),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _MetricBox(
                              title: 'Expenses',
                              value: '₹${_formatNumber(dash.expenses)}',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Row 2: Houses visited & Balance
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _MetricBox(
                              title: 'Houses visited',
                              value:
                                  '${dash.housesVisited} of ${dash.totalHouses}',
                              subtitle:
                                  '${dash.remainingHouses} families still to visit\n${dash.groupsOutTonight} groups out tonight',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _MetricBox(
                              title: 'Balance',
                              value: _formatNumber(dash.balance),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Collection by area + Highest group/ward highlight + Bar graph
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Collection by area',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          if (topArea != null)
                            Text(
                              'Top: ${topArea.groupName} (${topArea.label})',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: _greenHeaderColor,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _sharedSurfaceColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Column(
                          children: dash.areaCollections.map((item) {
                            final ratio = maxVal == 0
                                ? 0.0
                                : (item.amount / maxVal).clamp(0.0, 1.0);
                            final isTop = topArea != null &&
                                topArea.label == item.label;

                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${item.label} · ${item.groupName}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: isTop
                                              ? FontWeight.w600
                                              : FontWeight.w400,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      Text(
                                        item.label == 'Ward 4'
                                            ? '₹${_formatNumber(item.amount)}'
                                            : _formatNumber(item.amount),
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: isTop
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  // Simple horizontal bar graph
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: ratio,
                                      minHeight: 8,
                                      backgroundColor: Colors.black12,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        isTop
                                            ? _greenHeaderColor
                                            : Colors.black54,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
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

class _MetricBox extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;

  const _MetricBox({
    required this.title,
    required this.value,
    this.subtitle,
  });

  static const Color _sharedSurfaceColor = Color(0xFFF3F4F6);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _sharedSurfaceColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: const TextStyle(
                fontSize: 11.5,
                color: Colors.black54,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderActionChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _HeaderActionChip({
    required this.label,
    required this.onTap,
  });

  static const Color _sharedSurfaceColor = Color(0xFFF3F4F6);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: _sharedSurfaceColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }
}