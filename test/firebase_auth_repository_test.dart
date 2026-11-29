import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rooh_app/features/auth/data/firebase_auth_repository.dart';
import 'package:rooh_app/features/profile/data/firestore_profile_repository.dart';

void main() {
  test('keeps the authenticated session when profile sync fails', () async {
    final _FakeFirebaseAuth auth = _FakeFirebaseAuth();
    final FirebaseAuthRepository repository = FirebaseAuthRepository(
      auth: auth,
      profiles: _FailingProfileRepository(),
    );

    await expectLater(
      repository.signIn(
        email: 'person@example.com',
        password: 'secret123',
      ),
      throwsA(isA<AccountProfileSyncException>()),
    );

    expect(auth.signOutCalls, 0);
    expect(auth.currentUser, isNotNull);
    expect(auth.currentUser!.uid, 'rooh-test-user');
  });
}

class _FakeFirebaseAuth implements FirebaseAuth {
  final User _user = _FakeUser();
  int signOutCalls = 0;

  @override
  User? get currentUser => _user;

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    return _FakeUserCredential(_user);
  }

  @override
  Future<void> signOut() async {
    signOutCalls += 1;
  }

  @override
  Stream<User?> userChanges() => Stream<User?>.value(_user);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUser implements User {
  @override
  String get uid => 'rooh-test-user';

  @override
  String? get email => 'person@example.com';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUserCredential implements UserCredential {
  _FakeUserCredential(this.user);

  @override
  final User? user;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FailingProfileRepository extends FirestoreProfileRepository {
  _FailingProfileRepository() : super(firestore: _UnusedFirestore());

  @override
  Future<void> ensureProfile(
    User user, {
    String? displayName,
    List<String> interests = const <String>[],
    String? primaryGoal,
    int? age,
    String? gender,
    String? city,
    String? country,
    String? preferredContentStyle,
    int? dailyTimeMinutes,
    String? preferredTime,
  }) async {
    throw StateError('Firestore is temporarily unavailable');
  }
}

class _UnusedFirestore implements FirebaseFirestore {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
