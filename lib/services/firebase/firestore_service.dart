import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:devinterview_ai/core/constants/firestore_constants.dart';
import 'package:devinterview_ai/models/interview_model.dart';
import 'package:devinterview_ai/models/job_description_model.dart';
import 'package:devinterview_ai/models/resume_model.dart';
import 'package:devinterview_ai/models/user_model.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirestoreConstants.users);

  CollectionReference<Map<String, dynamic>> get _resumes =>
      _firestore.collection(FirestoreConstants.resumes);

  CollectionReference<Map<String, dynamic>> get _jobDescriptions =>
      _firestore.collection(FirestoreConstants.jobDescriptions);

  CollectionReference<Map<String, dynamic>> get _interviews =>
      _firestore.collection(FirestoreConstants.interviews);

  Future<void> createUser(UserModel user) {
    return _users.doc(user.uid).set(user.toFirestore());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Stream<UserModel?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  Future<String> saveResume(ResumeModel resume) async {
    final doc = await _resumes.add(resume.toFirestore());
    return doc.id;
  }

  Future<ResumeModel?> getLatestResume(String uid) async {
    final snapshot = await _resumes
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return ResumeModel.fromFirestore(snapshot.docs.first);
  }

  Stream<ResumeModel?> watchLatestResume(String uid) {
    return _resumes
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      return ResumeModel.fromFirestore(snapshot.docs.first);
    });
  }

  Future<String> saveJobDescription(JobDescriptionModel job) async {
    final doc = await _jobDescriptions.add(job.toFirestore());
    return doc.id;
  }

  Future<JobDescriptionModel?> getLatestJobDescription(String uid) async {
    final snapshot = await _jobDescriptions
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;
    return JobDescriptionModel.fromFirestore(snapshot.docs.first);
  }

  Stream<JobDescriptionModel?> watchLatestJobDescription(String uid) {
    return _jobDescriptions
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      return JobDescriptionModel.fromFirestore(snapshot.docs.first);
    });
  }

  Future<String> saveInterview(InterviewModel interview) async {
    final doc = await _interviews.add(interview.toFirestore());
    return doc.id;
  }

  Future<InterviewModel?> getInterview(String id) async {
    final doc = await _interviews.doc(id).get();
    if (!doc.exists) return null;
    return InterviewModel.fromFirestore(doc);
  }

  Stream<List<InterviewModel>> watchInterviews(String uid) {
    return _interviews
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => InterviewModel.fromFirestore(doc))
            .toList());
  }

  Future<DashboardStats> getDashboardStats(String uid) async {
    final interviews = await _interviews
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();

    if (interviews.docs.isEmpty) {
      return const DashboardStats(
        totalSessions: 0,
        averageScore: 0,
        lastPracticeDate: null,
      );
    }

    final models =
        interviews.docs.map((d) => InterviewModel.fromFirestore(d)).toList();
    final totalScore =
        models.fold<int>(0, (total, i) => total + i.score);
    final avg = (totalScore / models.length).round();

    return DashboardStats(
      totalSessions: models.length,
      averageScore: avg,
      lastPracticeDate: models.first.createdAt,
    );
  }
}

class DashboardStats {
  const DashboardStats({
    required this.totalSessions,
    required this.averageScore,
    required this.lastPracticeDate,
  });

  final int totalSessions;
  final int averageScore;
  final DateTime? lastPracticeDate;
}
