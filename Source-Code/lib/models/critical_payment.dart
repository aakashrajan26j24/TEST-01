/// Urgency tier for a recurring or upcoming critical payment during a disaster.
enum PaymentPriority {
  essential('Essential'),
  important('Important'),
  deferrable('Deferrable');

  const PaymentPriority(this.label);
  final String label;

  static PaymentPriority fromName(String? value) {
    return PaymentPriority.values.firstWhere(
      (p) => p.name == value,
      orElse: () => PaymentPriority.important,
    );
  }
}

/// Completion state of a critical payment.
enum PaymentStatus {
  upcoming('Upcoming'),
  paid('Paid'),
  deferred('Deferred');

  const PaymentStatus(this.label);
  final String label;

  static PaymentStatus fromName(String? value) {
    return PaymentStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => PaymentStatus.upcoming,
    );
  }
}

/// A critical household bill or emergency payment obligation.
class CriticalPayment {
  const CriticalPayment({
    required this.id,
    required this.title,
    required this.amount,
    required this.dueDate,
    required this.priority,
    this.status = PaymentStatus.upcoming,
    this.autopay = false,
    this.paymentChannel = 'Cash',
    this.gracePeriodDays = 0,
    this.note = '',
  });

  final String id;
  final String title;
  final double amount;
  final DateTime dueDate;
  final PaymentPriority priority;
  final PaymentStatus status;
  final bool autopay;
  final String paymentChannel;
  final int gracePeriodDays;
  final String note;

  /// Latest safe date including any provider grace period.
  DateTime get graceDeadline => dueDate.add(Duration(days: gracePeriodDays));

  bool isOverdue(DateTime now) {
    if (status != PaymentStatus.upcoming) return false;
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.isBefore(today);
  }

  bool isWithinGrace(DateTime now) {
    if (status != PaymentStatus.upcoming || gracePeriodDays <= 0) return false;
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final DateTime deadline =
        DateTime(graceDeadline.year, graceDeadline.month, graceDeadline.day);
    return due.isBefore(today) && !today.isAfter(deadline);
  }

  CriticalPayment copyWith({
    String? id,
    String? title,
    double? amount,
    DateTime? dueDate,
    PaymentPriority? priority,
    PaymentStatus? status,
    bool? autopay,
    String? paymentChannel,
    int? gracePeriodDays,
    String? note,
  }) {
    return CriticalPayment(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      autopay: autopay ?? this.autopay,
      paymentChannel: paymentChannel ?? this.paymentChannel,
      gracePeriodDays: gracePeriodDays ?? this.gracePeriodDays,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'dueDate': dueDate.toIso8601String(),
      'priority': priority.name,
      'status': status.name,
      'autopay': autopay,
      'paymentChannel': paymentChannel,
      'gracePeriodDays': gracePeriodDays,
      'note': note,
    };
  }

  factory CriticalPayment.fromJson(Map<String, dynamic> json) {
    final num rawAmount = (json['amount'] as num?) ?? 0;
    final num rawGrace = (json['gracePeriodDays'] as num?) ?? 0;
    final String? rawDue = json['dueDate'] as String?;

    return CriticalPayment(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? 'Critical Payment',
      amount: rawAmount.toDouble().clamp(0.0, 1e12),
      dueDate:
          rawDue != null ? (DateTime.tryParse(rawDue) ?? DateTime.now()) : DateTime.now(),
      priority: PaymentPriority.fromName(json['priority'] as String?),
      status: PaymentStatus.fromName(json['status'] as String?),
      autopay: (json['autopay'] as bool?) ?? false,
      paymentChannel: (json['paymentChannel'] as String?) ?? 'Cash',
      gracePeriodDays: rawGrace.toInt().clamp(0, 180),
      note: (json['note'] as String?) ?? '',
    );
  }
}
