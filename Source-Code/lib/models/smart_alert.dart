/// Category of rule-based smart alert derived offline from [BudgetProvider].
enum SmartAlertKind {
  lowDailySafe,
  lowCash,
  highCategory,
  pendingIou,
  stashMilestone,
}

/// Visual severity for smart alert cards.
enum SmartAlertSeverity {
  critical,
  warning,
  info,
  success,
}

/// An offline-computed student budget alert or milestone celebration.
class SmartAlert {
  const SmartAlert({
    required this.id,
    required this.kind,
    required this.severity,
    required this.title,
    required this.message,
    this.isDismissed = false,
    this.route,
    this.actionLabel,
  });

  final String id;
  final SmartAlertKind kind;
  final SmartAlertSeverity severity;
  final String title;
  final String message;
  final bool isDismissed;
  final String? route;
  final String? actionLabel;
}
