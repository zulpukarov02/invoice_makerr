class ClientModelIM {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String createdAt;
  final String updatedAt;

  const ClientModelIM({
    required this.id,
    required this.name,
    this.email = '',
    this.phone = '',
    this.address = '',
    required this.createdAt,
    required this.updatedAt,
  });

  ClientModelIM copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? address,
    String? createdAt,
    String? updatedAt,
  }) {
    return ClientModelIM(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory ClientModelIM.fromMap(Map<String, dynamic> map) {
    return ClientModelIM(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      createdAt: (map['createdAt'] ?? '').toString(),
      updatedAt: (map['updatedAt'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'address': address,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
  String get subtitle {
    final e = email.trim();
    final p = phone.trim();
    return e.isNotEmpty ? e : p;
  }

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'C';
    final a = parts.first[0];
    final b = parts.length > 1 ? parts.last[0] : '';
    return (a + b).toUpperCase();
  }
}
