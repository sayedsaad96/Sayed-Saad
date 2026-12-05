import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/features/work/domain/project.dart';

const String heroTaliaScreenshotAsset = 'assets/images/talia-hero.webp';

final List<Project> portfolioProjects = <Project>[
  Project(
    slug: 'talia-quran',
    title: const LocalizedText(en: 'Talia Quran', ar: 'تالية القرآن'),
    tagline: const LocalizedText(
      en: 'Offline-first Quran reading, spaced-repetition memorization, audio recitation, and a dedicated kids learning journey.',
      ar: 'تطبيق قرآن يعمل بلا اتصال أولاً يجمع قراءة المصحف، والحفظ بالتكرار المتباعد، والتلاوة الصوتية، ومساراً مخصصاً للأطفال.',
    ),
    summary: const LocalizedText(
      en: 'Talia Quran brings Mushaf reading, verse-by-verse recitation playback, adult and kids memorization plans, khatmah tracking, prayer times, and azkar into a calm bilingual experience that works offline on the device with optional Supabase cloud sync.',
      ar: 'يجمع تطبيق تالية القرآن قراءة المصحف، والاستماع للتلاوة آية بآية، وخطط الحفظ للكبار والأطفال، ومتابعة الختمة، ومواقيت الصلاة والأذكار في تجربة هادئة تعمل محلياً بلا اتصال مع مزامنة سحابية اختيارية عبر Supabase.',
    ),
    whatItDoes: const <LocalizedText>[
      LocalizedText(
        en: 'Renders Uthmani Mushaf pages with search, bookmarks, per-ayah notes, daily ayah, and recitation strength highlighting.',
        ar: 'عرض صفحات المصحف بالرسم العثماني مع البحث والعلامات المرجعية وملاحظات الآيات وآية اليوم وتلوين مستوى الحفظ.',
      ),
      LocalizedText(
        en: 'Supports adult daily/custom memorization plans, spaced repetition, and on-device speech-to-text recitation checks including hands-free review.',
        ar: 'دعم خطط الحفظ اليومية والمخصصة للكبار، والتكرار المتباعد، وفحص التلاوة عبر تحويل الكلام إلى نص على الجهاز مع مراجعة بلا لمس الشاشة.',
      ),
      LocalizedText(
        en: 'Provides a dedicated kids journey with guided listen-repeat-recall steps, island stages, and local guardian progress linking.',
        ar: 'توفير رحلة مخصصة للأطفال بخطوات الاستماع والترديد والتسميع، ومراحل متدرجة، ولوحة متابعة لولي الأمر.',
      ),
      LocalizedText(
        en: 'Includes personal and group khatmah tracking, local prayer times with opt-in notifications, seasonal reminders, and local backup/restore.',
        ar: 'تتبّع الختمة الشخصية والجماعية، ومواقيت الصلاة والتنبيهات الاختيارية، والمواسم الهجرية، والنسخ الاحتياطي المحلي والاستعادة.',
      ),
    ],
    howItIsBuilt: const <LocalizedText>[
      LocalizedText(
        en: 'Feature-first clean architecture in Flutter using flutter_bloc Cubits, GoRouter navigation, and manual get_it dependency injection.',
        ar: 'معمارية نظيفة مقسّمة حسب المزايا باستخدام Flutter و flutter_bloc Cubits و GoRouter وحقن اعتمادات يدوي عبر get_it.',
      ),
      LocalizedText(
        en: 'Local-first storage built on Isar, SharedPreferences, and flutter_secure_storage, keeping user progress intact without requiring sign-in.',
        ar: 'تخزين محلي أولاً عبر Isar و SharedPreferences و flutter_secure_storage للحفاظ على تقدم المستخدم دون إلزام بتسجيل الدخول.',
      ),
      LocalizedText(
        en: 'Audio playback powered by just_audio and audio_service with offline audio caching, plus optional Supabase synchronization and Google Play in-app updates.',
        ar: 'تشغيل صوتي عبر just_audio و audio_service مع تنزيل للتلاوات، ومزامنة اختيارية عبر Supabase وتحديثات Google Play داخل التطبيق.',
      ),
    ],
    status: ProjectStatus.published,
    role: const LocalizedText(
      en: 'Developer and publisher',
      ar: 'المطوّر والناشر',
    ),
    platforms: const <LocalizedText>[
      LocalizedText(en: 'Android (Google Play)', ar: 'Android (Google Play)'),
    ],
    stack: const <String>[
      'Flutter',
      'Dart',
      'flutter_bloc',
      'GoRouter',
      'get_it',
      'Isar',
      'Supabase',
      'just_audio',
      'speech_to_text',
      'adhan',
    ],
    screenshots: const <ProjectScreenshot>[
      ProjectScreenshot(
        assetPath: 'assets/images/talia-reading.webp',
        caption: LocalizedText(
          en: 'Mushaf reading and audio recitation',
          ar: 'قراءة المصحف والاستماع للتلاوة',
        ),
        aspectRatio: 540 / 960,
        sourceProvenance: 'Google Play listing com.talia.quran',
      ),
      ProjectScreenshot(
        assetPath: 'assets/images/talia-plan.webp',
        caption: LocalizedText(
          en: 'Custom memorization plan builder',
          ar: 'إعداد خطة الحفظ المخصصة',
        ),
        aspectRatio: 540 / 960,
        sourceProvenance: 'Google Play listing com.talia.quran',
      ),
      ProjectScreenshot(
        assetPath: 'assets/images/talia-khatmah.webp',
        caption: LocalizedText(
          en: 'Personal khatmah progress dashboard',
          ar: 'لوحة متابعة الختمة اليومية',
        ),
        aspectRatio: 540 / 960,
        sourceProvenance: 'Google Play listing com.talia.quran',
      ),
      ProjectScreenshot(
        assetPath: 'assets/images/talia-listen.webp',
        caption: LocalizedText(
          en: 'Guided listen-and-repeat memorization',
          ar: 'جلسة الاستماع والترديد خطوة بخطوة',
        ),
        aspectRatio: 540 / 960,
        sourceProvenance: 'Google Play listing com.talia.quran',
      ),
      ProjectScreenshot(
        assetPath: 'assets/images/talia-kids.webp',
        caption: LocalizedText(
          en: 'Kids Quran journey home screen',
          ar: 'واجهة رحلة القرآن للأطفال',
        ),
        aspectRatio: 540 / 960,
        sourceProvenance: 'Google Play listing com.talia.quran',
      ),
      ProjectScreenshot(
        assetPath: 'assets/images/talia-guardian.webp',
        caption: LocalizedText(
          en: 'Guardian child progress overview',
          ar: 'متابعة تقدم الطفل من لوحة ولي الأمر',
        ),
        aspectRatio: 540 / 960,
        sourceProvenance: 'Google Play listing com.talia.quran',
      ),
    ],
    links: <ProjectLink>[
      ProjectLink(
        kind: ProjectLinkKind.googlePlay,
        uri: Uri.parse(
          'https://play.google.com/store/apps/details?id=com.talia.quran',
        ),
      ),
      ProjectLink(
        kind: ProjectLinkKind.github,
        uri: Uri.parse('https://github.com/sayedsaad96/talia_quran'),
      ),
      ProjectLink(
        kind: ProjectLinkKind.privacyPolicy,
        uri: Uri.parse('https://sayedsaad96.github.io/Talia_Privecy_Policy/'),
      ),
    ],
    lastUpdated: const LocalizedText(en: 'Nov 30, 2026', ar: '30 نوفمبر 2026'),
    featured: true,
  ),
  Project(
    slug: 'annex-group',
    title: const LocalizedText(en: 'Annex Group', ar: 'Annex Group'),
    tagline: const LocalizedText(
      en: 'Field sales order, quotation, return, and Arabic RTL PDF invoicing application for textile and fabric workflows.',
      ar: 'تطبيق لإدارة طلبات البيع وعروض الأسعار والمرتجعات وإصدار فواتير PDF بالعربية RTL لفرق المبيعات في قطاع الغزل والنسيج.',
    ),
    summary: const LocalizedText(
      en: 'Published on Google Play for authorized Annex Group sales teams, this application digitizes standard, yarn, and fabrics/CM sales orders, quotations, returns, customer records, analytics, and bilingual PDF exports without requiring constant connectivity.',
      ar: 'تطبيق منشور على Google Play لفرق مبيعات Annex Group المصرّح لها، يقوم برقمنة أوامر البيع والغزل والأقمشة والتشغيل، وعروض الأسعار، والمرتجعات، وسجلات العملاء، والتحليلات، وتصدير مستندات PDF ثنائية اللغة مع دعم العمل بلا اتصال.',
    ),
    whatItDoes: const <LocalizedText>[
      LocalizedText(
        en: 'Captures standard sales orders, yarn orders with installment tracking, fabrics & CM orders, quotations, and return orders.',
        ar: 'تسجيل أوامر البيع القياسية، وطلبات الغزل مع تتبع الأقساط، وطلبات الأقمشة والتشغيل (CM)، وعروض الأسعار، وأذون المرتجعات.',
      ),
      LocalizedText(
        en: 'Generates formatted Arabic RTL PDF invoices and official authorization letters ready for sharing or local saving.',
        ar: 'توليد فواتير PDF منسقة باللغة العربية RTL وخطابات تفويض رسمية جاهزة للمشاركة أو الحفظ المحلي.',
      ),
      LocalizedText(
        en: 'Maintains customer lookup, price lists, interactive sales analytics charts, and file-based backup and restore.',
        ar: 'إدارة قاعدة بيانات العملاء وقوائم الأسعار، وعرض رسوم بيانية لتحليل المبيعات، والنسخ الاحتياطي والاستعادة عبر الملفات.',
      ),
    ],
    howItIsBuilt: const <LocalizedText>[
      LocalizedText(
        en: 'Built in Flutter with Provider state management and offline-first Hive NoSQL persistence.',
        ar: 'مبني بـ Flutter مع إدارة الحالة عبر Provider وتخزين محلي بلا اتصال عبر Hive.',
      ),
      LocalizedText(
        en: 'Uses the pdf and printing packages with bundled Cairo fonts for clean Arabic RTL document rendering alongside fl_chart analytics.',
        ar: 'يعتمد على حزمتي pdf و printing مع خط Cairo المضمّن لإخراج مستندات عربية RTL دقيقة إلى جانب رسوم fl_chart التحليلية.',
      ),
      LocalizedText(
        en: 'Configured across mobile and desktop targets (Android, iOS, and Windows MSIX packaging).',
        ar: 'مهيأ للعمل عبر الجوال وسطح المكتب بما يشمل Android و iOS وحزم Windows MSIX.',
      ),
    ],
    status: ProjectStatus.published,
    role: const LocalizedText(
      en: 'Developer and publisher',
      ar: 'المطوّر والناشر',
    ),
    platforms: const <LocalizedText>[
      LocalizedText(en: 'Android (Google Play)', ar: 'Android (Google Play)'),
      LocalizedText(
        en: 'Windows / Multi-platform source',
        ar: 'Windows / متعدد المنصات',
      ),
    ],
    stack: const <String>[
      'Flutter',
      'Provider',
      'Hive',
      'PDF / Printing',
      'fl_chart',
      'intl',
      'share_plus',
      'MSIX',
    ],
    screenshots: const <ProjectScreenshot>[
      ProjectScreenshot(
        assetPath: 'assets/images/annex-yarn.webp',
        caption: LocalizedText(
          en: 'Yarn sales order form with Arabic/English fields',
          ar: 'نموذج طلب بيع الغزل بحقول عربية وإنجليزية',
        ),
        aspectRatio: 640 / 1138,
        sourceProvenance: 'Google Play listing com.soukiie.annex_group',
      ),
      ProjectScreenshot(
        assetPath: 'assets/images/annex-fabrics.webp',
        caption: LocalizedText(
          en: 'Fabrics and CM sales order workflow',
          ar: 'مسار طلبات الأقمشة والتشغيل (CM)',
        ),
        aspectRatio: 640 / 1138,
        sourceProvenance: 'Google Play listing com.soukiie.annex_group',
      ),
      ProjectScreenshot(
        assetPath: 'assets/images/annex-return.webp',
        caption: LocalizedText(
          en: 'Return order intake and delivery terms',
          ar: 'شاشة تسجيل المرتجع وشروط التوصيل',
        ),
        aspectRatio: 640 / 1138,
        sourceProvenance: 'Google Play listing com.soukiie.annex_group',
      ),
    ],
    links: <ProjectLink>[
      ProjectLink(
        kind: ProjectLinkKind.googlePlay,
        uri: Uri.parse(
          'https://play.google.com/store/apps/details?id=com.soukiie.annex_group',
        ),
      ),
      ProjectLink(
        kind: ProjectLinkKind.github,
        uri: Uri.parse('https://github.com/sayedsaad96/sales_order_app'),
      ),
    ],
    lastUpdated: const LocalizedText(en: 'Sep 23, 2026', ar: '23 سبتمبر 2026'),
    featured: true,
  ),
  Project(
    slug: 'taskloom',
    title: const LocalizedText(en: 'TaskLoom', ar: 'TaskLoom'),
    tagline: const LocalizedText(
      en: 'Focused personal task manager with due dates, completion filters, and reminders.',
      ar: 'تطبيق عملي لإدارة المهام اليومية مع تواريخ الاستحقاق والتصنيف والتنبيهات.',
    ),
    summary: const LocalizedText(
      en: 'TaskLoom keeps daily tasks, deadlines, and completion progress in a clean, minimal interface designed for work, study, and personal routines.',
      ar: 'يجمع تطبيق TaskLoom المهام اليومية والمواعيد النهائية وحالة الإنجاز في واجهة بسيطة وخالية من التعقيد للعمل والدراسة والأهداف الشخصية.',
    ),
    whatItDoes: const <LocalizedText>[
      LocalizedText(
        en: 'Create, edit, complete, and delete tasks with clear titles, descriptions, and due dates.',
        ar: 'إنشاء المهام وتعديلها وتحديد إنجازها أو حذفها مع العناوين والوصف وتواريخ الاستحقاق.',
      ),
      LocalizedText(
        en: 'Filter tasks across All, Completed, and Pending views with remaining task counts.',
        ar: 'تصفية المهام بين الكل والمكتملة والمعلّقة مع عدّاد واضح للمهام المتبقية.',
      ),
      LocalizedText(
        en: 'Includes theme switching and reminder support to keep upcoming deadlines visible.',
        ar: 'دعم تبديل المظهر والتنبيهات للمساعدة على متابعة المواعيد النهائية.',
      ),
    ],
    howItIsBuilt: const <LocalizedText>[
      LocalizedText(
        en: 'Built as a lightweight Flutter Android application structured around task list filtering and task detail states.',
        ar: 'مبني بتقنية Flutter لنظام Android بهيكل خفيف يركّز على تصفية قائمة المهام وحالات تفاصيل المهمة.',
      ),
      LocalizedText(
        en: 'Published on Google Play under the developer account with Material components and dark/light surface support.',
        ar: 'منشور على متجر Google Play ضمن حساب المطور مع دعم المظهر الفاتح والداكن.',
      ),
    ],
    status: ProjectStatus.published,
    role: const LocalizedText(
      en: 'Developer and publisher',
      ar: 'المطوّر والناشر',
    ),
    platforms: const <LocalizedText>[
      LocalizedText(en: 'Android (Google Play)', ar: 'Android (Google Play)'),
    ],
    stack: const <String>['Flutter', 'Dart', 'Android'],
    screenshots: const <ProjectScreenshot>[
      ProjectScreenshot(
        assetPath: 'assets/images/taskloom-tasks.webp',
        caption: LocalizedText(
          en: 'Task list with All / Completed / Pending filters',
          ar: 'قائمة المهام مع فلاتر الكل والمكتمل والمعلّق',
        ),
        aspectRatio: 560 / 1213,
        sourceProvenance: 'Google Play listing com.soukiie.taskloom',
      ),
      ProjectScreenshot(
        assetPath: 'assets/images/taskloom-details.webp',
        caption: LocalizedText(
          en: 'Task detail view with completion and edit actions',
          ar: 'تفاصيل المهمة وإجراءات التعديل والإتمام',
        ),
        aspectRatio: 560 / 1213,
        sourceProvenance: 'Google Play listing com.soukiie.taskloom',
      ),
    ],
    links: <ProjectLink>[
      ProjectLink(
        kind: ProjectLinkKind.googlePlay,
        uri: Uri.parse(
          'https://play.google.com/store/apps/details?id=com.soukiie.taskloom',
        ),
      ),
    ],
    lastUpdated: const LocalizedText(en: 'Oct 20, 2025', ar: '20 أكتوبر 2025'),
    featured: true,
  ),
  Project(
    slug: 'talentedin',
    title: const LocalizedText(en: 'TalentedIn', ar: 'TalentedIn'),
    tagline: const LocalizedText(
      en: 'Early Flutter and Firebase social platform connecting creative talent to share work and collaborate.',
      ar: 'تطبيق اجتماعي مبكر بـ Flutter و Firebase يربط أصحاب المواهب الفنية لمشاركة أعمالهم والتعاون في المشاريع.',
    ),
    summary: const LocalizedText(
      en: 'First released on Google Play in July 2020, TalentedIn gives artists and creators a space to sign in, publish visual and video pieces, discover peers, and collaborate on artistic projects.',
      ar: 'أُطلق على Google Play في يوليو 2020 لمنح الموهوبين والفنانين مساحة لتسجيل الدخول ومشاركة أعمالهم المرئية واكتشاف الآخرين والتعاون في مشاريع إبداعية.',
    ),
    whatItDoes: const <LocalizedText>[
      LocalizedText(
        en: 'Google Sign-In onboarding backed by Firebase Authentication.',
        ar: 'تسجيل الدخول بحساب Google عبر Firebase Authentication.',
      ),
      LocalizedText(
        en: 'Media post publishing, activity feed notifications, search, and user profile pages.',
        ar: 'نشر المشاركات والوسائط، وتنبيهات التفاعل، والبحث، وصفحات الملفات الشخصية.',
      ),
    ],
    howItIsBuilt: const <LocalizedText>[
      LocalizedText(
        en: 'Built with Flutter and Firebase (Auth, Cloud Firestore, Storage, Cloud Messaging, and Analytics).',
        ar: 'مبني باستخدام Flutter وخدمات Firebase (Auth و Cloud Firestore و Storage و Messaging و Analytics).',
      ),
      LocalizedText(
        en: 'Includes image picking/compression, video playback, geolocation tagging, and real-time streams via rxdart.',
        ar: 'يتضمن اختيار الصور ومعالجتها، وتشغيل الفيديو، وتحديد الموقع، وتدفقات البيانات الفورية عبر rxdart.',
      ),
    ],
    status: ProjectStatus.published,
    role: const LocalizedText(
      en: 'Developer and publisher',
      ar: 'المطوّر والناشر',
    ),
    platforms: const <LocalizedText>[
      LocalizedText(en: 'Android (Google Play)', ar: 'Android (Google Play)'),
    ],
    stack: const <String>[
      'Flutter',
      'Firebase Auth',
      'Cloud Firestore',
      'Firebase Storage',
      'Firebase Messaging',
      'Google Sign-In',
    ],
    screenshots: const <ProjectScreenshot>[
      ProjectScreenshot(
        assetPath: 'assets/images/talentedin-signin.webp',
        caption: LocalizedText(
          en: 'TalentedIn Google Sign-In screen (2020)',
          ar: 'شاشة تسجيل الدخول في TalentedIn (2020)',
        ),
        aspectRatio: 560 / 953,
        sourceProvenance: 'Google Play listing com.soukiie.talentedin',
      ),
      ProjectScreenshot(
        assetPath: 'assets/images/talentedin-upload.webp',
        caption: LocalizedText(
          en: 'Post upload flow and curved bottom navigation',
          ar: 'شاشة رفع المشاركات وشريط التنقل السفلي',
        ),
        aspectRatio: 560 / 959,
        sourceProvenance: 'Google Play listing com.soukiie.talentedin',
      ),
    ],
    links: <ProjectLink>[
      ProjectLink(
        kind: ProjectLinkKind.googlePlay,
        uri: Uri.parse(
          'https://play.google.com/store/apps/details?id=com.soukiie.talentedin',
        ),
      ),
      ProjectLink(
        kind: ProjectLinkKind.github,
        uri: Uri.parse('https://github.com/sayedsaad96/TalentedIn'),
      ),
    ],
    lastUpdated: const LocalizedText(en: 'Jul 4, 2020', ar: '4 يوليو 2020'),
    isEarlierWork: true,
  ),
  Project(
    slug: 'mini-business-os',
    title: const LocalizedText(en: 'Mini Business OS', ar: 'Mini Business OS'),
    tagline: const LocalizedText(
      en: 'Arabic-first retail operations system for Windows desktop and Android, built around local SQLite.',
      ar: 'نظام تشغيل تجاري عربي أولاً للمحلات على Windows و Android، مبني حول قاعدة بيانات SQLite محلية.',
    ),
    summary: const LocalizedText(
      en: 'Currently in active development, Mini Business OS combines point-of-sale, purchases, inventory, returns, shifts, expenses, parties, reporting, and local backups in a single offline-first operational app without ERP overhead.',
      ar: 'مشروع قيد التطوير الفعلي يجمع المبيعات والمشتريات والمخزون والمرتجعات والورديات والمصروفات والعملاء والموردين والتقارير والنسخ الاحتياطي المحلي في تطبيق تشغيلي يعمل بلا اتصال دون تعقيدات أنظمة ERP.',
    ),
    whatItDoes: const <LocalizedText>[
      LocalizedText(
        en: 'Covers sales, purchases, returns, inventory, shift tracking, expenses, customer/supplier parties, and operational reports.',
        ar: 'يغطي المبيعات والمشتريات والمرتجعات والمخزون وإدارة الورديات والمصروفات وحسابات الأطراف والتقارير التشغيلية.',
      ),
      LocalizedText(
        en: 'Models branch-level operational sessions with staff PIN rotation, approval limits, local backup/restore, and optional remote sync.',
        ar: 'يدعم جلسات تشغيل الفرع مع تبديل الموظفين برمز PIN وحدود الموافقات والنسخ الاحتياطي المحلي والمزامنة الاختيارية.',
      ),
    ],
    howItIsBuilt: const <LocalizedText>[
      LocalizedText(
        en: 'Local persistence engineered on SQLite through Drift alongside encrypted storage via flutter_secure_storage and pointycastle.',
        ar: 'تخزين محلي عبر SQLite باستخدام Drift مع تشفير للبيانات الحساسة عبر flutter_secure_storage و pointycastle.',
      ),
      LocalizedText(
        en: 'Uses flutter_bloc, GoRouter, get_it, equatable, pdf/csv export, and optional supabase_flutter synchronization.',
        ar: 'يعتمد على flutter_bloc و GoRouter و get_it و equatable وتصدير PDF/CSV مع تكامل اختياري لـ supabase_flutter.',
      ),
      LocalizedText(
        en: 'Enforces analysis, widget/unit tests, integration_test, and Windows/Android builds through GitHub Actions CI.',
        ar: 'مدعوم بفحوص التحليل الساكن واختبارات الوحدات والتكامل وبناءات Windows و Android عبر GitHub Actions CI.',
      ),
    ],
    status: ProjectStatus.inDevelopment,
    role: const LocalizedText(
      en: 'Flutter developer (in development)',
      ar: 'مطوّر Flutter (قيد التطوير)',
    ),
    platforms: const <LocalizedText>[
      LocalizedText(en: 'Windows Desktop', ar: 'Windows لسطح المكتب'),
      LocalizedText(en: 'Android', ar: 'Android'),
    ],
    stack: const <String>[
      'Flutter',
      'Drift (SQLite)',
      'flutter_bloc',
      'GoRouter',
      'get_it',
      'Supabase',
      'PDF & CSV',
      'integration_test',
    ],
    screenshots: const <ProjectScreenshot>[],
    links: <ProjectLink>[
      ProjectLink(
        kind: ProjectLinkKind.github,
        uri: Uri.parse('https://github.com/sayedsaad96/mini_business_os'),
      ),
    ],
    lastUpdated: const LocalizedText(en: 'In development', ar: 'قيد التطوير'),
  ),
];

Project? findProjectBySlug(String slug) {
  for (final project in portfolioProjects) {
    if (project.slug == slug) return project;
  }
  return null;
}

({Project? previous, Project? next}) adjacentProjectsFor(String slug) {
  final index = portfolioProjects.indexWhere((p) => p.slug == slug);
  if (index == -1) return (previous: null, next: null);
  final prev = index > 0 ? portfolioProjects[index - 1] : null;
  final next = index + 1 < portfolioProjects.length
      ? portfolioProjects[index + 1]
      : null;
  return (previous: prev, next: next);
}
