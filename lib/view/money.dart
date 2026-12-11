import 'package:carol_tracker/model/moneymodel.dart';
import 'package:carol_tracker/provider/moneyprovider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MoneyScreen extends StatefulWidget {
  final void Function({
    required MoneyEntryType type,
    required double amount,
    required String groupName,
    required String headOfFamily,
    required String houseName,
  })? onEntrySaved;

  final VoidCallback? onNavigateAfterSave;

  const MoneyScreen({
    super.key,
    this.onEntrySaved,
    this.onNavigateAfterSave,
  });

  @override
  State<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends State<MoneyScreen> {
  static const Color _bgSurfaceColor = Color(0xFFF3F4F6);
  static const Color _unselectedGrey = Color(0xFFE5E7EB);
  static const Color _primaryGreen = Color(0xFF1B5E20);

  final _formKey = GlobalKey<FormState>();
  final _headNameController = TextEditingController();
  final _houseNameController = TextEditingController();
  final _amountController = TextEditingController(text: '500');

  final List<int> _quickAmounts = const [100, 200, 500, 1000];

  @override
  void dispose() {
    _headNameController.dispose();
    _houseNameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  String _formatAmount(double amount) {
    final raw = amount.toInt().toString();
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

  Future<void> _handleSave(MoneyProvider moneyProv) async {
    if (!_formKey.currentState!.validate()) return;

    final parsedAmount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (parsedAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ശരിയായ തുക നൽകുക')),
      );
      return;
    }

    final headText = _headNameController.text.trim();
    final houseText = _houseNameController.text.trim();

    final saved = await moneyProv.saveEntry(
      headOfFamily: headText,
      houseName: houseText,
      amount: parsedAmount,
      syncWithSupabase: true,
    );

    if (!mounted) return;

    if (saved) {
      widget.onEntrySaved?.call(
        type: moneyProv.selectedType,
        amount: parsedAmount,
        groupName: moneyProv.selectedGroup,
        headOfFamily: headText,
        houseName: houseText,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            moneyProv.selectedType == MoneyEntryType.donation
                ? 'Donation സേവ് ചെയ്തു (₹${_formatAmount(parsedAmount)})'
                : 'Expense സേവ് ചെയ്തു (₹${_formatAmount(parsedAmount)})',
          ),
        ),
      );

      _headNameController.clear();
      _houseNameController.clear();

      if (widget.onNavigateAfterSave != null) {
        widget.onNavigateAfterSave!.call();
      }
    } else if (moneyProv.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(moneyProv.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MoneyProvider>(
      builder: (context, moneyProv, _) {
        final isDonation = moneyProv.selectedType == MoneyEntryType.donation;

        return Scaffold(
          backgroundColor: _bgSurfaceColor,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Money',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Donation <-> Expense Toggle
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _unselectedGrey,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  moneyProv.selectType(MoneyEntryType.donation),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: isDonation
                                      ? Colors.white
                                      : _unselectedGrey,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Donation',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: isDonation
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  moneyProv.selectType(MoneyEntryType.expense),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: !isDonation
                                      ? Colors.white
                                      : _unselectedGrey,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Expense',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: !isDonation
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Amount Field
                    const Text(
                      'Amount (₹)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'Enter amount',
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                          borderSide: BorderSide(color: Colors.black12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                          borderSide: BorderSide(color: Colors.black12),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'തുക നൽകുക';
                        }
                        final n = double.tryParse(v.trim());
                        if (n == null || n <= 0) {
                          return 'ശരിയായ തുക നൽകുക';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // Quick Amount Buttons
                    Row(
                      children: _quickAmounts.map((amt) {
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: amt == _quickAmounts.last ? 0 : 8,
                            ),
                            child: OutlinedButton(
                              onPressed: () {
                                _amountController.text = amt.toString();
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black87,
                                side: const BorderSide(color: Colors.black12),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                '₹$amt',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // Head of Family
                    const Text(
                      'ഗൃഹനാഥന്റെ പേര് (Head of family)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _headNameController,
                      decoration: const InputDecoration(
                        hintText: 'Enter head of family name',
                        hintStyle:
                            TextStyle(fontSize: 13, color: Colors.black45),
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                          borderSide: BorderSide(color: Colors.black12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                          borderSide: BorderSide(color: Colors.black12),
                        ),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'ഗൃഹനാഥന്റെ പേര് നൽകുക'
                          : null,
                    ),
                    const SizedBox(height: 12),

                    // House Name
                    const Text(
                      'വീട്ടുപേര് (House name)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _houseNameController,
                      decoration: const InputDecoration(
                        hintText: 'Enter house name',
                        hintStyle:
                            TextStyle(fontSize: 13, color: Colors.black45),
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                          borderSide: BorderSide(color: Colors.black12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(8)),
                          borderSide: BorderSide(color: Colors.black12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Group & Date Row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Group (1 - 19)',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                value: moneyProv.selectedGroup,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 10,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(8)),
                                    borderSide:
                                        BorderSide(color: Colors.black12),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(8)),
                                    borderSide:
                                        BorderSide(color: Colors.black12),
                                  ),
                                ),
                                items: moneyProv.groups
                                    .map(
                                      (g) => DropdownMenuItem<String>(
                                        value: g,
                                        child: Text(
                                          g,
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) moneyProv.selectGroup(val);
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Date',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                value: moneyProv.selectedDate,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 10,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(8)),
                                    borderSide:
                                        BorderSide(color: Colors.black12),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(8)),
                                    borderSide:
                                        BorderSide(color: Colors.black12),
                                  ),
                                ),
                                items: moneyProv.dates
                                    .map(
                                      (d) => DropdownMenuItem<String>(
                                        value: d,
                                        child: Text(
                                          d,
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) moneyProv.selectDate(val);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Save Button
                    SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: moneyProv.isSaving
                            ? null
                            : () => _handleSave(moneyProv),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _unselectedGrey,
                          foregroundColor: Colors.black87,
                          disabledBackgroundColor: _unselectedGrey,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: const BorderSide(color: Colors.black26),
                          ),
                        ),
                        child: moneyProv.isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black87,
                                ),
                              )
                            : Text(
                                isDonation ? 'Save donation' : 'Save expense',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Last 4 Entries
                    const Text(
                      'RECENT ENTRIES',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...moneyProv.recentFourEntries.map((entry) {
                      final isExp = entry.type == MoneyEntryType.expense;
                      final prefix = isExp ? '- ₹' : '+ ₹';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.displayTitle,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${entry.groupName} · ${entry.dateLabel}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '$prefix${_formatAmount(entry.amount)}',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: isExp
                                    ? Colors.red.shade700
                                    : _primaryGreen,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}