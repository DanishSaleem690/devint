class MatchAnalysisModel {
  const MatchAnalysisModel({
    required this.matchPercentage,
    required this.missingSkills,
    required this.recommendations,
    required this.matchedSkills,
  });

  final int matchPercentage;
  final List<String> missingSkills;
  final List<String> recommendations;
  final List<String> matchedSkills;

  factory MatchAnalysisModel.fromJson(Map<String, dynamic> json) {
    return MatchAnalysisModel(
      matchPercentage: json['matchPercentage'] as int? ?? 0,
      missingSkills: List<String>.from(json['missingSkills'] ?? []),
      recommendations: List<String>.from(json['recommendations'] ?? []),
      matchedSkills: List<String>.from(json['matchedSkills'] ?? []),
    );
  }
}
