import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../data/admin_reports_repository.dart';

class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  late final AdminReportsRepository _repository = AdminReportsRepository();
  late Future<AdminReports> _report = _repository.fetch();

  void _refresh() {
    setState(() => _report = _repository.fetch());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير والإحصاءات'),
        actions: <Widget>[
          IconButton(
            tooltip: 'تحديث الإحصاءات',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<AdminReports>(
        future: _report,
        builder: (BuildContext context, AsyncSnapshot<AdminReports> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return _ReportMessage(
              icon: Icons.cloud_off_outlined,
              title: 'تعذر تحميل الإحصاءات',
              message:
                  'تحقق من اتصال Firestore وصلاحية المدير، ثم حاول التحديث.',
              onRetry: _refresh,
            );
          }

          final AdminReports report = snapshot.data!;
          final List<_ReportMetric> metrics = <_ReportMetric>[
            _ReportMetric(
              title: 'الحسابات المسجلة',
              value: report.totalUsers,
              icon: Icons.people_alt_outlined,
            ),
            _ReportMetric(
              title: 'التصنيفات',
              value: report.categories,
              icon: Icons.category_outlined,
            ),
            _ReportMetric(
              title: 'المواد المنشورة',
              value: report.publishedMaterials,
              icon: Icons.auto_stories_outlined,
            ),
            _ReportMetric(
              title: 'الكورسات المجانية',
              value: report.freeCourses,
              icon: Icons.school_outlined,
            ),
            _ReportMetric(
              title: 'البرامج المجانية',
              value: report.freePrograms,
              icon: Icons.flag_outlined,
            ),
            _ReportMetric(
              title: 'عمليات الإدارة المسجلة',
              value: report.auditEntries,
              icon: Icons.history_rounded,
            ),
          ];

          return ListView(
            padding: const EdgeInsets.all(18),
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFECEFE7),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'ملخص مجمّع للمكتبة والحسابات. لا تعرض هذه الصفحة بيانات شخصية للمستخدمين.',
                  style: TextStyle(
                    color: RoohTheme.mutedInk,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: metrics.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.35,
                ),
                itemBuilder: (BuildContext context, int index) {
                  return _ReportMetricCard(metric: metrics[index]);
                },
              ),
              const SizedBox(height: 12),
              const Text(
                'تُجلب الأرقام عند فتح الصفحة، ويمكن تحديثها يدوياً. قد تتغير عند إضافة مستخدمين أو نشر محتوى جديد.',
                style: TextStyle(
                  color: RoohTheme.mutedInk,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ReportMetric {
  const _ReportMetric({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final int value;
  final IconData icon;
}

class _ReportMetricCard extends StatelessWidget {
  const _ReportMetricCard({required this.metric});

  final _ReportMetric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: RoohTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RoohTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Icon(metric.icon, color: RoohTheme.primary, size: 23),
          Text(
            metric.value.toString(),
            style: const TextStyle(
              color: RoohTheme.ink,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            metric.title,
            style: const TextStyle(
              color: RoohTheme.mutedInk,
              fontSize: 12,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportMessage extends StatelessWidget {
  const _ReportMessage({
    required this.icon,
    required this.title,
    required this.message,
    required this.onRetry,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onRetry;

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
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}
