class PartnershipCompany {
  final int? id;
  final int partnershipId;
  final int companyId;
  final String associatedAt;

  PartnershipCompany({
    this.id,
    required this.partnershipId,
    required this.companyId,
    required this.associatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'partnershipId': partnershipId,
      'companyId': companyId,
      'associatedAt': associatedAt,
    };
  }

  factory PartnershipCompany.fromMap(Map<String, dynamic> map) {
    return PartnershipCompany(
      id: map['id'],
      partnershipId: map['partnershipId'],
      companyId: map['companyId'],
      associatedAt: map['associatedAt'],
    );
  }
}
