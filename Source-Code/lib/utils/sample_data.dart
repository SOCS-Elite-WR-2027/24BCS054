import '../models/split_bill.dart';
import '../models/stash_goal.dart';
import '../models/transaction_item.dart';
import 'date_utils.dart';

/// Realistic Indian student fixture data generated relative to a reference date.
///
/// Used by unit tests, UI previews, and optional demo seeding.
abstract final class SampleData {
  /// Returns sample pocket money, canteen, travel, and study entries relative to [now].
  static List<TransactionItem> transactions([DateTime? now]) {
    final today = BudgetDateUtils.startOfDay(now ?? DateTime.now());
    DateTime daysAgo(int days, int hour, int minute) =>
        today.subtract(Duration(days: days)).add(Duration(hours: hour, minutes: minute));

    return <TransactionItem>[
      TransactionItem(
        id: 'tx_allowance_home',
        title: 'Pocket Money from Home',
        amountPaise: 650000, // ₹6,500
        type: TransactionType.received,
        category: 'Allowance',
        date: daysAgo(6, 9, 15),
        notes: 'Monthly UPI transfer from parents',
      ),
      TransactionItem(
        id: 'tx_travel_metro',
        title: 'Metro Card Recharge',
        amountPaise: 50000, // ₹500
        type: TransactionType.spent,
        category: 'Travel',
        date: daysAgo(5, 8, 40),
        notes: 'Campus commute pass',
      ),
      TransactionItem(
        id: 'tx_tutoring_gig',
        title: 'Weekend Tutoring Payout',
        amountPaise: 120000, // ₹1,200
        type: TransactionType.received,
        category: 'Freelance',
        date: daysAgo(4, 18, 20),
        notes: 'Physics session for Class 12 student',
      ),
      TransactionItem(
        id: 'tx_xerox_notes',
        title: 'Lab Manual & Photocopy',
        amountPaise: 18500, // ₹185
        type: TransactionType.spent,
        category: 'Study',
        date: daysAgo(3, 14, 10),
        notes: 'Semester practical prints',
      ),
      TransactionItem(
        id: 'tx_canteen_snacks',
        title: 'Chai & Samosa with Friends',
        amountPaise: 9000, // ₹90
        type: TransactionType.spent,
        category: 'Food',
        date: daysAgo(2, 16, 45),
        notes: 'Evening canteen break',
      ),
      TransactionItem(
        id: 'tx_auto_station',
        title: 'Shared Auto to Station',
        amountPaise: 6000, // ₹60
        type: TransactionType.spent,
        category: 'Travel',
        date: daysAgo(1, 19, 5),
        notes: 'Split 3 ways from gate',
      ),
      TransactionItem(
        id: 'tx_canteen_lunch',
        title: 'Canteen Thali Lunch',
        amountPaise: 11000, // ₹110
        type: TransactionType.spent,
        category: 'Food',
        date: daysAgo(0, 13, 15),
        notes: 'Veg thali + buttermilk',
      ),
    ];
  }

  /// Returns sample flexible savings stashes relative to [now].
  static List<StashGoal> stashes([DateTime? now]) {
    final today = BudgetDateUtils.startOfDay(now ?? DateTime.now());
    return <StashGoal>[
      StashGoal(
        id: 'stash_textbooks',
        name: 'Semester Textbooks',
        targetPaise: 250000, // ₹2,500
        savedPaise: 145000, // ₹1,450
        emoji: '📚',
        colorHex: 0xFF0E7490,
        deadline: today.add(const Duration(days: 20)),
        createdAt: today.subtract(const Duration(days: 12)),
        updatedAt: today.subtract(const Duration(days: 1)),
      ),
      StashGoal(
        id: 'stash_trip',
        name: 'Weekend Hostel Trip',
        targetPaise: 400000, // ₹4,000
        savedPaise: 120000, // ₹1,200
        emoji: '🎒',
        colorHex: 0xFF0F766E,
        deadline: today.add(const Duration(days: 45)),
        createdAt: today.subtract(const Duration(days: 8)),
        updatedAt: today.subtract(const Duration(days: 2)),
      ),
      StashGoal(
        id: 'stash_emergency',
        name: 'Emergency Buffer',
        targetPaise: 150000, // ₹1,500
        savedPaise: 150000, // ₹1,500 (completed)
        emoji: '🛡️',
        colorHex: 0xFF15803D,
        createdAt: today.subtract(const Duration(days: 30)),
        updatedAt: today.subtract(const Duration(days: 3)),
      ),
    ];
  }

  /// Returns sample split bills and IOUs relative to [now].
  static List<SplitBill> splits([DateTime? now]) {
    final today = BudgetDateUtils.startOfDay(now ?? DateTime.now());
    final pizzaShares = SplitBill.equalSharesPaise(75000, 3); // ₹250 each
    final cabShares = SplitBill.equalSharesPaise(42000, 3); // ₹140 each

    return <SplitBill>[
      SplitBill(
        id: 'split_hostel_pizza',
        title: 'Hostel Pizza Night',
        totalPaise: 75000, // ₹750
        paidByMe: true,
        payerName: 'You',
        date: today.subtract(const Duration(days: 2)),
        notes: '2 medium pizzas after lab exam',
        participants: <SplitParticipant>[
          SplitParticipant(
            id: 'p_self_1',
            name: 'You',
            sharePaise: pizzaShares[0],
            isPayer: true,
            isSettled: true,
          ),
          SplitParticipant(
            id: 'p_aarav',
            name: 'Aarav',
            sharePaise: pizzaShares[1],
            isSettled: true,
            settledAt: today.subtract(const Duration(days: 1)),
          ),
          SplitParticipant(
            id: 'p_meera',
            name: 'Meera',
            sharePaise: pizzaShares[2],
          ),
        ],
      ),
      SplitBill(
        id: 'split_movie_cab',
        title: 'Movie Cab Return',
        totalPaise: 42000, // ₹420
        paidByMe: false,
        payerName: 'Rohan',
        date: today.subtract(const Duration(days: 1)),
        notes: 'Late-night cab from mall',
        participants: <SplitParticipant>[
          SplitParticipant(
            id: 'p_rohan',
            name: 'Rohan',
            sharePaise: cabShares[0],
            isPayer: true,
            isSettled: true,
          ),
          SplitParticipant(
            id: 'p_self_2',
            name: 'You',
            sharePaise: cabShares[1],
          ),
          SplitParticipant(
            id: 'p_kabir',
            name: 'Kabir',
            sharePaise: cabShares[2],
            isSettled: true,
            settledAt: today,
          ),
        ],
      ),
    ];
  }
}
