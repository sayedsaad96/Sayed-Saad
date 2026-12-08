import 'package:sayed_saad_portfolio/core/localization/localized_text.dart';
import 'package:sayed_saad_portfolio/features/content/domain/content_models.dart';

const String profilePortraitAsset = 'assets/images/profile.jpg';

const List<ServiceItem> portfolioServices = <ServiceItem>[
  ServiceItem(
    id: 'mobile-development',
    projectType: InquiryProjectType.mobile,
    title: LocalizedText(en: 'Mobile development', ar: 'تطوير تطبيقات الجوال'),
    deliverable: LocalizedText(
      en: 'Production Android and iOS applications in Flutter with offline-first storage, clean state management, and native Arabic/English interfaces.',
      ar: 'تطبيقات إنتاجية لنظامي Android و iOS مبنية بـ Flutter مع تخزين محلي يعمل بلا اتصال أولاً، وإدارة حالة منظمة، وواجهات عربية وإنجليزية متكافئة.',
    ),
    whoItSuits: LocalizedText(
      en: 'Founders and product teams launching consumer apps or field tools that must feel dependable on everyday phones.',
      ar: 'المؤسسين وفرق المنتجات التي تطلق تطبيقات للمستخدمين أو أدوات ميدانية تحتاج اعتمادية عالية على الهواتف اليومية.',
    ),
  ),
  ServiceItem(
    id: 'web-development',
    projectType: InquiryProjectType.web,
    title: LocalizedText(en: 'Web development', ar: 'تطوير منتجات الويب'),
    deliverable: LocalizedText(
      en: 'Responsive browser applications and operational dashboards engineered with accessible keyboard navigation, clean URLs, and bilingual layouts.',
      ar: 'تطبيقات متصفح ولوحات تشغيل متجاوبة مبنية مع تنقل واضح بلوحة المفاتيح، وروابط نظيفة، وتخطيط ثنائي اللغة.',
    ),
    whoItSuits: LocalizedText(
      en: 'Businesses and teams needing shared web portals, admin consoles, or unified Flutter codebases across web and mobile.',
      ar: 'الشركات والفرق التي تحتاج بوابات ويب أو لوحات إدارة أو قاعدة شيفرة موحدة بـ Flutter عبر الويب والجوال.',
    ),
  ),
  ServiceItem(
    id: 'mvp-development',
    projectType: InquiryProjectType.mvp,
    title: LocalizedText(en: 'MVP development', ar: 'بناء المنتج الأولي (MVP)'),
    deliverable: LocalizedText(
      en: 'A scoped, shippable first release focused on the core workflow—built cleanly so you can test with real users without rewriting later.',
      ar: 'إصدار أولي محدّد النطاق وجاهز للإطلاق يركّز على مسار العمل الأساسي ببنية نظيفة تتيح الاختبار مع مستخدمين فعليين دون إعادة كتابة لاحقاً.',
    ),
    whoItSuits: LocalizedText(
      en: 'Early-stage founders validating a concrete product hypothesis before committing to a large engineering team.',
      ar: 'المؤسسين في المراحل المبكرة الراغبين في اختبار فكرة منتج واضحة عملياً قبل التوسع في فريق تقني كبير.',
    ),
  ),
  ServiceItem(
    id: 'business-solutions',
    projectType: InquiryProjectType.business,
    title: LocalizedText(
      en: 'Business digital solutions',
      ar: 'حلول رقمية للأعمال',
    ),
    deliverable: LocalizedText(
      en: 'Tailored internal tools for sales orders, inventory, invoicing, Arabic RTL PDF exports, and optional cloud sync.',
      ar: 'أدوات داخلية مخصصة لطلبات البيع والمخزون والفوترة وتصدير مستندات PDF باللغة العربية RTL مع خيارات مزامنة سحابية عند الحاجة.',
    ),
    whoItSuits: LocalizedText(
      en: 'Commercial and retail operations replacing paper logs or fragmented spreadsheets with focused desktop and mobile tools.',
      ar: 'الأنشطة التجارية ومحلات التجزئة التي تستبدل السجلات الورقية أو الجداول المتفرقة بأدوات تشغيل عملية على الحاسوب والجوال.',
    ),
  ),
  ServiceItem(
    id: 'cross-platform-delivery',
    projectType: InquiryProjectType.mobile,
    title: LocalizedText(
      en: 'Cross-platform delivery',
      ar: 'التسليم متعدد المنصات',
    ),
    deliverable: LocalizedText(
      en: 'One Flutter codebase for Android, iOS, Windows, and web, with shared domain logic and platform-specific packaging.',
      ar: 'قاعدة شيفرة Flutter واحدة لـ Android و iOS و Windows والويب، مع منطق مجال مشترك وحزم خاصة بكل منصة.',
    ),
    whoItSuits: LocalizedText(
      en: 'Teams that need the same product on more than one platform without maintaining separate codebases.',
      ar: 'الفرق التي تحتاج المنتج نفسه على أكثر من منصة دون صيانة قواعد شيفرة منفصلة.',
    ),
  ),
  ServiceItem(
    id: 'offline-first-backends',
    projectType: InquiryProjectType.business,
    title: LocalizedText(
      en: 'Offline-first backends & sync',
      ar: 'الخدمات الخلفية والمزامنة بلا اتصال',
    ),
    deliverable: LocalizedText(
      en: 'Local SQLite or Isar persistence, optional Supabase or Firebase sync, authentication, and backup/restore designed for unreliable connectivity.',
      ar: 'تخزين محلي عبر SQLite أو Isar، ومزامنة اختيارية مع Supabase أو Firebase، ومصادقة، ونسخ احتياطي واستعادة مصممة للشبكات غير المستقرة.',
    ),
    whoItSuits: LocalizedText(
      en: 'Field tools and business systems that cannot depend on a stable connection.',
      ar: 'الأدوات الميدانية وأنظمة الأعمال التي لا يمكنها الاعتماد على اتصال مستقر.',
    ),
  ),
];

