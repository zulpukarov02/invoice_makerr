class BusinessProfileIM {
  final String name;
  final String email;
  final String phone;
  final String address;
  final String website;

  final String bankName;
  final String swift;
  final String iban;
  final String vat;

  // NEW: account details for top-right block (and can be reused in footer)
  final String accountNo;
  final String accountName;
  final String branchName;
  final String branchName2;

  final String? avatarPath;

  const BusinessProfileIM({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.website,
    required this.bankName,
    required this.swift,
    required this.iban,
    required this.vat,

    // NEW (optional, backward-compatible)
    this.accountNo = '',
    this.accountName = '',
    this.branchName = '',
    this.branchName2 = '',

    this.avatarPath,
  });

  factory BusinessProfileIM.empty() => const BusinessProfileIM(
    name: '',
    email: '',
    phone: '',
    address: '',
    website: '',
    bankName: '',
    swift: '',
    iban: '',
    vat: '',
    accountNo: '',
    accountName: '',
    branchName: '',
    branchName2: '',
    avatarPath: null,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'phone': phone,
    'address': address,
    'website': website,
    'bankName': bankName,
    'swift': swift,
    'iban': iban,
    'vat': vat,

    // NEW
    'accountNo': accountNo,
    'accountName': accountName,
    'branchName': branchName,
    'branchName2': branchName2,

    'avatarPath': avatarPath,
  };

  factory BusinessProfileIM.fromMap(Map<dynamic, dynamic> map) =>
      BusinessProfileIM(
        name: (map['name'] ?? '') as String,
        email: (map['email'] ?? '') as String,
        phone: (map['phone'] ?? '') as String,
        address: (map['address'] ?? '') as String,
        website: (map['website'] ?? '') as String,
        bankName: (map['bankName'] ?? '') as String,
        swift: (map['swift'] ?? '') as String,
        iban: (map['iban'] ?? '') as String,
        vat: (map['vat'] ?? '') as String,

        // NEW (safe for old saved maps)
        accountNo: (map['accountNo'] ?? '') as String,
        accountName: (map['accountName'] ?? '') as String,
        branchName: (map['branchName'] ?? '') as String,
        branchName2: (map['branchName2'] ?? '') as String,

        avatarPath: map['avatarPath'] as String?,
      );

  BusinessProfileIM copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
    String? website,
    String? bankName,
    String? swift,
    String? iban,
    String? vat,

    // NEW
    String? accountNo,
    String? accountName,
    String? branchName,
    String? branchName2,

    String? avatarPath,
  }) {
    return BusinessProfileIM(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      website: website ?? this.website,
      bankName: bankName ?? this.bankName,
      swift: swift ?? this.swift,
      iban: iban ?? this.iban,
      vat: vat ?? this.vat,

      // NEW
      accountNo: accountNo ?? this.accountNo,
      accountName: accountName ?? this.accountName,
      branchName: branchName ?? this.branchName,
      branchName2: branchName2 ?? this.branchName2,

      avatarPath: avatarPath ?? this.avatarPath,
    );
  }
}
