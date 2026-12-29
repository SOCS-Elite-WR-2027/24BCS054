import 'package:material_ui/material_ui.dart';

import '../widgets/balance_card.dart';

/// Dashboard screen skeleton for BudgetFlow.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('BudgetFlow')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            BalanceCard(totalCashPaise: 0, dailySafeToSpendPaise: 0),
          ],
        ),
      );
}
