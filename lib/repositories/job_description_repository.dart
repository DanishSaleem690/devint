import 'package:devinterview_ai/models/job_description_model.dart';
import 'package:devinterview_ai/services/ai/ai_service.dart';
import 'package:devinterview_ai/services/firebase/firestore_service.dart';

class JobDescriptionRepository {
  JobDescriptionRepository({
    FirestoreService? firestoreService,
    AiService? aiService,
  })  : _firestoreService = firestoreService ?? FirestoreService(),
        _aiService = aiService ?? AiService();

  final FirestoreService _firestoreService;
  final AiService _aiService;

  Future<JobDescriptionModel> saveFromText({
    required String uid,
    required String content,
  }) async {
    final extracted = await _aiService.extractJobDescriptionData(
      content: content,
    );
    return _save(uid, extracted, content);
  }

  Future<JobDescriptionModel> saveFromPdf({
    required String uid,
    required List<int> fileBytes,
    required String fileName,
  }) async {
    final extracted = await _aiService.extractJobDescriptionData(
      content: '',
      fileBytes: fileBytes,
      mimeType: 'application/pdf',
    );
    return _save(
      uid,
      extracted,
      extracted['content'] as String? ?? '',
    );
  }

  Future<JobDescriptionModel> _save(
    String uid,
    Map<String, dynamic> extracted,
    String content,
  ) async {
    final job = JobDescriptionModel(
      id: '',
      uid: uid,
      content: extracted['content'] as String? ?? content,
      requiredSkills: List<String>.from(extracted['requiredSkills'] ?? []),
      experienceRequirement:
          extracted['experienceRequirement'] as String? ?? '',
      responsibilities:
          List<String>.from(extracted['responsibilities'] ?? []),
      createdAt: DateTime.now(),
    );

    final id = await _firestoreService.saveJobDescription(job);
    return JobDescriptionModel(
      id: id,
      uid: job.uid,
      content: job.content,
      requiredSkills: job.requiredSkills,
      experienceRequirement: job.experienceRequirement,
      responsibilities: job.responsibilities,
      createdAt: job.createdAt,
    );
  }

  Future<JobDescriptionModel?> getLatest(String uid) {
    return _firestoreService.getLatestJobDescription(uid);
  }

  Stream<JobDescriptionModel?> watchLatest(String uid) {
    return _firestoreService.watchLatestJobDescription(uid);
  }
}
