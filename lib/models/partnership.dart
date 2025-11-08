class Partnership {
  final int? id;
  final String partnerName;
  final String partnerType;
  final String status;
  final String? description;
  final String? email;
  final String? phone;
  final String? address;
  final String createdAt;
  final String? expiryDate;
  final bool isArchived;
  final String? previousStatus; // Store status before archiving

  Partnership({
    this.id,
    required this.partnerName,
    required this.partnerType,
    required this.status,
    this.description,
    this.email,
    this.phone,
    this.address,
    required this.createdAt,
    this.expiryDate,
    this.isArchived = false,
    this.previousStatus,
  });

  // Convert a Partnership into a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'partnerName': partnerName,
      'partnerType': partnerType,
      'status': status,
      'description': description,
      'email': email,
      'phone': phone,
      'address': address,
      'createdAt': createdAt,
      'expiryDate': expiryDate,
      'isArchived': isArchived,
      'previousStatus': previousStatus,
    };
  }

  // Convert a Map into a Partnership
  factory Partnership.fromMap(Map<String, dynamic> map) {
    return Partnership(
      id: map['id'],
      partnerName: map['partnerName'],
      partnerType: map['partnerType'],
      status: map['status'],
      description: map['description'],
      email: map['email'],
      phone: map['phone'],
      address: map['address'],
      createdAt: map['createdAt'],
      expiryDate: map['expiryDate'],
      isArchived: map['isArchived'] ?? false,
      previousStatus: map['previousStatus'],
    );
  }

  // Create a copy with updated fields
  Partnership copyWith({
    int? id,
    String? partnerName,
    String? partnerType,
    String? status,
    String? description,
    String? email,
    String? phone,
    String? address,
    String? createdAt,
    String? expiryDate,
    bool? isArchived,
    String? previousStatus,
  }) {
    return Partnership(
      id: id ?? this.id,
      partnerName: partnerName ?? this.partnerName,
      partnerType: partnerType ?? this.partnerType,
      status: status ?? this.status,
      description: description ?? this.description,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      expiryDate: expiryDate ?? this.expiryDate,
      isArchived: isArchived ?? this.isArchived,
      previousStatus: previousStatus ?? this.previousStatus,
    );
  }

  @override
  String toString() {
    return 'Partnership{id: $id, partnerName: $partnerName, partnerType: $partnerType, status: $status}';
  }
}
