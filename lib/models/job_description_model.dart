import 'package:cloud_firestore/cloud_firestore.dart';

class JobDescriptionModel {
  const JobDescriptionModel({
    required this.id,
    required this.uid,
    required this.content,
    required this.requiredSkills,
    required this.experienceRequirement,
    required this.responsibilities,
    required this.createdAt,
  });

  final String id;
  final String uid;
  final String content;
  final List<String> requiredSkills;
  final String experienceRequirement;
  final List<String> responsibilities;
  final DateTime createdAt;

  factory JobDescriptionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return JobDescriptionModel(
      id: doc.id,
      uid: data['uid'] as String? ?? '',
      content: data['content'] as String? ?? '',
      requiredSkills: List<String>.from(data['requiredSkills'] ?? []),
      experienceRequirement: data['experienceRequirement'] as String? ?? '',
      responsibilities: List<String>.from(data['responsibilities'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'content': content,
      'requiredSkills': requiredSkills,
      'experienceRequirement': experienceRequirement,
      'responsibilities': responsibilities,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
