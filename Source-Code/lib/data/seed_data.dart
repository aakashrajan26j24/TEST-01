import '../models/app_settings.dart';
import '../models/cash_reserve_entry.dart';
import '../models/checklist_item.dart';
import '../models/critical_payment.dart';
import '../models/payment_channel.dart';

/// Deterministic starter dataset so Cash Kit is immediately useful on first run.
class SeedData {
  SeedData._();

  static AppSettings defaultSettings() {
    return const AppSettings(
      currencyCode: 'INR',
      currencySymbol: '₹',
      monthlyEssentialExpense: 25000,
      targetMonths: 3,
      householdMembers: 3,
    );
  }

  static List<CashReserveEntry> reserveEntries({DateTime? reference}) {
    final DateTime now = reference ?? DateTime.now();
    return [
      CashReserveEntry(
        id: 'res_home_safe',
        title: 'Waterproof Home Safe Cash',
        location: ReserveLocation.homeSafe,
        amount: 14500,
        category: ReserveCategory.cash,
        denominations: const {500: 14, 200: 15, 100: 30, 50: 20, 20: 20, 10: 10},
        updatedAt: now.subtract(const Duration(days: 2)),
        note: 'Mixed small notes stored in a sealed pouch.',
      ),
      CashReserveEntry(
        id: 'res_gobag',
        title: 'Evacuation Go-Bag Envelope',
        location: ReserveLocation.goBag,
        amount: 5500,
        category: ReserveCategory.cash,
        denominations: const {500: 4, 200: 5, 100: 15, 50: 16, 20: 10},
        updatedAt: now.subtract(const Duration(days: 5)),
        note: '72-hour food, water, fuel, and transit cash.',
      ),
      CashReserveEntry(
        id: 'res_vehicle',
        title: 'Vehicle Glovebox Fuel Cash',
        location: ReserveLocation.vehicle,
        amount: 2000,
        category: ReserveCategory.cash,
        denominations: const {200: 5, 100: 8, 50: 4},
        updatedAt: now.subtract(const Duration(days: 9)),
        note: 'Hidden pouch for tolls and emergency fuel.',
      ),
      CashReserveEntry(
        id: 'res_prepaid',
        title: 'Backup Prepaid Travel Card',
        location: ReserveLocation.goBag,
        amount: 6000,
        category: ReserveCategory.prepaid,
        updatedAt: now.subtract(const Duration(days: 1)),
        note: 'Works offline for POS tap where terminals have backup power.',
      ),
      CashReserveEntry(
        id: 'res_bank',
        title: 'Secondary Bank Liquid Buffer',
        location: ReserveLocation.bankLiquid,
        amount: 22000,
        category: ReserveCategory.bank,
        updatedAt: now.subtract(const Duration(days: 3)),
        note: 'Held separately from primary salary account.',
      ),
    ];
  }

  static List<CriticalPayment> criticalPayments({DateTime? reference}) {
    final DateTime now = reference ?? DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    return [
      CriticalPayment(
        id: 'pay_medicine',
        title: 'Prescription Medicine Refill',
        amount: 1450,
        dueDate: today.add(const Duration(days: 2)),
        priority: PaymentPriority.essential,
        paymentChannel: 'Cash',
        gracePeriodDays: 0,
        note: 'Buy 30-day supply before severe weather warnings.',
      ),
      CriticalPayment(
        id: 'pay_power',
        title: 'Electricity & Water Utility',
        amount: 2800,
        dueDate: today.add(const Duration(days: 4)),
        priority: PaymentPriority.essential,
        autopay: true,
        paymentChannel: 'Secondary Bank',
        gracePeriodDays: 10,
        note: 'Confirm grace period with local utility helpline during outages.',
      ),
      CriticalPayment(
        id: 'pay_rent',
        title: 'House Rent',
        amount: 12000,
        dueDate: today.add(const Duration(days: 6)),
        priority: PaymentPriority.essential,
        paymentChannel: 'Secondary Bank',
        gracePeriodDays: 5,
        note: 'Keep landlord phone number saved offline in Playbook.',
      ),
      CriticalPayment(
        id: 'pay_insurance',
        title: 'Health & Home Insurance',
        amount: 3200,
        dueDate: today.add(const Duration(days: 12)),
        priority: PaymentPriority.important,
        autopay: true,
        paymentChannel: 'Backup Card',
        gracePeriodDays: 15,
        note: 'Important to avoid policy lapse during recovery claims.',
      ),
      CriticalPayment(
        id: 'pay_fuel',
        title: 'Cooking Gas / LPG Cylinder',
        amount: 950,
        dueDate: today.subtract(const Duration(days: 1)),
        priority: PaymentPriority.important,
        paymentChannel: 'Cash',
        gracePeriodDays: 3,
        note: 'Keep cash ready for doorstep delivery.',
      ),
      CriticalPayment(
        id: 'pay_media',
        title: 'Home Streaming Subscription',
        amount: 499,
        dueDate: today.add(const Duration(days: 18)),
        priority: PaymentPriority.deferrable,
        paymentChannel: 'Mobile Wallet',
        gracePeriodDays: 7,
        note: 'Pause first if cash preservation mode is active.',
      ),
    ];
  }

