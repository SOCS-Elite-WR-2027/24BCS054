import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rainwater_calculator/models/smart_alert.dart';
import 'package:rainwater_calculator/models/split_bill.dart';
import 'package:rainwater_calculator/models/stash_goal.dart';
import 'package:rainwater_calculator/models/transaction_item.dart';
import 'package:rainwater_calculator/providers/budget_provider.dart';
import 'package:rainwater_calculator/services/storage_service.dart';
import 'package:rainwater_calculator/widgets/keypad_widget.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('SplitBill.equalSharesPaise', () {
    test('distributes remainder paise so shares always sum exactly to total', () {
      final shares100 = SplitBill.equalSharesPaise(10000, 3); // ₹100 / 3
      expect(shares100, <int>[3334, 3333, 3333]);
      expect(shares100.reduce((a, b) => a + b), 10000);

      final shares1 = SplitBill.equalSharesPaise(100, 3); // ₹1 / 3
      expect(shares1, <int>[34, 33, 33]);
      expect(shares1.reduce((a, b) => a + b), 100);

      final shares750 = SplitBill.equalSharesPaise(75000, 3); // ₹750 / 3
      expect(shares750, <int>[25000, 25000, 25000]);
    });

    test('returns empty list for non-positive participant counts', () {
      expect(SplitBill.equalSharesPaise(5000, 0), isEmpty);
      expect(SplitBill.equalSharesPaise(5000, -2), isEmpty);
    });
  });

  group('CalculatorExpression.evaluateToPaise', () {
    test('evaluates chained + and - expressions in integer paise', () {
      expect(CalculatorExpression.evaluateToPaise('120+45.50-15.25'), 15025);
      expect(CalculatorExpression.evaluateToPaise('100+'), 10000);
      expect(CalculatorExpression.evaluateToPaise(''), isNull);
      expect(CalculatorExpression.evaluateToPaise('12+abc'), isNull);
    });
  });

  group('BudgetProvider Safe-to-Spend, IOUs, Stashes & Alerts', () {
    test('computes totals and Daily Safe-to-Spend accurately for fixed dates', () {
      final fixedNow = DateTime(2026, 12, 29, 12, 0); // 3 days left (29, 30, 31)
      final provider = BudgetProvider(
        cycleEndDate: DateTime(2026, 12, 31),
      );

      expect(
        provider.addTransaction(
          TransactionItem(
            id: 'tx_1',
            title: 'Allowance',
            amountPaise: 300000, // ₹3,000
            type: TransactionType.received,
            category: 'Allowance',
            date: fixedNow,
          ),
        ),
        isTrue,
      );
      expect(
        provider.addTransaction(
          TransactionItem(
            id: 'tx_2',
            title: 'Canteen Lunch',
            amountPaise: 30000, // ₹300
            type: TransactionType.spent,
            category: 'Food',
            date: fixedNow,
          ),
        ),
        isTrue,
      );

      // Invalid / duplicate entries rejected
      expect(
        provider.addTransaction(
          TransactionItem(
            id: 'tx_2',
            title: 'Duplicate',
            amountPaise: 1000,
            type: TransactionType.spent,
            category: 'Food',
            date: fixedNow,
          ),
        ),
        isFalse,
      );
      expect(
        provider.addTransaction(
          TransactionItem(
            id: 'tx_zero',
            title: 'Zero',
            amountPaise: 0,
            type: TransactionType.spent,
            category: 'Food',
            date: fixedNow,
          ),
        ),
        isFalse,
      );

      expect(provider.totalReceivedPaise, 300000);
      expect(provider.totalSpentPaise, 30000);
      expect(provider.totalCashPaise, 270000); // ₹2,700
      expect(provider.remainingCycleDays(now: fixedNow), 3);
      expect(provider.dailySafeToSpendPaise(now: fixedNow), 90000); // ₹900/day
      expect(provider.spentTodayPaise(now: fixedNow), 30000);
      expect(provider.remainingTodaySafePaise(now: fixedNow), 60000); // ₹600 left today
    });

    test('rolls default cycle end date forward across month-end rollover', () {
      final provider = BudgetProvider();
      var notified = 0;
      provider.addListener(() => notified++);

      final nextMonth = DateTime(2027, 2, 10);
      provider.refreshForCalendarDay(now: nextMonth);

      expect(notified, 1);
      expect(provider.cycleEndDate, DateTime(2027, 2, 28));
    });

    test('tracks stash deposits, prevents overdrafts, and triggers milestone alerts', () {
      final provider = BudgetProvider();
      final stash = StashGoal(
        id: 'st_1',
        name: 'Exam Fees',
        targetPaise: 100000, // ₹1,000
        savedPaise: 40000, // ₹400
        emoji: '📝',
      );
      provider.saveStash(stash);

      expect(provider.adjustStashBalance('st_1', -50000), isFalse); // overdraft blocked
      expect(provider.adjustStashBalance('st_1', 20000), isTrue); // ₹600 (60%)
      expect(provider.totalStashedPaise, 60000);

      final halfAlerts = provider.generateSmartAlerts();
      expect(
        halfAlerts.any((a) => a.kind == SmartAlertKind.stashMilestone),
        isTrue,
      );

      expect(provider.adjustStashBalance('st_1', 40000), isTrue); // ₹1,000 (100%)
      expect(provider.stashes.first.isCompleted, isTrue);
    });

    test('tracks IOUs and updates totals when marked settled', () {
      final provider = BudgetProvider();
      provider.saveSplitBill(
        SplitBill(
          id: 'sp_1',
          title: 'Hostel Pizza',
          totalPaise: 60000,
          paidByMe: true,
          date: DateTime(2026, 12, 28),
          participants: const <SplitParticipant>[
            SplitParticipant(id: 'p1', name: 'You', sharePaise: 30000, isPayer: true, isSettled: true),
            SplitParticipant(id: 'p2', name: 'Aarav', sharePaise: 30000),
          ],
        ),
      );
      provider.saveSplitBill(
        SplitBill(
          id: 'sp_2',
          title: 'Auto Fare',
          totalPaise: 20000,
          paidByMe: false,
          payerName: 'Rohan',
          date: DateTime(2026, 12, 29),
          participants: const <SplitParticipant>[
            SplitParticipant(id: 'p3', name: 'Rohan', sharePaise: 10000, isPayer: true, isSettled: true),
            SplitParticipant(id: 'p4', name: 'You', sharePaise: 10000),
          ],
        ),
      );

      expect(provider.owedToMePaise, 30000);
      expect(provider.iOwePaise, 10000);
      expect(provider.pendingSplitCount, 2);

      provider.toggleSplitBillSettled('sp_1');
      expect(provider.owedToMePaise, 0);
      expect(provider.pendingSplitCount, 1);
      expect(provider.settledSplitCount, 1);
    });

    test('StorageService recovers safely from corrupt JSON payloads', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        StorageService.transactionsKey: '{not valid json',
      });
      final storage = StorageService();
      final snapshot = await storage.loadAll();

      expect(snapshot.hadReadError, isTrue);
      expect(snapshot.transactions, isEmpty);
    });
  });
}
