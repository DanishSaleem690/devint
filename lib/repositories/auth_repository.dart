import 'package:devinterview_ai/models/user_model.dart';
import 'package:devinterview_ai/services/firebase/auth_service.dart';
import 'package:devinterview_ai/services/firebase/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  AuthRepository({
    AuthService? authService,
    FirestoreService? firestoreService,
  })  : _authService = authService ?? AuthService(),
        _firestoreService = firestoreService ?? FirestoreService();

  final AuthService _authService;
  final FirestoreService _firestoreService;

  Stream<User?> get authStateChanges => _authService.authStateChanges;

  User? get currentUser => _authService.currentUser;

  Future<void> signIn({required String email, required String password}) {
    return _authService.signInWithEmail(email: email, password: password);
  }

  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _authService.signUpWithEmail(
      email: email,
      password: password,
    );

    final user = credential.user!;
    final model = UserModel(
      uid: user.uid,
      name: name.trim(),
      email: email.trim(),
      createdAt: DateTime.now(),
    );

    await _firestoreService.createUser(model);
    return model;
  }

  Future<void> signInWithGoogle() async {
    final credential = await _authService.signInWithGoogle();
    final user = credential.user!;

    final existing = await _firestoreService.getUser(user.uid);
    if (existing == null) {
      await _firestoreService.createUser(UserModel(
        uid: user.uid,
        name: user.displayName ?? 'User',
        email: user.email ?? '',
        createdAt: DateTime.now(),
      ));
    }
  }

  Future<void> resetPassword(String email) {
    return _authService.sendPasswordResetEmail(email);
  }

  Future<void> signOut() => _authService.signOut();

  Future<UserModel?> getUserProfile(String uid) {
    return _firestoreService.getUser(uid);
  }

  Stream<UserModel?> watchUserProfile(String uid) {
    return _firestoreService.watchUser(uid);
  }
}
