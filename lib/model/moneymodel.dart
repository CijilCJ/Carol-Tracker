enum MoneyEntryType { donation, expense }

class MoneyEntryItem {
  final String id;
  final MoneyEntryType type;
  final String headOfFamily;
  final String houseName;
  final String groupName;
  final String dateLabel;
  final double amount;

  const MoneyEntryItem({
    required this.id,
    required this.type,
    required this.headOfFamily,
    required this.houseName,
    required this.groupName,
    required this.dateLabel,
    required this.amount,
  });

  String get displayTitle =>
      houseName.trim().isNotEmpty ? '$headOfFamily · $houseName' : headOfFamily;
}