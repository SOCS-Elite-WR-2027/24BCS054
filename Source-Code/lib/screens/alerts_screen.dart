import 'package:material_ui/material_ui.dart';

/// Smart alerts screen skeleton.
class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Alerts')),
        body: const Center(
          child: Text('All clear — no smart alerts right now.'),
        ),
      );
}
