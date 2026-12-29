import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import '../utils/currency_utils.dart';

/// Pure integer-paise evaluator supporting `+` and `-` expressions.
///
/// Designed for quick student expense entry without floating-point drift.
abstract final class CalculatorExpression {
  /// Evaluates a `+` / `-` expression string into integer paise.
  ///
  /// Returns `null` when the expression is empty or malformed. Trailing
  /// operators (e.g., `"120+"`) are ignored while typing so live previews stay
  /// responsive.
  static int? evaluateToPaise(String expression) {
    final cleaned = expression.replaceAll(' ', '').trim();
    if (cleaned.isEmpty) return null;

    var index = 0;
    var sign = 1;
    var totalPaise = 0;
    var sawNumber = false;

    while (index < cleaned.length) {
      final ch = cleaned[index];
      if (ch == '+' || ch == '-') {
        sign = ch == '-' ? -1 : 1;
        index++;
        continue;
      }

      final start = index;
      while (index < cleaned.length &&
          cleaned[index] != '+' &&
          cleaned[index] != '-') {
        index++;
      }
      final token = cleaned.substring(start, index);
      final parsed = CurrencyUtils.parseRupeesToPaise(token);
      if (parsed == null) return null;
      totalPaise += sign * parsed;
      sawNumber = true;
      sign = 1;
    }

    return sawNumber ? totalPaise : null;
  }

  /// Formats integer [paise] back into a clean editable expression string.
  static String paiseToEditable(int paise) {
    final isNeg = paise < 0;
    final absPaise = paise.abs();
    final rupees = absPaise ~/ 100;
    final rem = absPaise % 100;
    final prefix = isNeg ? '-' : '';
    if (rem == 0) return '$prefix$rupees';
    return '$prefix$rupees.${rem.toString().padLeft(2, '0')}';
  }
}

/// Custom calculator keypad supporting digits, decimals, `+`, `-`, `=`, `C`,
/// and backspace for rapid offline expense entry.
class KeypadWidget extends StatelessWidget {
  const KeypadWidget({
    required this.onKeyPressed,
    this.accentColor,
    super.key,
  });

  final ValueChanged<String> onKeyPressed;
  final Color? accentColor;

  static const String clearKey = 'C';
  static const String backspaceKey = '⌫';
  static const String equalsKey = '=';

  static const List<List<String>> _rows = <List<String>>[
    <String>['7', '8', '9', backspaceKey],
    <String>['4', '5', '6', '-'],
    <String>['1', '2', '3', '+'],
    <String>[clearKey, '0', '.', equalsKey],
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.budgetColors;
    final highlight = accentColor ?? colors.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < _rows.length; r++) ...[
          if (r > 0) const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (var c = 0; c < _rows[r].length; c++) ...[
                if (c > 0) const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _KeypadButton(
                    label: _rows[r][c],
                    highlight: highlight,
                    theme: theme,
                    colors: colors,
                    onTap: () => onKeyPressed(_rows[r][c]),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.label,
    required this.highlight,
    required this.theme,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final Color highlight;
  final ThemeData theme;
  final BudgetColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isEquals = label == KeypadWidget.equalsKey;
    final isClear = label == KeypadWidget.clearKey;
    final isBackspace = label == KeypadWidget.backspaceKey;
    final isOperator = label == '+' || label == '-';

    final Color bg;
    final Color fg;
    final BorderSide side;

    if (isEquals) {
      bg = highlight;
      fg = Colors.white;
      side = BorderSide.none;
    } else if (isClear) {
      bg = colors.dangerContainer;
      fg = colors.danger;
      side = BorderSide.none;
    } else if (isOperator) {
      bg = highlight.withValues(alpha: 0.14);
      fg = highlight;
      side = BorderSide(color: highlight.withValues(alpha: 0.35));
    } else if (isBackspace) {
      bg = colors.cardMuted;
      fg = colors.text;
      side = BorderSide(color: colors.border);
    } else {
      bg = colors.card;
      fg = colors.text;
      side = BorderSide(color: colors.border);
    }

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.button,
        side: side,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 54,
          child: Center(
            child: isBackspace
                ? Icon(Icons.backspace_outlined, size: 20, color: fg)
                : Text(
                    label,
                    style: BudgetFlowTheme.currencyStyle(
                      theme.textTheme.titleLarge?.copyWith(
                        color: fg,
                        fontWeight: isOperator || isEquals || isClear
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