  static List<PaymentChannel> paymentChannels() {
    return const [
      PaymentChannel(
        id: 'ch_cash',
        name: 'Small-Denomination Cash',
        type: ChannelType.cash,
        providerOrPhone: 'Home Safe + Go-Bag',
        worksOffline: true,
        isPrimary: true,
        backupNote: 'First resort when cellular, power, or ATM networks fail.',
      ),
      PaymentChannel(
        id: 'ch_prepaid',
        name: 'Reloadable Prepaid Card',
        type: ChannelType.card,
        providerOrPhone: 'Card ending 4821',
        worksOffline: true,
        backupNote: 'PIN written in sealed home folder; limited exposure if lost.',
      ),
      PaymentChannel(
        id: 'ch_bank',
        name: 'Secondary Savings Account',
        type: ChannelType.bank,
        providerOrPhone: 'Helpline: 1800-000-0102',
        worksOffline: false,
        backupNote: 'Separate bank network in case primary bank has an outage.',
      ),
      PaymentChannel(
        id: 'ch_wallet',
        name: 'Backup Mobile Wallet / UPI',
        type: ChannelType.mobileWallet,
        providerOrPhone: 'Offline Lite enabled',
        worksOffline: false,
        backupNote: 'Keep low balance topped up for small merchant QR payments.',
      ),
      PaymentChannel(
        id: 'ch_contact',
        name: 'Trusted Family Contact',
        type: ChannelType.trustedContact,
        providerOrPhone: '+91 98000 11223 (Out-of-area)',
        worksOffline: true,
        backupNote: 'Authorized to pay urgent bills or wire funds if stranded.',
      ),
    ];
  }

  static List<ChecklistItem> checklistItems() {
    return const [
      ChecklistItem(
        id: 'chk_b1',
        phase: DisasterPhase.before,
        title: 'Store 72-hour cash in small bills',
        detail: 'Include ₹10, ₹20, ₹50, and ₹100 notes so vendors can give change.',
        isDone: true,
      ),
      ChecklistItem(
        id: 'chk_b2',
        phase: DisasterPhase.before,
        title: 'Seal copies of IDs, policies & account numbers',
        detail: 'Keep printed copies inside a waterproof sleeve in your go-bag.',
        isDone: true,
      ),
      ChecklistItem(
        id: 'chk_b3',
        phase: DisasterPhase.before,
        title: 'Set up a secondary bank account or card',
        detail: 'Avoid relying on a single bank if regional systems go offline.',
        isDone: false,
      ),
      ChecklistItem(
        id: 'chk_b4',
        phase: DisasterPhase.before,
        title: 'Save utility & landlord grace-period contacts',
        detail: 'Write key numbers on paper and add them to Playbook channels.',
        isDone: false,
      ),
      ChecklistItem(
        id: 'chk_d1',
        phase: DisasterPhase.during,
        title: 'Switch to Essential-only spending',
        detail: 'Prioritize water, food, medicine, fuel, and safe shelter.',
        isDone: false,
      ),
      ChecklistItem(
        id: 'chk_d2',
        phase: DisasterPhase.during,
        title: 'Keep cash split across bags and adults',
        detail: 'Do not carry the entire family cash reserve in one wallet.',
        isDone: false,
      ),
      ChecklistItem(
        id: 'chk_d3',
        phase: DisasterPhase.during,
        title: 'Log every emergency cash expense & receipt',
        detail: 'Photograph or note amounts for insurance or relief claims.',
        isDone: false,
      ),
      ChecklistItem(
        id: 'chk_a1',
        phase: DisasterPhase.after,
        title: 'Check due dates & request bill grace periods',
        detail: 'Defer non-essential bills and verify autopay balances.',
        isDone: false,
      ),
      ChecklistItem(
        id: 'chk_a2',
        phase: DisasterPhase.after,
        title: 'Inspect bank statements for failed/duplicate charges',
        detail: 'Dispute unauthorized or jammed-ATM debits promptly.',
        isDone: false,
      ),
      ChecklistItem(
        id: 'chk_a3',
        phase: DisasterPhase.after,
        title: 'Replenish go-bag cash & small denominations',
        detail: 'Rebuild envelopes back to your target coverage days.',
        isDone: false,
      ),
    ];
  }
}
