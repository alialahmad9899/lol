import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../data/admin_audit_repository.dart';

class AdminAuditPage extends StatelessWidget {
  const AdminAuditPage({super.key});

  static const Map<String, String> _actionLabels = <String, String>{
    'create': 'إضافة',
    'update': 'تعديل',
    'publish': 'نشر',
    'unpublish': 'إلغاء النشر',
    'seed': 'تهيئة المكتبة',
  };

  String _formatDate(DateTime? value) {
    if (value == null) return 'وقت التسجيل غير متاح';
    final DateTime date = value.toLocal();
    String twoDigits(int number) => number.toString().padLeft(2, '0');
    return '${twoDigits(date.day)}/${twoDigits(date.month)}/'
        '${date.year} • ${twoDigits(date.hour)}:${twoDigits(date.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('سجل نشاط الإدارة')),
      body: StreamBuilder<List<AdminAuditEntry>>(
        stream: AdminAuditRepository().watchLatest(),
        builder: (BuildContext context,
            AsyncSnapshot<List<AdminAuditEntry>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const _AuditMessage(
              icon: Icons.lock_outline_rounded,
              title: 'تعذر تحميل سجل النشاط',
              message:
                  'تحقق من نشر قواعد Firestore وأن حسابك يملك صلاحية الإدارة.',
            );
          }

          final List<AdminAuditEntry> entries =
              snapshot.data ?? const <AdminAuditEntry>[];
          if (entries.isEmpty) {
            return const _AuditMessage(
              icon: Icons.history_rounded,
              title: 'لا توجد عمليات مسجلة بعد',
              message:
                  'ستظهر هنا عمليات إضافة المحتوى وتعديله ونشره وتهيئة المكتبة.',
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (BuildContext context, int index) {
              final AdminAuditEntry entry = entries[index];
              final String actionLabel =
                  _actionLabels[entry.action] ?? 'عملية إدارية';
              return Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: RoohTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: RoohTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            entry.entityTitle.isEmpty
                                ? entry.entityId
                                : entry.entityTitle,
                            style: const TextStyle(
                              color: RoohTheme.ink,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFFECEFE7),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            child: Text(
                              actionLabel,
                              style: const TextStyle(
                                color: RoohTheme.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      entry.summary,
                      style: const TextStyle(
                        color: RoohTheme.mutedInk,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      entry.entityPath,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        color: RoohTheme.mutedInk,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${_formatDate(entry.createdAt)} • المدير: ${entry.actorUid}',
                      style: const TextStyle(
                        color: RoohTheme.mutedInk,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _AuditMessage extends StatelessWidget {
  const _AuditMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 44, color: RoohTheme.primary),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: RoohTheme.ink,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: RoohTheme.mutedInk,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
