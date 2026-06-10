import 'dart:convert';
import 'dart:typed_data';

import 'package:devinterview_ai/core/constants/app_constants.dart';
import 'package:devinterview_ai/models/interview_question_model.dart';
import 'package:devinterview_ai/models/match_analysis_model.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AiService {
  AiService() : _model = GenerativeModel(
          model: AppConstants.geminiModel,
          apiKey: AppConstants.geminiApiKey,
        );

  final GenerativeModel _model;

  void _ensureApiKey() {
    if (AppConstants.geminiApiKey == 'YOUR_GEMINI_API_KEY' ||
        AppConstants.geminiApiKey.isEmpty) {
      throw Exception(
        'Gemini API key not configured. Set GEMINI_API_KEY via --dart-define.',
      );
    }
  }

  Future<Map<String, dynamic>> _generateJson(String prompt) async {
    _ensureApiKey();
    final response = await _model.generateContent([
      Content.text(
        '$prompt\n\nRespond ONLY with valid JSON. No markdown, no code fences.',
      ),
    ]);
    final text = response.text?.trim() ?? '{}';
    final cleaned = text
        .replaceAll(RegExp(r'^```json\s*'), '')
        .replaceAll(RegExp(r'^```\s*'), '')
        .replaceAll(RegExp(r'\s*```$'), '');
    return jsonDecode(cleaned) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> extractResumeData({
    required String fileName,
    required List<int> fileBytes,
    required String mimeType,
  }) async {
    _ensureApiKey();
    final prompt = '''
Analyze this resume/CV file ($fileName) and extract structured data.
Return JSON with:
{
  "skills": ["skill1", "skill2"],
  "technologies": ["tech1", "tech2"],
  "experience": "X Years",
  "education": "degree and institution summary",
  "level": "Junior/Mid-Level/Senior Developer"
}
''';

    final response = await _model.generateContent([
      Content.multi([
        TextPart(prompt),
        DataPart(mimeType, Uint8List.fromList(fileBytes)),
      ]),
    ]);

    final text = response.text?.trim() ?? '{}';
    final cleaned = text
        .replaceAll(RegExp(r'^```json\s*'), '')
        .replaceAll(RegExp(r'^```\s*'), '')
        .replaceAll(RegExp(r'\s*```$'), '');
    return jsonDecode(cleaned) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> extractJobDescriptionData({
    required String content,
    List<int>? fileBytes,
    String? mimeType,
  }) async {
    if (fileBytes != null && mimeType != null) {
      _ensureApiKey();
      final prompt = '''
Analyze this job description document and extract structured data.
Return JSON with:
{
  "content": "full job description text summary",
  "requiredSkills": ["skill1", "skill2"],
  "experienceRequirement": "X+ Years",
  "responsibilities": ["responsibility1", "responsibility2"]
}
''';
      final response = await _model.generateContent([
        Content.multi([
          TextPart(prompt),
          DataPart(mimeType, Uint8List.fromList(fileBytes)),
        ]),
      ]);
      final text = response.text?.trim() ?? '{}';
      final cleaned = text
          .replaceAll(RegExp(r'^```json\s*'), '')
          .replaceAll(RegExp(r'^```\s*'), '')
          .replaceAll(RegExp(r'\s*```$'), '');
      return jsonDecode(cleaned) as Map<String, dynamic>;
    }

    return _generateJson('''
Analyze this job description and extract structured data:
---
$content
---
Return JSON with:
{
  "content": "summary of the job description",
  "requiredSkills": ["skill1", "skill2"],
  "experienceRequirement": "X+ Years",
  "responsibilities": ["responsibility1", "responsibility2"]
}
''');
  }

  Future<MatchAnalysisModel> analyzeMatch({
    required List<String> cvSkills,
    required String cvExperience,
    required String cvLevel,
    required List<String> jobSkills,
    required String jobExperience,
  }) async {
    final result = await _generateJson('''
Compare this CV against the job description:

CV Skills: ${cvSkills.join(', ')}
CV Experience: $cvExperience
CV Level: $cvLevel

Job Required Skills: ${jobSkills.join(', ')}
Job Experience: $jobExperience

Return JSON with:
{
  "matchPercentage": 78,
  "missingSkills": ["skill1"],
  "recommendations": ["Study topic 1", "Learn topic 2"],
  "matchedSkills": ["skill1", "skill2"]
}
''');
    return MatchAnalysisModel.fromJson(result);
  }

  Future<List<InterviewQuestionModel>> generateQuestions({
    required List<String> cvSkills,
    required List<String> jobSkills,
    required String difficulty,
    required List<String> categories,
    int count = AppConstants.questionsPerSession,
  }) async {
    final result = await _generateJson('''
Generate $count personalized technical interview questions based on:

CV Skills: ${cvSkills.join(', ')}
Job Required Skills: ${jobSkills.join(', ')}
Difficulty: $difficulty
Focus Categories: ${categories.join(', ')}

Return JSON:
{
  "questions": [
    {
      "question": "question text",
      "category": "Angular",
      "difficulty": "$difficulty"
    }
  ]
}
''');

    final questions = (result['questions'] as List<dynamic>? ?? [])
        .map((q) => InterviewQuestionModel.fromJson(
              Map<String, dynamic>.from(q as Map),
            ))
        .toList();

    return questions;
  }

  Future<InterviewQuestionModel> evaluateAnswer({
    required InterviewQuestionModel question,
    required String userAnswer,
  }) async {
    final result = await _generateJson('''
Evaluate this interview answer:

Question: ${question.question}
Category: ${question.category}
Difficulty: ${question.difficulty}
User Answer: $userAnswer

Return JSON:
{
  "score": 8,
  "technicalAccuracy": 8,
  "completeness": 7,
  "clarity": 9,
  "feedback": "Good explanation but missing real-world example.",
  "improvedAnswer": "Ideal comprehensive answer here."
}
Score is out of 10.
''');

    return question.copyWith(
      userAnswer: userAnswer,
      score: result['score'] as int? ?? 0,
      technicalAccuracy: result['technicalAccuracy'] as int? ?? 0,
      completeness: result['completeness'] as int? ?? 0,
      clarity: result['clarity'] as int? ?? 0,
      feedback: result['feedback'] as String? ?? '',
      improvedAnswer: result['improvedAnswer'] as String? ?? '',
    );
  }

  Future<Map<String, dynamic>> generateInterviewReport({
    required List<InterviewQuestionModel> questions,
  }) async {
    final summary = questions
        .map((q) =>
            '${q.category}: ${q.score ?? 0}/10 - ${q.question.substring(0, q.question.length.clamp(0, 50))}')
        .join('\n');

    return _generateJson('''
Generate a final interview report based on these evaluated questions:
$summary

Return JSON:
{
  "overallScore": 76,
  "strongAreas": ["Angular", "SQL"],
  "weakAreas": ["System Design", "TypeScript"],
  "feedback": "Overall performance summary and advice."
}
''');
  }
}
