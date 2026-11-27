import 'package:flutter/material.dart';

class Money extends StatelessWidget {
  const Money({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Colors.green,
        title: Text("Money",style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 100,
              width: double.infinity,
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        
                      },
                      child: Text("Donation"),
                    )
                  ),
                  Expanded(
                    child: GestureDetector(
                      
                      onTap: () {
                        
                      },
                      child: Text("Expense"),
                    )
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text("Day"),
                      TextField(),
                    ],
                  )
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text("Collected By"),
                      TextField(),
                    ],
                  )
                ),
              ],
            ),
            Text("Name"),
            TextField(),
            Text("Family"),
            TextField(decoration: InputDecoration(hint: Text("family Name")),),
            Text("Amount"),
            TextField(),
            ElevatedButton(onPressed: (){}, child: Text("Save")),
          ],
        ),
      ),
    );
  }
}





// import 'package:carol_tracker/core/dummey.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';


// class MoneyPage extends StatelessWidget {
//   const MoneyPage({super.key});

//   static const Color bgCream = Color(0xFFF6F5EE);
//   static const Color forestGreen = Color(0xFF1E5631);
//   static const Color softMint = Color(0xFFDCEBE0);
//   static const Color borderGray = Color(0xFFDAD8CE);
//   static const Color mutedLabel = Color(0xFF6B6A63);

//   @override
//   Widget build(BuildContext context) {
//     final provider = context.watch<MoneyProvider>();
//     final isDonation = provider.selectedType == MoneyType.donation;

//     return Scaffold(
//       backgroundColor: bgCream,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 'Money',
//                 style: TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.w700,
//                   color: Color(0xFF141512),
//                 ),
//               ),
//               const SizedBox(height: 18),

//               // Segmented Toggle: Donation / Expense
//               Container(
//                 padding: const EdgeInsets.all(4),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFEAE8DD),
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 child: Row(
//                   children: [
//                     _SegmentButton(
//                       label: 'Donation',
//                       selected: isDonation,
//                       onTap: () => provider.setType(MoneyType.donation),
//                     ),
//                     _SegmentButton(
//                       label: 'Expense',
//                       selected: !isDonation,
//                       onTap: () => provider.setType(MoneyType.expense),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // Family Selector
//               const _FieldLabel('Family'),
//               const SizedBox(height: 8),
//               _OutlinedBox(
//                 child: DropdownButtonHideUnderline(
//                   child: DropdownButton<String>(
//                     value: provider.selectedFamily,
//                     isExpanded: true,
//                     icon: const Icon(Icons.keyboard_arrow_down_rounded),
//                     items: provider.families
//                         .map((f) => DropdownMenuItem(value: f, child: Text(f)))
//                         .toList(),
//                     onChanged: (val) {
//                       if (val != null) provider.setFamily(val);
//                     },
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 18),

//               // Amount (₹)
//               const _FieldLabel('Amount (₹)'),
//               const SizedBox(height: 8),
//               _AmountInput(amount: provider.amount),
//               const SizedBox(height: 12),

//               // Quick Amount Chips
//               Row(
//                 children: provider.quickAmounts.map((amt) {
//                   final selected = provider.amount == amt;
//                   return Expanded(
//                     child: Padding(
//                       padding: EdgeInsets.only(
//                         right: amt == provider.quickAmounts.last ? 0 : 8,
//                       ),
//                       child: InkWell(
//                         borderRadius: BorderRadius.circular(12),
//                         onTap: () => provider.selectQuickAmount(amt),
//                         child: Container(
//                           height: 44,
//                           alignment: Alignment.center,
//                           decoration: BoxDecoration(
//                             color: selected ? softMint : Colors.white,
//                             borderRadius: BorderRadius.circular(12),
//                             border: Border.all(
//                               color: selected ? forestGreen : borderGray,
//                               width: selected ? 1.4 : 1,
//                             ),
//                           ),
//                           child: Text(
//                             '₹$amt',
//                             style: TextStyle(
//                               fontWeight: FontWeight.w600,
//                               color: selected
//                                   ? forestGreen
//                                   : const Color(0xFF1F201D),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               ),
//               const SizedBox(height: 18),

//               // Date & Collected by Row
//               Row(
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const _FieldLabel('Date'),
//                         const SizedBox(height: 8),
//                         InkWell(
//                           borderRadius: BorderRadius.circular(14),
//                           onTap: () async {
//                             final picked = await showDatePicker(
//                               context: context,
//                               initialDate: provider.selectedDate,
//                               firstDate: DateTime(2020),
//                               lastDate: DateTime(2035),
//                             );
//                             if (picked != null) {
//                               provider.setDate(picked);
//                             }
//                           },
//                           child: _OutlinedBox(
//                             child: Text(
//                               provider.formattedDate,
//                               style: const TextStyle(fontSize: 15),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const _FieldLabel('Collected by'),
//                         const SizedBox(height: 8),
//                         _OutlinedBox(
//                           child: DropdownButtonHideUnderline(
//                             child: DropdownButton<String>(
//                               value: provider.collectedBy,
//                               isExpanded: true,
//                               icon: const Icon(Icons.keyboard_arrow_down_rounded),
//                               items: provider.collectors
//                                   .map(
//                                     (c) => DropdownMenuItem(
//                                       value: c,
//                                       child: Text(c),
//                                     ),
//                                   )
//                                   .toList(),
//                               onChanged: (val) {
//                                 if (val != null) provider.setCollectedBy(val);
//                               },
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 22),

