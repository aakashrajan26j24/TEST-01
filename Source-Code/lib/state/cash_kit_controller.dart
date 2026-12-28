import 'package:material_ui/material_ui.dart';

import '../core/utils/currency_formatter.dart';
import '../core/utils/readiness_calculator.dart';
import '../data/cash_kit_repository.dart';
import '../models/app_settings.dart';
import '../models/cash_reserve_entry.dart';
import '../models/checklist_item.dart';
import '../models/critical_payment.dart';
import '../models/payment_channel.dart';

/// Central offline-first state manager for Cash Kit.
class CashKitController extends ChangeNotifier {
  CashKitController(this._repository);

  final CashKitRepository _repository;

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  List<CashReserveEntry> _reserveEntries = const [];
  List<CashReserveEntry> get reserveEntries =>
      List.unmodifiable(_reserveEntries);

  List<CriticalPayment> _payments = const [];
  List<CriticalPayment> get payments => List.unmodifiable(_payments);

  List<PaymentChannel> _channels = const [];
  List<PaymentChannel> get channels => List.unmodifiable(_channels);

  List<ChecklistItem> _checklist = const [];
  List<ChecklistItem> get checklist => List.unmodifiable(_checklist);

  // Derived readiness metrics
  double get totalReserve => ReadinessCalculator.totalReserve(_reserveEntries);

  double get offlineReadyReserve =>
      ReadinessCalculator.offlineReadyReserve(_reserveEntries);

  double get goalProgress =>
      ReadinessCalculator.goalProgress(_reserveEntries, _settings);

  int get estimatedCoverageDays =>
      ReadinessCalculator.estimatedCoverageDays(_reserveEntries, _settings);

  double get urgentPaymentsTotal =>
      ReadinessCalculator.urgentPaymentsTotal(_payments);

  double get overduePaymentsTotal =>
      ReadinessCalculator.overduePaymentsTotal(_payments);

  List<CriticalPayment> topUrgentPayments({int limit = 3}) =>
      ReadinessCalculator.topUrgentPayments(_payments, limit: limit);

  double checklistCompletion({DisasterPhase? phase}) =>
      ReadinessCalculator.checklistCompletion(_checklist, phase: phase);

  int get readinessScore => ReadinessCalculator.readinessScore(
        entries: _reserveEntries,
        payments: _payments,
        checklist: _checklist,
        settings: _settings,
      );

  String formatMoney(double amount, {int decimals = 0}) =>
      CurrencyFormatter.format(
        amount,
        symbol: _settings.currencySymbol,
        currencyCode: _settings.currencyCode,
        decimals: decimals,
      );

  String formatCompactMoney(double amount) => CurrencyFormatter.formatCompact(
        amount,
        symbol: _settings.currencySymbol,
        currencyCode: _settings.currencyCode,
      );

  String generateId(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}';

  /// Loads initial snapshot (seeding defaults on first run).
  Future<void> load({DateTime? reference}) async {
    final CashKitSnapshot snapshot = await _repository.load(reference: reference);
    _applySnapshot(snapshot);
    _isLoaded = true;
    notifyListeners();
  }

