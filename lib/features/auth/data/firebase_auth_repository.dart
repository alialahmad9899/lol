import 'dart:developer' as developer;

import 'package:firebase_auth/firebase_auth.dart';

import '../../profile/data/firestore_profile_repository.dart';

class FirebaseAuthRepository {
  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirestoreProfileRepository? profiles,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _profiles = profiles ?? FirestoreProfileRepository();

  final FirebaseAuth _auth;
  final FirestoreProfileRepository _profiles;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> createAccount({
    required String email,
    required String password,
    required String displayName,
    List<String> interests = const <String>[],
    String primaryGoal = '',
    int? age,
    String? gender,
    String? city,
    String? country,
    String? preferredContentStyle,
    int? dailyTimeMinutes,
    String? preferredTime,
    String? acceptedLegalVersion,
  }) async {
    final UserCredential credential =
        await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _syncProfile(
      credential.user,
      displayName: displayName,
      interests: interests,
      primaryGoal: primaryGoal,
      age: age,
      gender: gender,
      city: city,
      country: country,
      preferredContentStyle: preferredContentStyle,
      dailyTimeMinutes: dailyTimeMinutes,
      preferredTime: preferredTime,
      acceptedLegalVersion: acceptedLegalVersion,
    );
    // Email confirmation is intentionally not required for release one.
    return credential;
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    final UserCredential credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    // A profile-sync problem must never invalidate a successful sign-in.
    await _syncProfile(credential.user);
    return credential;
  }

  Future<void> sendPasswordResetEmail({required String email}) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> _syncProfile(
    User? user, {
    String? displayName,
    List<String> interests = const <String>[],
    String primaryGoal = '',
    int? age,
    String? gender,
    String? city,
    String? country,
    String? preferredContentStyle,
    int? dailyTimeMinutes,
    String? preferredTime,
    String? acceptedLegalVersion,
  }) async {
    if (user == null) return;

    try {
      await _profiles.ensureProfile(
        user,
        displayName: displayName,
        interests: interests,
        primaryGoal: primaryGoal,
        age: age,
        gender: gender,
        city: city,
        country: country,
        preferredContentStyle: preferredContentStyle,
        dailyTimeMinutes: dailyTimeMinutes,
        preferredTime: preferredTime,
        acceptedLegalVersion: acceptedLegalVersion,
      );
    } catch (error, stackTrace) {
      // Keep the Firebase Auth session active. The profile sync can be retried
      // on the next successful sign-in when Firestore is reachable again.
      developer.log(
        'Profile synchronization deferred; authenticated session kept.',
        name: 'rooh.auth',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
