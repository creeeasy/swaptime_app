class SkillItem {
  final int id;
  final String name;
  final String category;
  final String level;
  final String description;

  SkillItem({
    required this.id,
    required this.name,
    required this.category,
    required this.level,
    required this.description,
  });

  factory SkillItem.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return SkillItem(
      id: parseInt(json['id']), // ✅ Backend sends INT
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? 'General',
      level: json['level']?.toString() ?? 'Intermediate',
      description: json['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'category': category,
        'level': level,
        'description': description,
      };
}
