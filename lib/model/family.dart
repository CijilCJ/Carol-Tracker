class FamilyHouse {
  final String id;
  final String headOfFamily; // ഗൃഹനാഥന്റെ പേര്
  final String houseName; // വീട്ടുപേര്
  final String groupName; // Group 1 .. Group 19
  final String phone;
  final String address;
  final bool isVisited;
  final String? visitedDateLabel;
  final double? latitude;
  final double? longitude;

  const FamilyHouse({
    required this.id,
    required this.headOfFamily,
    required this.houseName,
    required this.groupName,
    required this.phone,
    this.address = '',
    this.isVisited = false,
    this.visitedDateLabel,
    this.latitude,
    this.longitude,
  });

  String get locationText {
    if (address.trim().isNotEmpty) return address.trim();
    if (latitude != null && longitude != null) {
      return '${latitude!.toStringAsFixed(4)}, ${longitude!.toStringAsFixed(4)}';
    }
    return '$houseName, $groupName';
  }

  FamilyHouse copyWith({
    String? id,
    String? headOfFamily,
    String? houseName,
    String? groupName,
    String? phone,
    String? address,
    bool? isVisited,
    String? visitedDateLabel,
    double? latitude,
    double? longitude,
  }) {
    return FamilyHouse(
      id: id ?? this.id,
      headOfFamily: headOfFamily ?? this.headOfFamily,
      houseName: houseName ?? this.houseName,
      groupName: groupName ?? this.groupName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      isVisited: isVisited ?? this.isVisited,
      visitedDateLabel: visitedDateLabel ?? this.visitedDateLabel,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}