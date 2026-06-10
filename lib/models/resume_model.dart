import 'package:cloud_firestore/cloud_firestore.dart';

class ResumeModel {
  const ResumeModel({
    required this.id,
    required this.uid,
    required this.fileUrl,
    required this.fileName,
    required this.skills,
    required this.technologies,
    required this.experience,
    required this.education,
    required this.level,
    required this.createdAt,
  });

  final String id;
  final String uid;
  final String fileUrl;
  final String fileName;
  final List<String> skills;
  final List<String> technologies;
  final String experience;
  final String education;
  final String level;
  final DateTime createdAt;

  factory ResumeModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ResumeModel(
      id: doc.id,
      uid: data['uid'] as String? ?? '',
      fileUrl: data['fileUrl'] as String? ?? '',
      fileName: data['fileName'] as String? ?? '',
      skills: List<String>.from(data['skills'] ?? []),
      technologies: List<String>.from(data['technologies'] ?? []),
      experience: data['experience'] as String? ?? '',
      education: data['education'] as String? ?? '',
      level: data['level'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'skills': skills,
      'technologies': technologies,
      'experience': experience,
      'education': education,
      'level': level,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
