import 'dart:convert';

import '../core/constants/app_constants.dart';
import '../models/app_settings.dart';
import '../models/cash_reserve_entry.dart';
import '../models/checklist_item.dart';
import '../models/critical_payment.dart';
import '../models/payment_channel.dart';
import 'local_storage_service.dart';
import 'seed_data.dart';

/// Complete offline snapshot of all Cash Kit collections.
class CashKitSnapshot {
  const CashKitSnapshot({
    required this.settings,
    required this.reserveEntries,
    required this.payments,
    required this.channels,
    required this.checklist,
  });

  final AppSettings settings;
  final List<CashReserveEntry> reserveEntries;
  final List<CriticalPayment> payments;
  final List<PaymentChannel> channels;
  final List<ChecklistItem> checklist;
}

/// Offline repository coordinating JSON persistence, snapshots, and resets.
class CashKitRepository {
  CashKitRepository(this._storage);

  static const int snapshotVersion = 1;

  final LocalStorageService _storage;

  /// Loads persisted state, seeding realistic starter data on first launch.
  Future<CashKitSnapshot> load({DateTime? reference}) async {
    final bool seeded = await _storage.readBool(AppConstants.storageKeySeeded);
    if (!seeded) {
      final CashKitSnapshot starter = _buildStarterSnapshot(reference: reference);
      await saveAll(starter);
      await _storage.writeBool(AppConstants.storageKeySeeded, true);
      return starter;
    }

    final AppSettings settings = await _loadSettings();
    final List<CashReserveEntry> reserve = await _loadList(
      AppConstants.storageKeyReserve,
      CashReserveEntry.fromJson,
    );
    final List<CriticalPayment> payments = await _loadList(
      AppConstants.storageKeyPayments,
      CriticalPayment.fromJson,
    );
    final List<PaymentChannel> channels = await _loadList(
      AppConstants.storageKeyChannels,
      PaymentChannel.fromJson,
    );
    final List<ChecklistItem> checklist = await _loadList(
      AppConstants.storageKeyChecklist,
      ChecklistItem.fromJson,
    );

    return CashKitSnapshot(
      settings: settings,
      reserveEntries: reserve,
      payments: payments,
      channels: channels,
      checklist: checklist,
    );
  }

  Future<void> saveAll(CashKitSnapshot snapshot) async {
    await saveSettings(snapshot.settings);
    await saveReserveEntries(snapshot.reserveEntries);
    await savePayments(snapshot.payments);
    await saveChannels(snapshot.channels);
    await saveChecklist(snapshot.checklist);
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _storage.writeString(
      AppConstants.storageKeySettings,
      jsonEncode(settings.toJson()),
    );
  }

  Future<void> saveReserveEntries(List<CashReserveEntry> entries) async {
    await _storage.writeString(
      AppConstants.storageKeyReserve,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> savePayments(List<CriticalPayment> payments) async {
    await _storage.writeString(
      AppConstants.storageKeyPayments,
      jsonEncode(payments.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> saveChannels(List<PaymentChannel> channels) async {
    await _storage.writeString(
      AppConstants.storageKeyChannels,
      jsonEncode(channels.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> saveChecklist(List<ChecklistItem> items) async {
    await _storage.writeString(
      AppConstants.storageKeyChecklist,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  /// Serializes the entire Cash Kit state as a pretty-printed JSON string.
  String exportSnapshotJson(CashKitSnapshot snapshot) {
    final Map<String, dynamic> payload = {
      'app': AppConstants.appName,
      'snapshotVersion': snapshotVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': snapshot.settings.toJson(),
      'reserveEntries': snapshot.reserveEntries.map((e) => e.toJson()).toList(),
      'payments': snapshot.payments.map((e) => e.toJson()).toList(),
      'channels': snapshot.channels.map((e) => e.toJson()).toList(),
      'checklist': snapshot.checklist.map((e) => e.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Validates, parses, and persists a JSON snapshot string.
  ///
  /// Throws a [FormatException] when the payload is malformed or missing
  /// required Cash Kit sections.
  Future<CashKitSnapshot> importSnapshotJson(String rawJson) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException {
      throw const FormatException('Backup text is not valid JSON.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup root must be a JSON object.');
    }

    final Object? settingsRaw = decoded['settings'];
    final Object? reserveRaw = decoded['reserveEntries'];
    final Object? paymentsRaw = decoded['payments'];
    final Object? channelsRaw = decoded['channels'];
    final Object? checklistRaw = decoded['checklist'];

    if (settingsRaw is! Map<String, dynamic>) {
      throw const FormatException('Backup is missing a valid "settings" object.');
    }
    if (reserveRaw is! List ||
        paymentsRaw is! List ||
        channelsRaw is! List ||
        checklistRaw is! List) {
      throw const FormatException(
        'Backup must contain reserveEntries, payments, channels, and checklist arrays.',
      );
    }

    final CashKitSnapshot snapshot = CashKitSnapshot(
      settings: AppSettings.fromJson(settingsRaw),
      reserveEntries: _parseMapList(reserveRaw, CashReserveEntry.fromJson, 'reserveEntries'),
      payments: _parseMapList(paymentsRaw, CriticalPayment.fromJson, 'payments'),
      channels: _parseMapList(channelsRaw, PaymentChannel.fromJson, 'channels'),
      checklist: _parseMapList(checklistRaw, ChecklistItem.fromJson, 'checklist'),
    );

    await saveAll(snapshot);
    await _storage.writeBool(AppConstants.storageKeySeeded, true);
    return snapshot;
  }

  /// Restores starter sample data and persists it immediately.
  Future<CashKitSnapshot> resetToDefaults({DateTime? reference}) async {
    final CashKitSnapshot starter = _buildStarterSnapshot(reference: reference);
    await saveAll(starter);
    await _storage.writeBool(AppConstants.storageKeySeeded, true);
    return starter;
  }

  CashKitSnapshot _buildStarterSnapshot({DateTime? reference}) {
    return CashKitSnapshot(
      settings: SeedData.defaultSettings(),
      reserveEntries: SeedData.reserveEntries(reference: reference),
      payments: SeedData.criticalPayments(reference: reference),
      channels: SeedData.paymentChannels(),
      checklist: SeedData.checklistItems(),
    );
  }

  Future<AppSettings> _loadSettings() async {
    final String? raw = await _storage.readString(AppConstants.storageKeySettings);
    if (raw == null || raw.isEmpty) {
      return SeedData.defaultSettings();
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSettings.fromJson(decoded);
      }
    } on FormatException {
      // Fall back to defaults if local storage contains corrupted data.
    }
    return SeedData.defaultSettings();
  }

  Future<List<T>> _loadList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final String? raw = await _storage.readString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(fromJson)
            .toList();
      }
    } on FormatException {
      // Return empty collection if persisted JSON is corrupted.
    }
    return [];
  }

  List<T> _parseMapList<T>(
    List<dynamic> rawList,
    T Function(Map<String, dynamic>) fromJson,
    String fieldName,
  ) {
    final List<T> items = [];
    for (final Object? entry in rawList) {
      if (entry is! Map<String, dynamic>) {
        throw FormatException('Invalid item inside "$fieldName".');
      }
      items.add(fromJson(entry));
    }
    return items;
  }
}
