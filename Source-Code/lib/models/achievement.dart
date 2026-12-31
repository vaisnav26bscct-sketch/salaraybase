enum AchievementCategory {
  academic('Academic'),
  certifications('Certifications'),
  projects('Projects'),
  internships('Internships'),
  skills('Skills');

  const AchievementCategory(this.label);
  final String label;

  static AchievementCategory fromName(String? value) {
    return AchievementCategory.values.firstWhere(
      (c) => c.name == value,
      orElse: () => AchievementCategory.academic,
    );
  }
}

class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.category,
    required this.organization,
    required this.dateLabel,
    this.description = '',
    required this.updatedAt,
  });

  final String id;
  final String title;
  final AchievementCategory category;
  final String organization;
  final String dateLabel;
  final String description;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category.name,
      'organization': organization,
      'dateLabel': dateLabel,
      'description': description,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Achievement.fromMap(String id, Map<String, dynamic> map) {
    return Achievement(
      id: id,
      title: map['title'] as String? ?? '',
      category: AchievementCategory.fromName(map['category'] as String?),
      organization: map['organization'] as String? ?? '',
      dateLabel: map['dateLabel'] as String? ?? '',
      description: map['description'] as String? ?? '',
      updatedAt:
          DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
              DateTime.now(),
    );
  }
}
