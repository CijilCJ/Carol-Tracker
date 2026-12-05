import 'package:carol_tracker/provider/moneyprovider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddMoneyScreen extends StatefulWidget {
  const AddMoneyScreen({super.key});

  @override
  State<AddMoneyScreen> createState() => _AddMoneyScreenState();
}

class _AddMoneyScreenState extends State<AddMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _giverController = TextEditingController();
  final _houseController = TextEditingController();
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _giverController.dispose();
    _houseController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(MoneyAddProvider provider) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: provider.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      provider.setDate(picked);
    }
  }

  void _save(MoneyAddProvider provider) {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text.trim()) ?? 0;
    if (amount <= 0) return;

    provider.addMoneyEntry(
      giverName: _giverController.text,
      houseName: _houseController.text,
      amount: amount,
    );

    _giverController.clear();
    _houseController.clear();
    _amountController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('സേവ് ചെയ്തു')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MoneyAddProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Add Money'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. പൈസ കൊടുത്ത ആളുടെ പേര്
                  TextFormField(
                    controller: _giverController,
                    decoration: const InputDecoration(
                      labelText: 'പൈസ കൊടുത്ത ആളുടെ പേര്',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'പേര് നൽകുക';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // 2. വീട്ടുപേര്
                  TextFormField(
                    controller: _houseController,
                    decoration: const InputDecoration(
                      labelText: 'വീട്ടുപേര്',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // തുക (Amount)
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'തുക (₹)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final parsed = double.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed <= 0) {
                        return 'ശരിയായ തുക നൽകുക';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // 3. ഏത് ഗ്രൂപ്പ് & 4. അന്നത്തെ ദിവസത്തെ ഡേറ്റ്
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: provider.selectedGroup,
                          decoration: const InputDecoration(
                            labelText: 'ഗ്രൂപ്പ്',
                            border: OutlineInputBorder(),
                          ),
                          items: provider.groups
                              .map(
                                (g) => DropdownMenuItem<String>(
                                  value: g,
                                  child: Text(g),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) provider.setGroup(value);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickDate(provider),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'തീയതി',
                              border: OutlineInputBorder(),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(provider.formattedSelectedDate),
                                const Icon(Icons.calendar_today, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // സേവിങ് ബട്ടൺ
                  SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () => _save(provider),
                      child: const Text('Save'),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // അവസാനം കൊടുത്ത 4 പേരുടെ ലിസ്റ്റ്
                  const Text(
                    'അവസാനം കൊടുത്ത 4 പേർ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...provider.lastFourEntries.map(
                    (entry) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(entry.displayName),
                        subtitle: Text('${entry.groupName} · ${entry.dateText}'),
                        trailing: Text(
                          '₹${entry.amount.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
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
  }
}