import 'package:material_ui/material_ui.dart';

/// Transaction ledger screen skeleton.
class TrackScreen extends StatelessWidget {
  const TrackScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Track')),
        body: const Center(
          child: Text('No transactions recorded yet.'),
        ),
      );
}
