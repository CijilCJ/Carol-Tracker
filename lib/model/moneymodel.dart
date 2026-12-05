class MoneyEntryModel {
  final String id;
  final String giverName;
  final String houseName;
  final String groupName;
  final String dateText;
  final double amount;

  const MoneyEntryModel({
    required this.id,
    required this.giverName,
    required this.houseName,
    required this.groupName,
    required this.dateText,
    required this.amount,
  });

  String get displayName =>
      houseName.trim().isNotEmpty ? '$giverName · $houseName' : giverName;
}    