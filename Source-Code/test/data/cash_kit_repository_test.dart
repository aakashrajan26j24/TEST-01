import 'package:cash_kit/data/cash_kit_repository.dart';
import 'package:cash_kit/data/local_storage_service.dart';
import 'package:cash_kit/models/app_settings.dart';
import 'package:cash_kit/models/cash_reserve_entry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final DateTime ref = DateTime(2026, 12, 28);

  group('CashKitRepository', () {
    late InMemoryLocalStorage storage;
    late CashKitRepository repo;

    setUp(() {
      storage = InMemoryLocalStorage();
      repo = CashKitRepository(storage);
    });

    test('seeds starter data on first load and persists subsequent changes', () async {
      final first = await repo.load(reference: ref);
      expect(first.reserveEntries.length, 5);
      expect(first.payments.length, 6);
      expect(first.channels.length, 5);
      expect(first.checklist.length, 10);

      final updatedSettings = first.settings.copyWith(
        currencyCode: 'USD',
        currencySymbol: r'$',
        themeMode: ThemeMode.dark,
      );
      await repo.saveSettings(updatedSettings);
      await repo.saveReserveEntries([
        CashReserveEntry(
          id: 'custom_1',
          title: 'Emergency Envelope',
          location: ReserveLocation.goBag,
          amount: 1200,
          category: ReserveCategory.cash,
          updatedAt: ref,
        ),
      ]);

      final reloaded = await repo.load(reference: ref);
      expect(reloaded.settings, updatedSettings);
      expect(reloaded.reserveEntries.length, 1);
      expect(reloaded.reserveEntries.first.id, 'custom_1');
      expect(reloaded.reserveEntries.first.amount, 1200);
    });

    test('exports and re-imports valid JSON snapshots accurately', () async {
      final initial = await repo.load(reference: ref);
      final String exported = repo.exportSnapshotJson(initial);

      final freshStorage = InMemoryLocalStorage();
      final freshRepo = CashKitRepository(freshStorage);
      final imported = await freshRepo.importSnapshotJson(exported);

      expect(imported.reserveEntries.length, initial.reserveEntries.length);
      expect(imported.payments.length, initial.payments.length);
      expect(imported.channels.length, initial.channels.length);
      expect(imported.checklist.length, initial.checklist.length);

      final loadedAfterImport = await freshRepo.load(reference: ref);
      expect(loadedAfterImport.settings.currencyCode, initial.settings.currencyCode);
      expect(loadedAfterImport.reserveEntries.first.title, initial.reserveEntries.first.title);
    });

    test('throws FormatException for invalid snapshot JSON', () async {
      await expectLater(
        repo.importSnapshotJson('not json'),
        throwsA(isA<FormatException>()),
      );
      await expectLater(
        repo.importSnapshotJson('{"settings": {}}'),
        throwsA(isA<FormatException>()),
      );
      await expectLater(
        repo.importSnapshotJson(
          '{"settings": {}, "reserveEntries": ["bad"], "payments": [], "channels": [], "checklist": []}',
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('resetToDefaults restores starter collections', () async {
      await repo.load(reference: ref);
      await repo.saveSettings(const AppSettings(currencyCode: 'EUR', currencySymbol: '€'));
      await repo.saveReserveEntries(const []);

      final reset = await repo.resetToDefaults(reference: ref);
      expect(reset.settings.currencyCode, 'INR');
      expect(reset.reserveEntries.length, 5);
    });
  });
}
