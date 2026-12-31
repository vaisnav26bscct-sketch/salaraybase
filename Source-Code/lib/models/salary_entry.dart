class SalaryEntry {
  const SalaryEntry({
    required this.id,
    required this.monthLabel,
    required this.grossPay,
    required this.deductions,
    required this.date,
    this.notes = '',
  });

  final String id;
  final String monthLabel;
  final double grossPay;
  final double deductions;
  final DateTime date;
  final String notes;

  double get netPay => grossPay - deductions;

  Map<String, dynamic> toMap() {
    return {
      'monthLabel': monthLabel,
      'grossPay': grossPay,
      'deductions': deductions,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory SalaryEntry.fromMap(String id, Map<String, dynamic> map) {
    return SalaryEntry(
      id: id,
      monthLabel: map['monthLabel'] as String? ?? 'Unknown',
      grossPay: (map['grossPay'] as num?)?.toDouble() ?? 0.0,
      deductions: (map['deductions'] as num?)?.toDouble() ?? 0.0,
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      notes: map['notes'] as String? ?? '',
    );
  }
}
