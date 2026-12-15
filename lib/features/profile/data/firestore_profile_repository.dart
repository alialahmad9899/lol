import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreProfileRepository {
  FirestoreProfileRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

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
    final String? email = user.email;
    if (email == null || email.isEmpty) {
      throw StateError('يجب أن يحتوي الحساب على بريد إلكتروني صالح.');
    }

    final String safeDisplayName =
        (displayName ?? user.displayName ?? '').trim();
    if (safeDisplayName.length > 100) {
      throw ArgumentError.value(
        safeDisplayName,
        'displayName',
        'يجب ألا يتجاوز الاسم 100 محرف.',
      );
    }

    final List<String> normalizedInterests = interests
        .map((String value) => value.trim())
        .where((String value) => value.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (normalizedInterests.length > 20) {
      throw ArgumentError.value(
        interests,
        'interests',
        'لا يمكن حفظ أكثر من 20 اهتماماً.',
      );
    }

    final String normalizedGoal = (primaryGoal ?? '').trim();
    if (normalizedGoal.length > 120) {
      throw ArgumentError.value(
        primaryGoal,
        'primaryGoal',
        'يجب ألا يتجاوز الهدف 120 محرفاً.',
      );
    }
    _validateOptionalProfileFields(
      age: age,
      gender: gender,
      city: city,
      country: country,
      preferredContentStyle: preferredContentStyle,
      dailyTimeMinutes: dailyTimeMinutes,
      preferredTime: preferredTime,
    );

    final DocumentReference<Map<String, dynamic>> userDocument =
        _users.doc(user.uid);
    final DocumentSnapshot<Map<String, dynamic>> snapshot =
        await userDocument.get();

    // Never overwrite an existing profile when the user signs in.
    if (snapshot.exists) return;

    if (acceptedLegalVersion != null && acceptedLegalVersion != '1.0') {
      throw ArgumentError.value(acceptedLegalVersion, 'acceptedLegalVersion');
    }

    final Map<String, dynamic> profileData = <String, dynamic>{
      'uid': user.uid,
      'email': email,
      'displayName': safeDisplayName,
      'locale': 'ar',
      'interests': normalizedInterests,
      'primaryGoal': normalizedGoal,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'schemaVersion': 1,
    };
    if (acceptedLegalVersion != null) {
      profileData['acceptedLegalVersion'] = acceptedLegalVersion;
      profileData['acceptedLegalAt'] = FieldValue.serverTimestamp();
    }
    _addOptionalProfileFields(
      profileData,
      age: age,
      gender: gender,
      city: city,
      country: country,
      preferredContentStyle: preferredContentStyle,
      dailyTimeMinutes: dailyTimeMinutes,
      preferredTime: preferredTime,
    );
    await userDocument.set(profileData);
  }

  /// Removes the user-owned documents created by the v1 client.
  /// The Auth account is deleted by the presentation layer after this succeeds.
  Future<void> deleteAccountData(User user) async {
    final DocumentReference<Map<String, dynamic>> userDocument =
        _users.doc(user.uid);

    // Revoke the user's own administrator membership, if one exists.
    await _firestore.collection('admins').doc(user.uid).delete();

    const List<String> ownedCollections = <String>[
      'savedContent',
      'contentProgress',
      'enrollments',
      'programEnrollments',
    ];

    for (final String collectionName in ownedCollections) {
      final CollectionReference<Map<String, dynamic>> collection =
          userDocument.collection(collectionName);
      while (true) {
        final QuerySnapshot<Map<String, dynamic>> snapshot =
            await collection.limit(400).get();
        if (snapshot.docs.isEmpty) break;

        final WriteBatch batch = _firestore.batch();
        for (final QueryDocumentSnapshot<Map<String, dynamic>> document
            in snapshot.docs) {
          batch.delete(document.reference);
        }
        await batch.commit();
      }
    }

    await userDocument.delete();
  }

  Future<Map<String, dynamic>?> fetchProfile(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot =
        await _users.doc(uid).get();
    return snapshot.data();
  }

  Stream<Map<String, dynamic>?> watchProfile(String uid) {
    return _users.doc(uid).snapshots().map(
          (DocumentSnapshot<Map<String, dynamic>> snapshot) =>
              snapshot.data(),
        );
  }

  Future<void> updateProfile({
    required User user,
    String? displayName,
    String? locale,
    List<String>? interests,
    String? primaryGoal,
    int? age,
    String? gender,
    String? city,
    String? country,
    String? preferredContentStyle,
    int? dailyTimeMinutes,
    String? preferredTime,
    bool replaceOptionalFields = false,
  }) async {
    final Map<String, Object> changes = <String, Object>{};

    if (displayName != null) {
      final String normalizedName = displayName.trim();
      if (normalizedName.isEmpty || normalizedName.length > 100) {
        throw ArgumentError.value(
          displayName,
          'displayName',
          'يجب إدخال اسم لا يتجاوز 100 محرف.',
        );
      }
      changes['displayName'] = normalizedName;
    }

    if (locale != null) {
      if (locale != 'ar' && locale != 'en') {
        throw ArgumentError.value(locale, 'locale');
      }
      changes['locale'] = locale;
    }

    if (interests != null) {
      final List<String> normalizedInterests = interests
          .map((String value) => value.trim())
          .where((String value) => value.isNotEmpty)
          .toList(growable: false);
      if (normalizedInterests.length > 20) {
        throw ArgumentError.value(
          interests,
          'interests',
          'لا يمكن حفظ أكثر من 20 اهتماماً.',
        );
      }
      changes['interests'] = normalizedInterests;
    }

    if (primaryGoal != null) {
      final String normalizedGoal = primaryGoal.trim();
      if (normalizedGoal.length > 120) {
        throw ArgumentError.value(
          primaryGoal,
          'primaryGoal',
          'يجب ألا يتجاوز الهدف 120 محرفاً.',
        );
      }
      changes['primaryGoal'] = normalizedGoal;
    }

    _validateOptionalProfileFields(
      age: age,
      gender: gender,
      city: city,
      country: country,
      preferredContentStyle: preferredContentStyle,
      dailyTimeMinutes: dailyTimeMinutes,
      preferredTime: preferredTime,
    );
    if (replaceOptionalFields) {
      _addOptionalProfileUpdateFields(
        changes,
        age: age,
        gender: gender,
        city: city,
        country: country,
        preferredContentStyle: preferredContentStyle,
        dailyTimeMinutes: dailyTimeMinutes,
        preferredTime: preferredTime,
      );
    } else {
      final Map<String, dynamic> optionalChanges = <String, dynamic>{};
      _addOptionalProfileFields(
        optionalChanges,
        age: age,
        gender: gender,
        city: city,
        country: country,
        preferredContentStyle: preferredContentStyle,
        dailyTimeMinutes: dailyTimeMinutes,
        preferredTime: preferredTime,
      );
      changes.addAll(optionalChanges.cast<String, Object>());
    }

    if (changes.isEmpty) return;

    changes['updatedAt'] = FieldValue.serverTimestamp();
    await _users.doc(user.uid).update(changes);
  }
}


