class Company {
  final int? id;
  final String name;
  final String? description;
  final String? industry;
  final String? email;
  final String? phone;
  final String? address;
  final String? website;
  final String createdAt;
  final String status; // Active, Inactive, Pending Verification, Blocked

  Company({
    this.id,
    required this.name,
    this.description,
    this.industry,
    this.email,
    this.phone,
    this.address,
    this.website,
    required this.createdAt,
    this.status = 'Active',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'industry': industry,
      'email': email,
      'phone': phone,
      'address': address,
      'website': website,
      'createdAt': createdAt,
      'status': status,
    };
  }

  factory Company.fromMap(Map<String, dynamic> map) {
    return Company(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      industry: map['industry'],
      email: map['email'],
      phone: map['phone'],
      address: map['address'],
      website: map['website'],
      createdAt: map['createdAt'],
      status: map['status'] ?? 'Active',
    );
  }

  Company copyWith({
    int? id,
    String? name,
    String? description,
    String? industry,
    String? email,
    String? phone,
    String? address,
    String? website,
    String? createdAt,
    String? status,
  }) {
    return Company(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      industry: industry ?? this.industry,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      website: website ?? this.website,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }
}
