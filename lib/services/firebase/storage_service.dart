import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  StorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;
  final _uuid = const Uuid();

  Future<String> uploadResume({
    required String uid,
    required String fileName,
    required List<int> fileBytes,
  }) async {
    final extension = fileName.split('.').last.toLowerCase();
    final path = 'resumes/$uid/${_uuid.v4()}.$extension';
    final ref = _storage.ref().child(path);

    await ref.putData(
      Uint8List.fromList(fileBytes),
      SettableMetadata(contentType: _mimeTypeForExtension(extension)),
    );

    return ref.getDownloadURL();
  }

  String _mimeTypeForExtension(String extension) {
    switch (extension) {
      case 'pdf':
        return 'application/pdf';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'doc':
        return 'application/msword';
      default:
        return 'application/octet-stream';
    }
  }
}
