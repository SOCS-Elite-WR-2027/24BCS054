import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/providers/budget_provider.dart';

Widget _buildTestApp() => MultiProvider(
      providers: [
        ChangeNotifierProvider<BudgetProvider>(
          create: (_) => BudgetProvider(),
        ),
      ],
      child: const BudgetFlowApp(),
    );

void main() {
  testWidgets('BudgetFlow shell renders 5 bottom navigation tabs',
      (tester) async {
    await tester.pumpWidget(_buildTestApp());

    expect(find.text('BudgetFlow'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Track'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Goals'), findsOneWidget);
    expect(find.text('Alerts'), findsOneWidget);

    await tester.tap(find.text('Track'));
    await tester.pumpAndSettle();
    expect(find.text('No transactions recorded yet.'), findsOneWidget);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Add Entry'), findsOneWidget);

    await tester.tap(find.text('Goals'));
    await tester.pumpAndSettle();
    expect(find.text('Goals & Stashes'), findsOneWidget);

    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('All clear — no smart alerts right now.'), findsOneWidget);
  });

  testWidgets('Named route opens Split Bill screen', (tester) async {
    await tester.pumpWidget(_buildTestApp());

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed(BudgetFlowApp.splitBillRoute);
    await tester.pumpAndSettle();

    expect(find.text('Split Bill & IOUs'), findsOneWidget);
  });
}
