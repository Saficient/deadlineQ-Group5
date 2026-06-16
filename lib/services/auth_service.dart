import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await credential.user!.updateDisplayName(displayName.trim());

    final user = UserModel(
      userId: credential.user!.uid,
      displayName: displayName.trim(),
      email: email.trim(),
    );

    await _db
        .collection('users')
        .doc(credential.user!.uid)
        .set(user.toFirestore());

    return user;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final doc =
        await _db.collection('users').doc(credential.user!.uid).get();

    if (!doc.exists) {
      final user = UserModel(
        userId: credential.user!.uid,
        displayName: credential.user!.displayName ?? '',
        email: email.trim(),
      );
      await _db
          .collection('users')
          .doc(credential.user!.uid)
          .set(user.toFirestore());
      return user;
    }

    return UserModel.fromFirestore(doc);
  }

  Future<void> logout() => _auth.signOut();

  Future<UserModel?> fetchUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  Future<void> updateProfile({
    required String uid,
    required String displayName,
    bool? notifyBefore24h,
    bool? notifyBefore1h,
  }) async {
    final updates = <String, dynamic>{'displayName': displayName};
    if (notifyBefore24h != null) updates['notifyBefore24h'] = notifyBefore24h;
    if (notifyBefore1h != null) updates['notifyBefore1h'] = notifyBefore1h;

    await _db.collection('users').doc(uid).update(updates);
    await _auth.currentUser?.updateDisplayName(displayName);
  }

  Future<void> updatePassword(String newPassword) async {
    await _auth.currentUser?.updatePassword(newPassword);
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());
}
