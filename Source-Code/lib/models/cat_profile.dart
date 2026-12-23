import '../core/constants/app_constants.dart';

class CatProfile {
  const CatProfile({
    required this.id,
    required this.name,
    required this.ageYears,
    required this.isIndoor,
    required this.targetPlayMinutesPerDay,
    required this.targetMealsPerDay,
    required this.targetLitterVisitsPerDay,
    required this.onboardingCompleted,
    this.weightKg,
  });

  final String id;
  final String name;
  final int ageYears;
  final double? weightKg;
  final bool isIndoor;
  final int targetPlayMinutesPerDay;
  final int targetMealsPerDay;
  final int targetLitterVisitsPerDay;
  final bool onboardingCompleted;

  factory CatProfile.initial() {
    return const CatProfile(
      id: 'primary_cat',
      name: '',
      ageYears: 2,
      isIndoor: true,
      targetPlayMinutesPerDay: AppConstants.defaultPlayMinutes,
      targetMealsPerDay: AppConstants.defaultMealsPerDay,
      targetLitterVisitsPerDay: AppConstants.defaultLitterVisitsPerDay,
      onboardingCompleted: false,
    );
  }

  CatProfile copyWith({
    String? id,
    String? name,
    int? ageYears,
    double? weightKg,
    bool clearWeight = false,
    bool? isIndoor,
    int? targetPlayMinutesPerDay,
    int? targetMealsPerDay,
    int? targetLitterVisitsPerDay,
    bool? onboardingCompleted,
  }) {
    return CatProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      ageYears: ageYears ?? this.ageYears,
      weightKg: clearWeight ? null : (weightKg ?? this.weightKg),
      isIndoor: isIndoor ?? this.isIndoor,
      targetPlayMinutesPerDay:
          targetPlayMinutesPerDay ?? this.targetPlayMinutesPerDay,
      targetMealsPerDay: targetMealsPerDay ?? this.targetMealsPerDay,
      targetLitterVisitsPerDay:
          targetLitterVisitsPerDay ?? this.targetLitterVisitsPerDay,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'ageYears': ageYears,
      'weightKg': weightKg,
      'isIndoor': isIndoor,
      'targetPlayMinutesPerDay': targetPlayMinutesPerDay,
      'targetMealsPerDay': targetMealsPerDay,
      'targetLitterVisitsPerDay': targetLitterVisitsPerDay,
      'onboardingCompleted': onboardingCompleted,
    };
  }

  factory CatProfile.fromJson(Map<String, dynamic> json) {
    final rawWeight = json['weightKg'];
    return CatProfile(
      id: (json['id'] as String?) ?? 'primary_cat',
      name: (json['name'] as String?) ?? '',
      ageYears: (json['ageYears'] as num?)?.toInt() ?? 2,
      weightKg: rawWeight is num ? rawWeight.toDouble() : null,
      isIndoor: (json['isIndoor'] as bool?) ?? true,
      targetPlayMinutesPerDay:
          (json['targetPlayMinutesPerDay'] as num?)?.toInt() ??
              AppConstants.defaultPlayMinutes,
      targetMealsPerDay: (json['targetMealsPerDay'] as num?)?.toInt() ??
          AppConstants.defaultMealsPerDay,
      targetLitterVisitsPerDay:
          (json['targetLitterVisitsPerDay'] as num?)?.toInt() ??
              AppConstants.defaultLitterVisitsPerDay,
      onboardingCompleted: (json['onboardingCompleted'] as bool?) ?? false,
    );
  }
}
