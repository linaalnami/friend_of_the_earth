class BadgeReward {
  final String id;
  final String title;
  final String description;
  final int requiredPoints;
  final String iconPath;

  BadgeReward({
    required this.id,
    required this.title,
    required this.description,
    required this.requiredPoints,
    required this.iconPath,
  });

  factory BadgeReward.fromMap(Map<String, dynamic> map) {
    return BadgeReward(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      requiredPoints: map['requiredPoints'] ?? 0,
      iconPath: map['iconPath'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'requiredPoints': requiredPoints,
      'iconPath': iconPath,
    };
  }
}
