import 'package:cloud_firestore/cloud_firestore.dart';

class AdminAuditEntry {
  const AdminAuditEntry({
    required this.id,
    required this.actorUid,
    required this.action,
    required this.entityPath,
    required this.entityId,
    required this.entityTitle,
    required this.summary,
    required this.createdAt,
  });

  final String id;
  final String actorUid;
  final String action;
  final String entityPath;
  final String entityId;
  final String entityTitle;
  final String summary;
  final DateTime? createdAt;

  factory AdminAuditEntry.fromSnapshot(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final Map<String, dynamic> data = snapshot.data();
    final Object? rawTimestamp = data['createdAt'];
    return AdminAuditEntry(
      id: snapshot.id,
      actorUid: _auditString(data['actorUid']),
      action: _auditString(data['action']),
      entityPath: _auditString(data['entityPath']),
      entityId: _auditString(data['entityId']),
      entityTitle: _auditString(data['entityTitle']),
      summary: _auditString(data['summary']),
      createdAt: rawTimestamp is Timestamp ? rawTimestamp.toDate() : null,
    );
  }
}

class AdminAuditRepository {
  AdminAuditRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _logs =>
      _firestore.collection('admin_audit_logs');

  Future<void> record({
    required String actorUid,
    required String action,
    required String entityPath,
    required String entityId,
    required String entityTitle,
    required String summary,
  }) async {
    await _logs.add(<String, Object>{
      'actorUid': actorUid,
      'action': action,
      'entityPath': entityPath,
      'entityId': entityId,
      'entityTitle': entityTitle,
      'summary': summary,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<AdminAuditEntry>> watchLatest({int limit = 100}) {
    return _logs
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
              .map(AdminAuditEntry.fromSnapshot)
              .toList(growable: false),
        );
  }
}

String _auditString(Object? value) {
  return value is String ? value.trim() : '';
}
