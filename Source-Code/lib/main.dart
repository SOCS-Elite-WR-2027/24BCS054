import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/budget_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<BudgetProvider>(
          create: (_) => BudgetProvider()..loadFromStorage(),
        ),
      ],
      child: const BudgetFlowApp(),
    ),
  );
}