const AboutContent portfolioAbout = AboutContent(
  paragraphs: <LocalizedText>[
    LocalizedText(
      en: 'Based in Cairo, I work across the commercial and engineering sides of software. With academic roots in Economics and Political Science at Cairo University (FEPS) and hands-on experience as a Key Account Manager, I approach software by asking how people actually work before choosing a package or screen layout.',
      ar: 'أعمل من القاهرة عند نقطة التقاء الجوانب التجارية والهندسية في بناء البرمجيات. بخلفية أكاديمية من كلية الاقتصاد والعلوم السياسية بجامعة القاهرة (FEPS) وخبرة عملية كـ Key Account Manager، أبدأ دائماً بفهم طريقة عمل الأشخاص فعلياً قبل اختيار المكتبات أو تصميم الشاشات.',
    ),
    LocalizedText(
      en: 'In code, that means practical architecture, bilingual Arabic and English fluency treated as first-class craft, and offline-capable applications built to stay reliable outside ideal network conditions.',
      ar: 'وعلى مستوى الهندسة، ينعكس ذلك في معمارية عملية، وإتقان متكافئ للغتين العربية والإنجليزية بوصفه جزءاً أساسياً من جودة المنتج، وتطبيقات قادرة على العمل بلا اتصال بثبات في ظروف الشبكة الواقعية.',
    ),
  ],
  facts: <AboutFact>[
    AboutFact(
      label: LocalizedText(en: 'Location', ar: 'الموقع'),
      value: LocalizedText(en: 'Cairo, Egypt', ar: 'القاهرة، مصر'),
    ),
    AboutFact(
      label: LocalizedText(en: 'Education', ar: 'الدراسة'),
      value: LocalizedText(
        en: 'FEPS, Cairo University',
        ar: 'كلية الاقتصاد والعلوم السياسية، جامعة القاهرة (FEPS)',
      ),
    ),
    AboutFact(
      label: LocalizedText(en: 'Background', ar: 'الخلفية المهنية'),
      value: LocalizedText(
        en: 'Key Account Manager & Freelance Flutter Developer',
        ar: 'Key Account Manager ومطوّر Flutter مستقل',
      ),
    ),
    AboutFact(
      label: LocalizedText(en: 'Languages', ar: 'اللغات'),
      value: LocalizedText(
        en: 'Arabic (native) · English',
        ar: 'العربية (اللغة الأم) · الإنجليزية',
      ),
    ),
  ],
);

