import 'package:material_ui/material_ui.dart';

/// Skeleton keypad widget for the Calc / Add entry screen.
class KeypadWidget extends StatelessWidget {
  const KeypadWidget({
    required this.onKeyPressed,
    super.key,
  });

  final ValueChanged<String> onKeyPressed;

  static const List<String> _keys = <String>[
    '7', '8', '9', '÷',
    '4', '5', '6', '×',
    '1', '2', '3', '-',
    'C', '0', '.', '+',
  ];

  @override
  Widget build(BuildContext context) => GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _keys.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.5,
        ),
        itemBuilder: (context, index) {
          final keyLabel = _keys[index];
          return OutlinedButton(
            onPressed: () => onKeyPressed(keyLabel),
            child: Text(keyLabel),
          );
        },
      );
}
