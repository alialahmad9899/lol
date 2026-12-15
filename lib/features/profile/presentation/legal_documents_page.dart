import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

enum LegalDocumentType { privacy, terms }

class LegalDocumentPage extends StatelessWidget {
  const LegalDocumentPage({super.key, required this.type});

  final LegalDocumentType type;

  @override
  Widget build(BuildContext context) {
    final bool isPrivacy = type == LegalDocumentType.privacy;
    final List<_LegalSection> sections = isPrivacy
        ? const <_LegalSection>[
            _LegalSection(title: '1. البيانات التي نستخدمها', body: 'عند إنشاء الحساب نعالج البريد الإلكتروني وكلمة المرور عبر Firebase Authentication. وقد تضيف إلى ملفك اسمك وعمرك وجنسك والمدينة والدولة والاهتمامات والهدف الشخصي وتفضيلات المحتوى والوقت. كما نحفظ العناصر التي تضيفها إلى مكتبتك وتقدمك في المواد والكورسات والبرامج.'),
            _LegalSection(title: '2. لماذا نستخدم البيانات؟', body: 'نستخدم البيانات لإنشاء الحساب وتأمينه، وإظهار ملفك الشخصي، وحفظ اختياراتك وتقدمك، وتخصيص اقتراحات المحتوى، وإدارة الخدمة ومعالجة الأعطال.'),
            _LegalSection(title: '3. الموقع والبيانات التقنية', body: 'لا يطلب الإصدار الأول عنوان منزلك أو موقعك الجغرافي الدقيق. المدينة والدولة حقول اختيارية تدخلها بنفسك. قد تعالج Google/Firebase بيانات تقنية أساسية لازمة لتشغيل خدمات المصادقة وقاعدة البيانات وحمايتها.'),
            _LegalSection(title: '4. مشاركة البيانات', body: 'تُعالج بيانات الحساب والمحتوى بواسطة خدمات Firebase التابعة لـ Google بوصفها البنية التقنية للتطبيق. لا نبيع بياناتك الشخصية. الإصدار الأول لا يتضمن إعلانات أو مدفوعات داخل التطبيق.'),
            _LegalSection(title: '5. مدة الاحتفاظ والحذف', body: 'نحتفظ ببيانات الحساب ما دام الحساب قائماً أو بقدر ما يلزم لتشغيل الخدمة وحماية حقوقها. يمكنك حذف حسابك من صفحة حسابي؛ يحاول التطبيق حذف ملفك ومحفوظاتك وتقدمك وتسجيلاتك ثم حذف حساب المصادقة. وقد تبقى سجلات تقنية لدى مزود الخدمة وفق سياساته ومدد الاحتفاظ لديه.'),
            _LegalSection(title: '6. حماية البيانات', body: 'نستخدم Firebase Authentication وقواعد أمان Firestore لتقييد الوصول إلى بيانات الحساب. لا توجد وسيلة نقل أو تخزين آمنة بصورة مطلقة، لذلك ننصحك باستخدام كلمة مرور قوية وعدم مشاركتها.'),
            _LegalSection(title: '7. العمر', body: 'رُوح غير مخصص لمن هم دون 13 عاماً. لا تُنشئ حساباً إذا كنت دون هذا العمر.'),
            _LegalSection(title: '8. التواصل والتحديثات', body: 'يجب على إدارة المشروع إضافة بيانات الجهة المسؤولة وبريد التواصل الرسمي ومراجعة هذه السياسة قانونياً قبل النشر العام.'),
          ]
        : const <_LegalSection>[
            _LegalSection(title: '1. قبول الشروط', body: 'بإنشاء حساب أو استخدام رُوح، تقر بأنك قرأت شروط الاستخدام وسياسة الخصوصية ووافقت عليهما. يجب أن يكون عمرك 13 عاماً على الأقل.'),
            _LegalSection(title: '2. طبيعة الخدمة', body: 'رُوح مساحة عربية للمحتوى التوعوي وتمارين الوعي الذاتي والتركيز والاسترخاء وبناء العادات. قد تتغير المواد والميزات أو تتوقف بعض الأجزاء للصيانة أو التطوير.'),
            _LegalSection(title: '3. الحساب ومسؤوليتك', body: 'أنت مسؤول عن دقة البيانات التي تقدمها وعن سرية كلمة المرور وعن الأنشطة التي تتم عبر حسابك. لا تستخدم التطبيق لانتحال شخصية الغير أو لنشر محتوى مخالف أو لإساءة استخدام الخدمة.'),
            _LegalSection(title: '4. المحتوى وحدود الاستخدام', body: 'المواد والتمارين داخل التطبيق لأغراض التوعية والتثقيف العام فقط. لا تشكل تشخيصاً أو علاجاً طبياً أو نفسياً، ولا تغني عن استشارة مختص مؤهل. لا تعتمد على التطبيق في حالات الطوارئ أو الخطر المباشر.'),
            _LegalSection(title: '5. المحتوى والملكية', body: 'تعود حقوق المواد والعلامة والشعار إلى أصحابها أو أصحاب التراخيص المناسبة. لا تنسخ أو تعِد نشر المحتوى أو تستخدمه تجارياً دون إذن من صاحب الحق.'),
            _LegalSection(title: '6. الإصدار المجاني', body: 'الإصدار الأول مجاني، ولا يتضمن اشتراكات أو شراء محتوى أو طلبات دفع. أي نموذج تجاري مستقبلي سيخضع لشروط محدثة قبل تفعيله.'),
            _LegalSection(title: '7. توفر الخدمة وإنهاء الحساب', body: 'قد تتأثر الخدمة بتوفر الإنترنت أو خدمات Firebase أو أعمال الصيانة. يمكنك حذف حسابك من صفحة حسابي؛ حذف الحساب إجراء نهائي ويزيل بياناتك التطبيقية التي يستطيع التطبيق الوصول إليها.'),
            _LegalSection(title: '8. التعديلات والتواصل', body: 'قد تُحدّث هذه الشروط عند إضافة ميزات جديدة. يجب إضافة بيانات التواصل الرسمية والجهة القانونية المسؤولة ومراجعة النص قانونياً قبل الإطلاق العام.'),
          ];

    return Scaffold(
      appBar: AppBar(title: Text(isPrivacy ? 'سياسة الخصوصية' : 'شروط الاستخدام')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: <Widget>[
          const Center(child: Icon(Icons.self_improvement_rounded, size: 38, color: RoohTheme.primary)),
          const SizedBox(height: 10),
          Text(
            isPrivacy ? 'خصوصيتك في رُوح' : 'استخدام رُوح',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: RoohTheme.ink),
          ),
          const SizedBox(height: 6),
          const Text('آخر تحديث: 15 كانون الأول 2026 — الإصدار 1.0', textAlign: TextAlign.center, style: TextStyle(color: RoohTheme.mutedInk, fontSize: 12)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFFF3EFE8), borderRadius: BorderRadius.circular(14)),
            child: Text(
              isPrivacy
                  ? 'هذه صياغة أولية تعكس وظائف الإصدار الأول الحالية. يجب استكمال بيانات الجهة المسؤولة ووسيلة التواصل ومراجعتها قانونياً قبل النشر العام.'
                  : 'هذه شروط الإصدار الأول المجاني. يجب استكمال بيانات الجهة المسؤولة ووسيلة التواصل ومراجعتها قانونياً قبل النشر العام.',
              style: const TextStyle(height: 1.6, color: RoohTheme.ink),
            ),
          ),
          const SizedBox(height: 16),
          for (final _LegalSection section in sections) ...<Widget>[
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: RoohTheme.surface, border: Border.all(color: RoohTheme.border), borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(section.title, style: const TextStyle(fontWeight: FontWeight.w800, color: RoohTheme.ink)),
                  const SizedBox(height: 8),
                  Text(section.body, style: const TextStyle(height: 1.7, color: RoohTheme.mutedInk)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LegalSection {
  const _LegalSection({required this.title, required this.body});
  final String title;
  final String body;
}