const List<ExpertiseGroup> portfolioExpertise = <ExpertiseGroup>[
  ExpertiseGroup(
    id: 'ui-routing',
    title: LocalizedText(
      en: 'Cross-Platform UI & Localization',
      ar: 'واجهات متعددة المنصات والتعريب',
    ),
    summary: LocalizedText(
      en: 'Bilingual RTL/LTR interfaces, declarative deep linking, and responsive layouts across mobile, desktop, and web.',
      ar: 'واجهات ثنائية اللغة (RTL/LTR)، وتوجيه تصريحي للروابط العميقة، وتخطيطات متجاوبة للجوال وسطح المكتب والويب.',
    ),
    capabilities: <String>[
      'Flutter & Dart',
      'GoRouter',
      'ARB Localization (RTL/LTR)',
      'Adaptive LayoutBuilder',
    ],
    projectSlug: 'talia-quran',
    projectTitle: LocalizedText(en: 'Talia Quran', ar: 'تالية القرآن'),
  ),
  ExpertiseGroup(
    id: 'state-architecture',
    title: LocalizedText(
      en: 'State Management & Clean Architecture',
      ar: 'إدارة الحالة والمعمارية النظيفة',
    ),
    summary: LocalizedText(
      en: 'Feature-first separation across domain, data, and presentation layers using the state tool that fits the product.',
      ar: 'فصل واضح للمزايا بين طبقات النطاق والبيانات والعرض مع اختيار أداة إدارة الحالة المناسبة لحجم المنتج.',
    ),
    capabilities: <String>[
      'flutter_bloc / Cubit',
      'Riverpod',
      'Provider',
      'get_it & dartz',
    ],
    projectSlug: 'mini-business-os',
    projectTitle: LocalizedText(en: 'Mini Business OS', ar: 'Mini Business OS'),
  ),
  ExpertiseGroup(
    id: 'offline-storage',
    title: LocalizedText(
      en: 'Offline-First Local Persistence',
      ar: 'التخزين المحلي والعمل بلا اتصال',
    ),
    summary: LocalizedText(
      en: 'Durable local databases, encrypted credential storage, and file-based backup/restore workflows.',
      ar: 'قواعد بيانات محلية متينة، وتخزين آمن للبيانات الحساسة، وآليات نسخ احتياطي واستعادة عبر الملفات.',
    ),
    capabilities: <String>[
      'Isar',
      'Drift (SQLite)',
      'Hive',
      'SharedPreferences & Secure Storage',
    ],
    projectSlug: 'mini-business-os',
    projectTitle: LocalizedText(en: 'Mini Business OS', ar: 'Mini Business OS'),
  ),
  ExpertiseGroup(
    id: 'cloud-backends',
    title: LocalizedText(
      en: 'Cloud Sync & Backends',
      ar: 'المزامنة السحابية والخدمات الخلفية',
    ),
    summary: LocalizedText(
      en: 'Optional remote synchronization, authentication, real-time collections, and typed HTTP integrations.',
      ar: 'مزامنة سحابية اختيارية، ومصادقة مستخدمين، وقواعد بيانات فورية، وتكاملات HTTP منظمة.',
    ),
    capabilities: <String>[
      'Supabase',
      'Firebase Auth & Firestore',
      'Firebase Storage & Messaging',
      'REST HTTP Clients',
    ],
    projectSlug: 'talentedin',
    projectTitle: LocalizedText(en: 'TalentedIn', ar: 'TalentedIn'),
  ),
  ExpertiseGroup(
    id: 'media-documents',
    title: LocalizedText(
      en: 'Documents, Audio & Domain Tooling',
      ar: 'المستندات والصوتيات وأدوات المجال',
    ),
    summary: LocalizedText(
      en: 'Arabic RTL PDF invoices, charts, audio playback, speech recognition, and scheduled local notifications.',
      ar: 'فواتير PDF بالعربية RTL، ورسوم بيانية، وتشغيل صوتيات، وتحويل الكلام إلى نص، وإشعارات مجدولة محلياً.',
    ),
    capabilities: <String>[
      'PDF & Printing (Arabic RTL)',
      'fl_chart',
      'just_audio & speech_to_text',
      'Local Notifications & Workmanager',
    ],
    projectSlug: 'annex-group',
    projectTitle: LocalizedText(en: 'Annex Group', ar: 'Annex Group'),
  ),
  ExpertiseGroup(
    id: 'testing-delivery',
    title: LocalizedText(
      en: 'Testing & Multi-Platform Delivery',
      ar: 'الاختبارات والإطلاق متعدد المنصات',
    ),
    summary: LocalizedText(
      en: 'Automated unit, widget, and integration suites paired with CI gates and store-ready builds.',
      ar: 'حزم اختبارات للوحدات والواجهات والتكامل مدعومة بمسارات CI وبناءات جاهزة للنشر.',
    ),
    capabilities: <String>[
      'Unit & Widget Tests',
      'integration_test',
      'GitHub Actions CI',
      'Google Play & Windows MSIX',
    ],
    projectSlug: 'talia-quran',
    projectTitle: LocalizedText(en: 'Talia Quran', ar: 'تالية القرآن'),
  ),
];

