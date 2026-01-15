import '../../../data/settings/models/business_profile_im.dart';

class SettingsStateIM {
  final BusinessProfileIM profile;
  final String currencyCode;
  final String currencySymbol;
  final String currencyName;
  final bool businessCreated;

  final DateTime? businessCreatedAt;

  const SettingsStateIM({
    required this.profile,
    required this.currencyCode,
    required this.currencySymbol,
    required this.currencyName,
    required this.businessCreated,
    required this.businessCreatedAt,
  });

  factory SettingsStateIM.initial() => SettingsStateIM(
    profile: BusinessProfileIM.empty(),
    currencyCode: 'USD',
    currencySymbol: r'$',
    currencyName: 'US Dollar',
    businessCreated: false,
    businessCreatedAt: null,
  );

  SettingsStateIM copyWith({
    BusinessProfileIM? profile,
    String? currencyCode,
    String? currencySymbol,
    String? currencyName,
    bool? businessCreated,
    DateTime? businessCreatedAt,
    bool setBusinessCreatedAtNull = false,
  }) {
    return SettingsStateIM(
      profile: profile ?? this.profile,
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      currencyName: currencyName ?? this.currencyName,
      businessCreated: businessCreated ?? this.businessCreated,
      businessCreatedAt: setBusinessCreatedAtNull
          ? null
          : (businessCreatedAt ?? this.businessCreatedAt),
    );
  }
}
