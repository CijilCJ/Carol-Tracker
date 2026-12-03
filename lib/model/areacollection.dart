class AreaCollection {
  final String label; // e.g. 'Ward 1'
  final String groupName; // e.g. 'Group A'
  final double amount;

  const AreaCollection({
    required this.label,
    required this.groupName,
    required this.amount,
  });

  AreaCollection copyWith({
    String? label,
    String? groupName,
    double? amount,
  }) {
    return AreaCollection(
      label: label ?? this.label,
      groupName: groupName ?? this.groupName,
      amount: amount ?? this.amount,
    );
  }
}