void _validateOptionalProfileFields({
  int? age,
  String? gender,
  String? city,
  String? country,
  String? preferredContentStyle,
  int? dailyTimeMinutes,
  String? preferredTime,
}) {
  if (age != null && (age < 13 || age > 120)) {
    throw ArgumentError.value(age, 'age', 'أدخل عمراً بين 13 و120 سنة.');
  }
  if (gender != null &&
      !<String>{'male', 'female', 'prefer_not_to_say'}.contains(gender)) {
    throw ArgumentError.value(gender, 'gender');
  }
  if (city != null && city.trim().length > 80) {
    throw ArgumentError.value(city, 'city', 'المدينة طويلة جداً.');
  }
  if (country != null && country.trim().length > 80) {
    throw ArgumentError.value(country, 'country', 'اسم الدولة طويل جداً.');
  }
  if (preferredContentStyle != null &&
      !<String>{'short', 'deep', 'mixed'}.contains(preferredContentStyle)) {
    throw ArgumentError.value(preferredContentStyle, 'preferredContentStyle');
  }
  if (dailyTimeMinutes != null &&
      !<int>{5, 10, 15, 20, 30, 45, 60}.contains(dailyTimeMinutes)) {
    throw ArgumentError.value(dailyTimeMinutes, 'dailyTimeMinutes');
  }
  if (preferredTime != null &&
      !<String>{'morning', 'evening', 'flexible'}.contains(preferredTime)) {
    throw ArgumentError.value(preferredTime, 'preferredTime');
  }
}

void _addOptionalProfileFields(
  Map<String, dynamic> target, {
  int? age,
  String? gender,
  String? city,
  String? country,
  String? preferredContentStyle,
  int? dailyTimeMinutes,
  String? preferredTime,
}) {
  if (age != null) target['age'] = age;
  if (gender != null) target['gender'] = gender;
  if (city != null) target['city'] = city.trim();
  if (country != null) target['country'] = country.trim();
  if (preferredContentStyle != null) {
    target['preferredContentStyle'] = preferredContentStyle;
  }
  if (dailyTimeMinutes != null) target['dailyTimeMinutes'] = dailyTimeMinutes;
  if (preferredTime != null) target['preferredTime'] = preferredTime;
}


void _addOptionalProfileUpdateFields(
  Map<String, Object> target, {
  int? age,
  String? gender,
  String? city,
  String? country,
  String? preferredContentStyle,
  int? dailyTimeMinutes,
  String? preferredTime,
}) {
  target['age'] = age ?? FieldValue.delete();
  target['gender'] = gender ?? FieldValue.delete();
  target['city'] =
      city == null || city.trim().isEmpty ? FieldValue.delete() : city.trim();
  target['country'] = country == null || country.trim().isEmpty
      ? FieldValue.delete()
      : country.trim();
  target['preferredContentStyle'] =
      preferredContentStyle ?? FieldValue.delete();
  target['dailyTimeMinutes'] = dailyTimeMinutes ?? FieldValue.delete();
  target['preferredTime'] = preferredTime ?? FieldValue.delete();
}
