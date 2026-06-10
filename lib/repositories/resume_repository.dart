import 'package:devinterview_ai/models/resume_model.dart';
import 'package:devinterview_ai/services/ai/ai_service.dart';
import 'package:devinterview_ai/services/firebase/firestore_service.dart';

class ResumeRepository {
  ResumeRepository({
    FirestoreService? firestoreService,
    AiService? aiService,
  })  : _firestoreService = firestoreService ?? FirestoreService(),
        _aiService = aiService ?? AiService();

  final FirestoreService _firestoreService;
  final AiService _aiService;

  /// Processes the CV locally with AI and saves extracted metadata to
  /// Firestore. No Firebase Storage upload (works on Spark/free plan).
  Future<ResumeModel> uploadAndAnalyze({
    required String uid,
    required String fileName,
    required List<int> fileBytes,
  }) async {
    final extension = fileName.split('.').last.toLowerCase();
    final mimeType = extension == 'pdf'
        ? 'application/pdf'
        : 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';

    final extracted = await _aiService.extractResumeData(
      fileName: fileName,
      fileBytes: fileBytes,
      mimeType: mimeType,
    );

    final resume = ResumeModel(
      id: '',
      uid: uid,
      fileUrl: '',
      fileName: fileName,
      skills: List<String>.from(extracted['skills'] ?? []),
      technologies: List<String>.from(extracted['technologies'] ?? []),
      experience: extracted['experience'] as String? ?? '',
      education: extracted['education'] as String? ?? '',
      level: extracted['level'] as String? ?? '',
      createdAt: DateTime.now(),
    );

    final id = await _firestoreService.saveResume(resume);
    return ResumeModel(
      id: id,
      uid: resume.uid,
      fileUrl: resume.fileUrl,
      fileName: resume.fileName,
      skills: resume.skills,
      technologies: resume.technologies,
      experience: resume.experience,
      education: resume.education,
      level: resume.level,
      createdAt: resume.createdAt,
    );
  }

  Future<ResumeModel?> getLatest(String uid) {
    return _firestoreService.getLatestResume(uid);
  }

  Stream<ResumeModel?> watchLatest(String uid) {
    return _firestoreService.watchLatestResume(uid);
  }
}
