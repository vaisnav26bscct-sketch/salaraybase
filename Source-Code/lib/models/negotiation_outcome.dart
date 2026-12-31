enum NegotiationStatus {
  pending('Pending'),
  countered('Countered'),
  accepted('Accepted'),
  rejected('Rejected');

  const NegotiationStatus(this.label);
  final String label;

  static NegotiationStatus fromName(String? value) {
    return NegotiationStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => NegotiationStatus.pending,
    );
  }
}

class NegotiationOutcome {
  const NegotiationOutcome({
    required this.id,
    required this.companyName,
    required this.initialOffer,
    required this.requestedSalary,
    required this.finalSalary,
    required this.status,
    required this.updatedAt,
  });

  final String id;
  final String companyName;
  final double initialOffer;
  final double requestedSalary;
  final double finalSalary;
  final NegotiationStatus status;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() {
    return {
      'companyName': companyName,
      'initialOffer': initialOffer,
      'requestedSalary': requestedSalary,
      'finalSalary': finalSalary,
      'status': status.name,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory NegotiationOutcome.fromMap(String id, Map<String, dynamic> map) {
    return NegotiationOutcome(
      id: id,
      companyName: map['companyName'] as String? ?? '',
      initialOffer: (map['initialOffer'] as num?)?.toDouble() ?? 0.0,
      requestedSalary: (map['requestedSalary'] as num?)?.toDouble() ?? 0.0,
      finalSalary: (map['finalSalary'] as num?)?.toDouble() ?? 0.0,
      status: NegotiationStatus.fromName(map['status'] as String?),
      updatedAt:
          DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
              DateTime.now(),
    );
  }
}
