/// Category of an emergency payment channel or financial contact.
enum ChannelType {
  cash('Physical Cash'),
  card('Backup Card'),
  bank('Secondary Bank'),
  mobileWallet('Mobile Wallet'),
  trustedContact('Trusted Contact');

  const ChannelType(this.label);
  final String label;

  static ChannelType fromName(String? value) {
    return ChannelType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => ChannelType.cash,
    );
  }
}

/// Offline-accessible backup payment channel or emergency financial contact.
class PaymentChannel {
  const PaymentChannel({
    required this.id,
    required this.name,
    required this.type,
    required this.providerOrPhone,
    this.worksOffline = false,
    this.backupNote = '',
    this.isPrimary = false,
  });

  final String id;
  final String name;
  final ChannelType type;
  final String providerOrPhone;
  final bool worksOffline;
  final String backupNote;
  final bool isPrimary;

  PaymentChannel copyWith({
    String? id,
    String? name,
    ChannelType? type,
    String? providerOrPhone,
    bool? worksOffline,
    String? backupNote,
    bool? isPrimary,
  }) {
    return PaymentChannel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      providerOrPhone: providerOrPhone ?? this.providerOrPhone,
      worksOffline: worksOffline ?? this.worksOffline,
      backupNote: backupNote ?? this.backupNote,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'providerOrPhone': providerOrPhone,
      'worksOffline': worksOffline,
      'backupNote': backupNote,
      'isPrimary': isPrimary,
    };
  }

  factory PaymentChannel.fromJson(Map<String, dynamic> json) {
    return PaymentChannel(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Payment Channel',
      type: ChannelType.fromName(json['type'] as String?),
      providerOrPhone: (json['providerOrPhone'] as String?) ?? '',
      worksOffline: (json['worksOffline'] as bool?) ?? false,
      backupNote: (json['backupNote'] as String?) ?? '',
      isPrimary: (json['isPrimary'] as bool?) ?? false,
    );
  }
}
