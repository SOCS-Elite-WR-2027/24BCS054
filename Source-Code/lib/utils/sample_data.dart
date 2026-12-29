import '../models/split_bill.dart';
import '../models/stash_goal.dart';
import '../models/transaction_item.dart';

/// Optional seed fixtures for tests and previews (not auto-loaded in production).
abstract final class SampleData {
  static List<TransactionItem> transactions(DateTime now) => <TransactionItem>[
        TransactionItem(
          id: 'tx_sample_1',
          type: TransactionType.received,
          amountPaise: 500000,
          category: 'Allowance',
          occurredAt: now,
          createdAt: now,
          note: 'Monthly pocket money',
        ),
        TransactionItem(
          id: 'tx_sample_2',
          type: TransactionType.spent,
          amountPaise: 12000,
          category: 'Food',
          occurredAt: now,
          createdAt: now,
          note: 'Canteen lunch',
        ),
      ];

  static List<StashGoal> stashes(DateTime now) => <StashGoal>[
        StashGoal(
          id: 'stash_sample_1',
          name: 'Textbooks',
          targetPaise: 250000,
          savedPaise: 75000,
          createdAt: now,
          updatedAt: now,
        ),
      ];

  static List<SplitBill> splits(DateTime now) => <SplitBill>[
        SplitBill(
          id: 'split_sample_1',
          title: 'Hostel Pizza',
          totalPaise: 60000,
          splitMode: SplitMode.equal,
          paidBySelf: true,
          payerName: 'You',
          participants: const <SplitParticipant>[
            SplitParticipant(
              id: 'p_self',
              name: 'You',
              sharePaise: 30000,
              isPayer: true,
              isSettled: true,
            ),
            SplitParticipant(
              id: 'p_friend',
              name: 'Aarav',
              sharePaise: 30000,
            ),
          ],
          occurredAt: now,
        ),
      ];
}
