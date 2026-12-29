import 'package:material_ui/material_ui.dart';

/// Flexible savings stashes / goals screen skeleton.
class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Goals & Stashes')),
        body: const Center(
          child: Text('No savings stashes yet.'),
        ),
      );
}
