/// Physical or liquid storage location for an emergency cash reserve entry.
enum ReserveLocation {
  homeSafe('Home Safe'),
  goBag('Go-Bag'),
  vehicle('Vehicle'),
  bankLiquid('Bank Liquid'),
  trustedFamily('Trusted Family');

  const ReserveLocation(this.label);
  final String label;

  static ReserveLocation fromName(String? value) {
    return ReserveLocation.values.firstWhere(
      (loc) => loc.name == value,
      orElse: () => ReserveLocation.homeSafe,
    );
  }
}

/// Asset/instrument category for an emergency reserve entry.
enum ReserveCategory {
  cash('Physical Cash'),
  bank('Bank Account'),
  prepaid('Prepaid Card'),
  other('Other Liquid');

  const ReserveCategory(this.label);
  final String label;

  static ReserveCategory fromName(String? value) {
    return ReserveCategory.values.firstWhere(
      (cat) => cat.name == value,
      orElse: () => ReserveCategory.cash,
    );
  }
}

/// A single emergency cash or liquid reserve holding.
class CashReserveEntry {
  const CashReserveEntry({
    required this.id,
    required this.title,
    required this.location,
    required this.amount,
    required this.category,
    required this.updatedAt,
    this.denominations = const {},
    this.note = '',
  });

  final String id;
  final String title;
  final ReserveLocation location;
  final double amount;
  final ReserveCategory category;
  final Map<int, int> denominations;
  final DateTime updatedAt;
  final String note;

  /// Sum derived from recorded bill denominations, or 0 if none recorded.
  double get denominationTotal {
    double total = 0;
    denominations.forEach((value, count) {
      if (value > 0 && count > 0) {
        total += value * count;
      }
    });
    return total;
  }

  /// True if the reserve can be spent immediately when networks/power fail.
  bool get isOfflineReady =>
      category == ReserveCategory.cash || category == ReserveCategory.prepaid;

  CashReserveEntry copyWith({
    String? id,
    String? title,
    ReserveLocation? location,
    double? amount,
    ReserveCategory? category,
    Map<int, int>? denominations,
    DateTime? updatedAt,
    String? note,
  }) {
    return CashReserveEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      denominations: denominations ?? Map<int, int>.from(this.denominations),
      updatedAt: updatedAt ?? this.updatedAt,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'location': location.name,
      'amount': amount,
      'category': category.name,
      'denominations': denominations.map(
        (key, value) => MapEntry(key.toString(), value),
      ),
      'updatedAt': updatedAt.toIso8601String(),
      'note': note,
    };
  }

  factory CashReserveEntry.fromJson(Map<String, dynamic> json) {
    final Map<int, int> parsedDenominations = {};
    final Object? rawDenoms = json['denominations'];
    if (rawDenoms is Map) {
      rawDenoms.forEach((key, value) {
        final int? bill = int.tryParse(key.toString());
        final int? count = value is num ? value.toInt() : int.tryParse('$value');
        if (bill != null && bill > 0 && count != null && count > 0) {
          parsedDenominations[bill] = count;
        }
      });
    }

    final num rawAmount = (json['amount'] as num?) ?? 0;
    final String? rawUpdatedAt = json['updatedAt'] as String?;

    return CashReserveEntry(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Emergency Reserve',
      location: ReserveLocation.fromName(json['location'] as String?),
      amount: rawAmount.toDouble().clamp(0.0, 1e12),
      category: ReserveCategory.fromName(json['category'] as String?),
      denominations: parsedDenominations,
      updatedAt:
          rawUpdatedAt != null ? (DateTime.tryParse(rawUpdatedAt) ?? DateTime.now()) : DateTime.now(),
      note: (json['note'] as String?) ?? '',
    );
  }
}
