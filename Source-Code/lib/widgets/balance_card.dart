import 'package:material_ui/material_ui.dart';

import '../utils/currency_utils.dart';

/// Hero card skeleton displaying Total Cash Available and Daily Safe-to-Spend.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    required this.totalCashPaise,
    required this.dailySafeToSpendPaise,
    super.key,
  });

  final int totalCashPaise;
  final int dailySafeToSpendPaise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total Cash Available',
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 4),
            Text(
              CurrencyUtils.formatInr(totalCashPaise),
              style: theme.textTheme.headlineLarge,
            ),
            const SizedBox(height: 12),
            Text(
              'Daily Safe-to-Spend: ${CurrencyUtils.formatInr(dailySafeToSpendPaise)}',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
