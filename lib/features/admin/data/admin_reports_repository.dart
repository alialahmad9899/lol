import 'package:cloud_firestore/cloud_firestore.dart';

class AdminReports {
  const AdminReports({
    required this.totalUsers,
    required this.categories,
    required this.publishedMaterials,
    required this.freeCourses,
    required this.freePrograms,
    required this.auditEntries,
  });

  final int totalUsers;
  final int categories;
  final int publishedMaterials;
  final int freeCourses;
  final int freePrograms;
  final int auditEntries;
}

class AdminReportsRepository {
  AdminReportsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<AdminReports> fetch() async {
    final results = await Future.wait([
      _firestore.collection('users').count().get(),
      _firestore.collection('categories').count().get(),
      _firestore
          .collection('content_items')
          .where('status', isEqualTo: 'published')
          .count()
          .get(),
      _firestore
          .collection('courses')
          .where('status', isEqualTo: 'published')
          .where('isFree', isEqualTo: true)
          .where('price', isEqualTo: 0)
          .count()
          .get(),
      _firestore
          .collection('programs')
          .where('status', isEqualTo: 'published')
          .where('isFree', isEqualTo: true)
          .where('price', isEqualTo: 0)
          .count()
          .get(),
      _firestore.collection('admin_audit_logs').count().get(),
    ]);

    int countAt(int index) => results[index].count ?? 0;

    return AdminReports(
      totalUsers: countAt(0),
      categories: countAt(1),
      publishedMaterials: countAt(2),
      freeCourses: countAt(3),
      freePrograms: countAt(4),
      auditEntries: countAt(5),
    );
  }
}
