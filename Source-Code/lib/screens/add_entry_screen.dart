import 'package:material_ui/material_ui.dart';

/// Calc / Add entry screen skeleton.
class AddEntryScreen extends StatelessWidget {
  const AddEntryScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Add Entry')),
        body: const Center(
          child: Text('Calculator keypad entry screen'),
        ),
      );
}