  // ---- Settings ----

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    notifyListeners();
    await _repository.saveSettings(_settings);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_settings.themeMode == mode) return;
    await updateSettings(_settings.copyWith(themeMode: mode));
  }

  // ---- Cash Reserve CRUD ----

  Future<void> addReserveEntry(CashReserveEntry entry) async {
    _reserveEntries = [..._reserveEntries, entry];
    notifyListeners();
    await _repository.saveReserveEntries(_reserveEntries);
  }

  Future<void> updateReserveEntry(CashReserveEntry updated) async {
    _reserveEntries = _reserveEntries
        .map((e) => e.id == updated.id ? updated : e)
        .toList();
    notifyListeners();
    await _repository.saveReserveEntries(_reserveEntries);
  }

  Future<void> updateReserveDenominations(
    String entryId,
    Map<int, int> denominations,
  ) async {
    final double sum = ReadinessCalculator.denominationSum(denominations);
    _reserveEntries = _reserveEntries.map((entry) {
      if (entry.id != entryId) return entry;
      return entry.copyWith(
        denominations: Map<int, int>.from(denominations),
        amount: sum,
        updatedAt: DateTime.now(),
      );
    }).toList();
    notifyListeners();
    await _repository.saveReserveEntries(_reserveEntries);
  }

  Future<void> deleteReserveEntry(String id) async {
    _reserveEntries = _reserveEntries.where((e) => e.id != id).toList();
    notifyListeners();
    await _repository.saveReserveEntries(_reserveEntries);
  }

  // ---- Critical Payments CRUD ----

  Future<void> addPayment(CriticalPayment payment) async {
    _payments = [..._payments, payment];
    notifyListeners();
    await _repository.savePayments(_payments);
  }

  Future<void> updatePayment(CriticalPayment updated) async {
    _payments = _payments
        .map((p) => p.id == updated.id ? updated : p)
        .toList();
    notifyListeners();
    await _repository.savePayments(_payments);
  }

  Future<void> setPaymentStatus(String id, PaymentStatus status) async {
    _payments = _payments
        .map((p) => p.id == id ? p.copyWith(status: status) : p)
        .toList();
    notifyListeners();
    await _repository.savePayments(_payments);
  }

  Future<void> cyclePaymentStatus(String id) async {
    final int idx = _payments.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    final PaymentStatus current = _payments[idx].status;
    final PaymentStatus next = switch (current) {
      PaymentStatus.upcoming => PaymentStatus.paid,
      PaymentStatus.paid => PaymentStatus.deferred,
      PaymentStatus.deferred => PaymentStatus.upcoming,
    };
    await setPaymentStatus(id, next);
  }

  Future<void> deletePayment(String id) async {
    _payments = _payments.where((p) => p.id != id).toList();
    notifyListeners();
    await _repository.savePayments(_payments);
  }

  // ---- Payment Channels CRUD ----

  Future<void> addChannel(PaymentChannel channel) async {
    List<PaymentChannel> next = [..._channels];
    if (channel.isPrimary) {
      next = next.map((c) => c.copyWith(isPrimary: false)).toList();
    }
    next.add(channel);
    _channels = next;
    notifyListeners();
    await _repository.saveChannels(_channels);
  }

  Future<void> updateChannel(PaymentChannel updated) async {
    _channels = _channels.map((c) {
      if (c.id == updated.id) return updated;
      return updated.isPrimary ? c.copyWith(isPrimary: false) : c;
    }).toList();
    notifyListeners();
    await _repository.saveChannels(_channels);
  }

  Future<void> deleteChannel(String id) async {
    _channels = _channels.where((c) => c.id != id).toList();
    notifyListeners();
    await _repository.saveChannels(_channels);
  }

  // ---- Disaster Checklist CRUD ----

  Future<void> toggleChecklistItem(String id) async {
    _checklist = _checklist
        .map((item) => item.id == id ? item.copyWith(isDone: !item.isDone) : item)
        .toList();
    notifyListeners();
    await _repository.saveChecklist(_checklist);
  }

  Future<void> addChecklistItem(ChecklistItem item) async {
    _checklist = [..._checklist, item];
    notifyListeners();
    await _repository.saveChecklist(_checklist);
  }

  Future<void> deleteChecklistItem(String id) async {
    _checklist = _checklist.where((item) => item.id != id).toList();
    notifyListeners();
    await _repository.saveChecklist(_checklist);
  }

  Future<void> resetChecklistPhase(DisasterPhase phase) async {
    _checklist = _checklist
        .map((item) => item.phase == phase ? item.copyWith(isDone: false) : item)
        .toList();
    notifyListeners();
    await _repository.saveChecklist(_checklist);
  }

  // ---- Snapshots & Reset ----

  CashKitSnapshot get currentSnapshot => CashKitSnapshot(
        settings: _settings,
        reserveEntries: _reserveEntries,
        payments: _payments,
        channels: _channels,
        checklist: _checklist,
      );

  String exportSnapshotJson() => _repository.exportSnapshotJson(currentSnapshot);

  Future<void> importSnapshotJson(String rawJson) async {
    final CashKitSnapshot imported =
        await _repository.importSnapshotJson(rawJson);
    _applySnapshot(imported);
    notifyListeners();
  }

  Future<void> resetToDefaults({DateTime? reference}) async {
    final CashKitSnapshot starter =
        await _repository.resetToDefaults(reference: reference);
    _applySnapshot(starter);
    notifyListeners();
  }

  void _applySnapshot(CashKitSnapshot snapshot) {
    _settings = snapshot.settings;
    _reserveEntries = List<CashReserveEntry>.from(snapshot.reserveEntries);
    _payments = List<CriticalPayment>.from(snapshot.payments);
    _channels = List<PaymentChannel>.from(snapshot.channels);
    _checklist = List<ChecklistItem>.from(snapshot.checklist);
  }
}