const List<ProcessStep> portfolioProcessSteps = <ProcessStep>[
  ProcessStep(
    number: '01',
    title: LocalizedText(en: 'Discover', ar: 'استكشاف'),
    description: LocalizedText(
      en: 'Align on the operational problem, target users, constraints, and what must stay offline or bilingual from day one.',
      ar: 'نتفق على المشكلة التشغيلية، والمستخدمين المستهدفين، والقيود الواقعية، وما يجب أن يعمل بلا اتصال أو بثنائية اللغة منذ البداية.',
    ),
  ),
  ProcessStep(
    number: '02',
    title: LocalizedText(en: 'Scope', ar: 'تحديد النطاق'),
    description: LocalizedText(
      en: 'Define the concrete milestones, data contracts, and core screens needed for a focused, testable release.',
      ar: 'نحدد المعالم الواضحة، وعقود البيانات، والشاشات الأساسية اللازمة لإصدار مركز وقابل للاختبار.',
    ),
  ),
  ProcessStep(
    number: '03',
    title: LocalizedText(
      en: 'Build in short cycles',
      ar: 'بناء على دورات قصيرة',
    ),
    description: LocalizedText(
      en: 'Deliver working slices with automated checks so you review real screens and flows continuously rather than waiting for a final reveal.',
      ar: 'تسليم أجزاء عاملة مصحوبة باختبارات آلية لتراجع الشاشات والتدفقات الفعلية باستمرار بدلاً من الانتظار حتى النهاية.',
    ),
  ),
  ProcessStep(
    number: '04',
    title: LocalizedText(en: 'Ship and improve', ar: 'الإطلاق والتحسين'),
    description: LocalizedText(
      en: 'Package for Google Play, desktop, or web, verify real-world usage edge cases, and refine based on actual feedback.',
      ar: 'تجهيز الحزم لمتجر Google Play أو سطح المكتب أو الويب، والتحقق من حالات الاستخدام الفعلية، والتحسين بناءً على التجربة الحقيقية.',
    ),
  ),
];
