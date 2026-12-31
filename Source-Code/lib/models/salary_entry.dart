class SalaryEntry {
  const SalaryEntry({
    required this.id,
    required this.jobRole,
    required this.companyName,
    required this.minSalary,
    required this.expectedSalary,
    required this.idealSalary,
    required this.updatedAt,
  });

  final String id;
  final String jobRole;
  final String companyName;
  final double minSalary;
  final double expectedSalary;
  final double idealSalary;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'jobRole': jobRole,
      'companyName': companyName,
      'minSalary': minSalary,
      'expectedSalary': expectedSalary,
      'idealSalary': idealSalary,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory SalaryEntry.fromMap(String id, Map<String, dynamic> map) {
    return SalaryEntry(
      id: id,
      jobRole: map['jobRole'] as String? ?? '',
      companyName: map['companyName'] as String? ?? '',
      minSalary: (map['minSalary'] as num?)?.toDouble() ?? 0.0,
      expectedSalary: (map['expectedSalary'] as num?)?.toDouble() ?? 0.0,
      idealSalary: (map['idealSalary'] as num?)?.toDouble() ?? 0.0,
      updatedAt:
          DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
              DateTime.now(),
    );
  }
}
