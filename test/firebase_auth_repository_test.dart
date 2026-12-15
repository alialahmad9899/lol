import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rooh_app/features/auth/data/firebase_auth_repository.dart';
import 'package:rooh_app/features/profile/data/firestore_profile_repository.dart';

void main() {
  test('keeps an existing authenticated session when profile sync fails', () async {
    final _FakeFirebaseAuth auth = _FakeFirebaseAuth();
    final FirebaseAuthRepository repository = FirebaseAuthRepository(
      auth: auth,
      profiles: _FailingProfileRepository(),
    );

    final UserCredential credential = await repository.signIn(
      email: 'person@example.com',
      password: 'secret123',
    );

    expect(credential.user!.uid, 'rooh-test-user');
    expect(auth.signOutCalls, 0);
    expect(auth.currentUser, isNotNull);
    expect(auth.currentUser!.uid, 'rooh-test-user');
    expect(await repository.authStateChanges.first, same(auth.currentUser));
  });

  test('keeps a newly created account active when initial profile sync fails', () async {
    final _FakeFirebaseAuth auth = _FakeFirebaseAuth();
    final FirebaseAuthRepository repository = FirebaseAuthRepository(
      auth: auth,
      profiles: _FailingProfileRepository(),
    );

    final UserCredential credential = await repository.createAccount(
      email: 'person@example.com',
      password: 'secret123',
      displayName: 'رُوح',
    );

    expect(credential.user!.uid, 'rooh-test-user');
    expect(auth.signOutCalls, 0);
    expect(auth.currentUser, isNotNull);
    expect(auth.currentUser!.uid, 'rooh-test-user');
  });
}

class _FakeFirebaseAuth implements FirebaseAuth {
  final User _user = _FakeUser();
  User? _currentUser;
  int signOutCalls = 0;

  @override
  User? get currentUser => _currentUser;

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _currentUser = _user;
    return _FakeUserCredential(_user);
  }

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _currentUser = _user;
    return _FakeUserCredential(_user);
  }

  @override
  Future<void> signOut() async {
    signOutCalls += 1;
    _currentUser = null;
  }

  @override
  Stream<User?> authStateChanges() => Stream<User?>.value(_currentUser);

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
    String? acceptedLegalVersion,
  }) async {
    throw StateError('Firestore is temporarily unavailable');
  }
}

class _UnusedFirestore implements FirebaseFirestore {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
