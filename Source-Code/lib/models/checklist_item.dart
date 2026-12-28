/// Phase of a disaster response cash readiness playbook.
enum DisasterPhase {
  before('Before'),
  during('During'),
  after('After');

  const DisasterPhase(this.label);
  final String label;

  static DisasterPhase fromName(String? value) {
    return DisasterPhase.values.firstWhere(
      (p) => p.name == value,
      orElse: () => DisasterPhase.before,
    );
  }
}

/// An actionable cash/payment checklist item for a disaster phase.
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.phase,
    required this.title,
    this.detail = '',
    this.isDone = false,
  });

  final String id;
  final DisasterPhase phase;
  final String title;
  final String detail;
  final bool isDone;

  ChecklistItem copyWith({
    String? id,
    DisasterPhase? phase,
    String? title,
    String? detail,
    bool? isDone,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      phase: phase ?? this.phase,
      title: title ?? this.title,
      detail: detail ?? this.detail,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phase': phase.name,
      'title': title,
      'detail': detail,
      'isDone': isDone,
    };
  }

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: (json['id'] as String?) ?? '',
      phase: DisasterPhase.fromName(json['phase'] as String?),
      title: (json['title'] as String?) ?? 'Checklist Item',
      detail: (json['detail'] as String?) ?? '',
      isDone: (json['isDone'] as bool?) ?? false,
    );
  }
}
