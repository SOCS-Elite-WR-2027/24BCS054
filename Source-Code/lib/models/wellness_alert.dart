enum AlertSeverity {
  info('Note'),
  watch('Monitor'),
  urgent('Contact Vet');

  const AlertSeverity(this.label);
  final String label;
}

enum AlertMetricType {
  play('Play'),
  feeding('Feeding'),
  litter('Litter'),
  symptom('Symptom');

  const AlertMetricType(this.label);
  final String label;
}

class WellnessAlert {
  const WellnessAlert({
    required this.id,
    required this.metricType,
    required this.severity,
    required this.title,
    required this.explanation,
    required this.recommendedStep,
    required this.detectedAt,
    this.baselineLabel,
    this.recentLabel,
    this.acknowledged = false,
  });

  final String id;
  final AlertMetricType metricType;
  final AlertSeverity severity;
  final String title;
  final String explanation;
  final String? baselineLabel;
  final String? recentLabel;
  final String recommendedStep;
  final DateTime detectedAt;
  final bool acknowledged;

  bool get isActionable =>
      severity == AlertSeverity.urgent || severity == AlertSeverity.watch;

  WellnessAlert copyWith({
    bool? acknowledged,
  }) {
    return WellnessAlert(
      id: id,
      metricType: metricType,
      severity: severity,
      title: title,
      explanation: explanation,
      baselineLabel: baselineLabel,
      recentLabel: recentLabel,
      recommendedStep: recommendedStep,
      detectedAt: detectedAt,
      acknowledged: acknowledged ?? this.acknowledged,
    );
  }
}
