import 'package:material_ui/material_ui.dart';

/// Shared bill splitting and IOU tracking screen skeleton.
class SplitBillScreen extends StatelessWidget {
  const SplitBillScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Split Bill & IOUs')),
        body: const Center(
          child: Text('No split bills yet.'),
        ),
      );
}