//               // Primary Action Button
//               SizedBox(
//                 width: double.infinity,
//                 height: 52,
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: forestGreen,
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(14),
//                     ),
//                   ),
//                   onPressed: () {
//                     final saved = provider.saveEntry();
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(
//                         content: Text(
//                           saved
//                               ? (isDonation
//                                     ? 'Donation saved'
//                                     : 'Expense saved')
//                               : 'Enter a valid amount',
//                         ),
//                       ),
//                     );
//                   },
//                   child: Text(
//                     isDonation ? 'Save donation' : 'Save expense',
//                     style: const TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 28),

//               // Recent Entries
//               const Text(
//                 'RECENT ENTRIES',
//                 style: TextStyle(
//                   fontSize: 12,
//                   letterSpacing: 0.8,
//                   fontWeight: FontWeight.w600,
//                   color: mutedLabel,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               ...provider.recentEntries.map((entry) {
//                 final isPlus = entry.type == MoneyType.donation;
//                 final formattedAmt = NumberFormat('#,##0').format(entry.amount);
//                 return Container(
//                   margin: const EdgeInsets.only(bottom: 10),
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 14,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(14),
//                     border: Border.all(color: borderGray),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         entry.title,
//                         style: const TextStyle(
//                           fontWeight: FontWeight.w600,
//                           fontSize: 15,
//                         ),
//                       ),
//                       Text(
//                         '${isPlus ? '+' : '-'} ₹$formattedAmt',
//                         style: TextStyle(
//                           fontWeight: FontWeight.w700,
//                           fontSize: 15,
//                           color: isPlus ? forestGreen : Colors.red.shade700,
//                         ),
//                       ),
//                     ],
//                   ),
//                 );
//               }),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _SegmentButton extends StatelessWidget {
//   final String label;
//   final bool selected;
//   final VoidCallback onTap;

//   const _SegmentButton({
//     required this.label,
//     required this.selected,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Expanded(
//       child: GestureDetector(
//         onTap: onTap,
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 10),
//           decoration: BoxDecoration(
//             color: selected ? Colors.white : Colors.transparent,
//             borderRadius: BorderRadius.circular(11),
//           ),
//           alignment: Alignment.center,
//           child: Text(
//             label,
//             style: TextStyle(
//               fontWeight: FontWeight.w600,
//               color: selected
//                   ? MoneyPage.forestGreen
//                   : MoneyPage.mutedLabel,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _FieldLabel extends StatelessWidget {
//   final String text;
//   const _FieldLabel(this.text);

//   @override
//   Widget build(BuildContext context) {
//     return Text(
//       text,
//       style: const TextStyle(
//         fontSize: 13,
//         fontWeight: FontWeight.w500,
//         color: MoneyPage.mutedLabel,
//       ),
//     );
//   }
// }

// class _OutlinedBox extends StatelessWidget {
//   final Widget child;
//   const _OutlinedBox({required this.child});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: MoneyPage.borderGray),
//       ),
//       child: child,
//     );
//   }
// }

// class _AmountInput extends StatefulWidget {
//   final int amount;
//   const _AmountInput({required this.amount});

//   @override
//   State<_AmountInput> createState() => _AmountInputState();
// }

// class _AmountInputState extends State<_AmountInput> {
//   late final TextEditingController _controller;

//   @override
//   void initState() {
//     super.initState();
//     _controller = TextEditingController(text: widget.amount.toString());
//   }

//   @override
//   void didUpdateWidget(covariant _AmountInput oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     final currentParsed = int.tryParse(_controller.text) ?? 0;
//     if (widget.amount != currentParsed && widget.amount != oldWidget.amount) {
//       final newText = widget.amount == 0 ? '' : widget.amount.toString();
//       _controller.value = TextEditingValue(
//         text: newText,
//         selection: TextSelection.collapsed(offset: newText.length),
//       );
//     }
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return TextField(
//       controller: _controller,
//       keyboardType: TextInputType.number,
//       style: const TextStyle(
//         fontSize: 24,
//         fontWeight: FontWeight.w700,
//         color: Color(0xFF141512),
//       ),
//       onChanged: (val) => context.read<MoneyProvider>().setAmountFromText(val),
//       decoration: InputDecoration(
//         filled: true,
//         fillColor: Colors.white,
//         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: const BorderSide(color: MoneyPage.forestGreen, width: 1.5),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: const BorderSide(color: MoneyPage.forestGreen, width: 2),
//         ),
//       ),
//     );
//   }
// }