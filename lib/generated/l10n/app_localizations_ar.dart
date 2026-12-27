// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get onboardingTitle1 => 'حلّل أرضك\nباستعمال صورة واحدة';

  @override
  String get onboardingDesc1 =>
      'التقط صورة لأرضك وسيقوم التطبيق بتحليل الاتجاه والغطاء النباتي والانحدار والمباني المجاورة.';

  @override
  String get onboardingTitle2 => 'توصيات مناخية\nمحلية 100%';

  @override
  String get onboardingDesc2 =>
      'أدخل موقع أرضك واحصل على 3 إلى 5 توصيات عملية حول الأمطار والرياح السائدة والحرارة وطبيعة التربة.';

  @override
  String get onboardingTitle3 => 'أفكار مشاريع مناسبة\nلأرضك';

  @override
  String get onboardingDesc3 =>
      'منزل أو توسعة أو مساحة خضراء أو فضاء عمومي: احصل على 3 أفكار مصممة خصيصاً لتناسب أرضك.';

  @override
  String get skip => 'تخطي';

  @override
  String get start => 'ابدأ الآن';

  @override
  String get next => 'التالي';

  @override
  String get imageMissing => 'الصورة غير موجودة:';

  @override
  String get welcomeHome => 'مرحباً بك في Eco-Build';

  @override
  String get homeSubtitle => 'لنبنِ شيئاً معاً.';

  @override
  String get discoverLand => 'اكتشف أرضك\nقبل البدء في البناء.';

  @override
  String get heroDescription =>
      'أضف صورة، وحدد الموقع وهدف مشروعك، وسنتولى عملية التحليل.';

  @override
  String get startAnalysis => 'ابدأ التحليل';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get goodToKnow => 'معلومات مفيدة';

  @override
  String get takeLandPhoto => 'التقط صورة لأرضك';

  @override
  String get photoTip => 'يُفضّل التقاط صورة واضحة في ضوء النهار.';

  @override
  String get enterLocation => 'حدد موقع الأرض';

  @override
  String get locationTip => 'تعتمد خصائص المناخ والتربة على الموقع الجغرافي.';

  @override
  String get chooseBuildingType => 'اختر نوع البناء';

  @override
  String get buildingTypeTip => 'فيلات، شقق، عمارات سكنية ومبانٍ تجارية.';

  @override
  String get tipUrbanTitle => 'التخطيط العمراني الذكي';

  @override
  String get tipUrbanDesc =>
      'تعرّف على قواعد تقسيم المناطق المحلية وارتفاعات المباني المسموح بها وقيود البناء قبل اختيار مشروعك.';

  @override
  String get tipSoilTitle => 'تحليل التربة والمخاطر';

  @override
  String get tipSoilDesc =>
      'افهم خصائص التربة وحدد المخاطر المحتملة مثل الفيضانات والنشاط الزلزالي وعدم استقرار الأرض.';

  @override
  String get tipArchitectureTitle => 'العمارة المستدامة';

  @override
  String get tipArchitectureDesc =>
      'اكتشف حلولاً معمارية ملائمة للمناخ، تحسن كفاءة الطاقة وتقلل استهلاك الموارد وتعزز البناء المستدام.';

  @override
  String myRecommendations(int count) {
    return 'توصياتي ($count)';
  }

  @override
  String get parcelNotFound => 'لم يتم العثور على القطعة في مجموعة البيانات.';

  @override
  String get deleteRecommendationTitle => 'هل تريد حذف هذه التوصية؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get analysis => 'تحليل';

  @override
  String get withPhoto => 'مع صورة';

  @override
  String get viewRecommendation => 'عرض التوصية';

  @override
  String get signInTitle => 'سعداء بعودتك';

  @override
  String get signInSubtitle => 'تابعي من حيث توقفتِ';

  @override
  String get emailHint => 'البريد الإلكتروني';

  @override
  String get passwordHint => 'كلمة المرور';

  @override
  String get emailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get emailInvalid => 'البريد الإلكتروني غير صالح';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get or => 'أو';

  @override
  String get noAccount => 'ليس لديك حساب؟  ';

  @override
  String get signUp => 'إنشاء حساب';

  @override
  String get errorPrefix => 'خطأ';

  @override
  String get loginImpossible => 'تعذر تسجيل الدخول.';

  @override
  String get googleLoginImpossible => 'تعذر تسجيل الدخول باستخدام Google.';

  @override
  String get userNotFound => 'لم يتم العثور على حساب بهذا البريد الإلكتروني.';

  @override
  String get wrongPassword => 'كلمة المرور غير صحيحة.';

  @override
  String get invalidCredential => 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get invalidEmail => 'عنوان البريد الإلكتروني غير صالح.';

  @override
  String get userDisabled => 'تم تعطيل هذا الحساب.';

  @override
  String get tooManyRequests => 'محاولات كثيرة. يرجى المحاولة لاحقاً.';

  @override
  String get generalError => 'حدث خطأ غير متوقع.';

  @override
  String get googleSignInError => 'حدث خطأ أثناء تسجيل الدخول باستخدام Google.';

  @override
  String get signupTitle => 'مشروعك يبدأ من هنا';

  @override
  String get signupSubtitle => 'اتخذي الخطوة الأولى';

  @override
  String get signupEmailHint => 'البريد الإلكتروني';

  @override
  String get signupUsernameHint => 'اسم المستخدم';

  @override
  String get signupPasswordHint => 'كلمة المرور';

  @override
  String get signupConfirmPasswordHint => 'تأكيد كلمة المرور';

  @override
  String get signupEmailRequired => 'البريد الإلكتروني مطلوب';

  @override
  String get signupEmailInvalid => 'البريد الإلكتروني غير صالح';

  @override
  String get signupUsernameRequired => 'اسم المستخدم مطلوب';

  @override
  String get signupPasswordMinLength => '6 أحرف على الأقل';

  @override
  String get signupPasswordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get signupButton => 'إنشاء حساب';

  @override
  String get signupOr => 'أو';

  @override
  String get signupGoogleLabel => 'إنشاء حساب باستخدام Google';

  @override
  String get signupAlreadyHaveAccount => 'لديك حساب بالفعل؟  ';

  @override
  String get signupSignIn => 'تسجيل الدخول';

  @override
  String get signupCreateAccountError => 'تعذر إنشاء الحساب.';

  @override
  String get signupCreateGoogleError => 'تعذر إنشاء حساب Google.';

  @override
  String get signupEmailAlreadyInUse => 'هذا البريد الإلكتروني مستخدم بالفعل.';

  @override
  String get signupInvalidEmail => 'عنوان البريد الإلكتروني غير صالح.';

  @override
  String get signupWeakPassword => 'كلمة المرور ضعيفة جداً.';

  @override
  String get signupOperationNotAllowed =>
      'إنشاء الحساب بالبريد الإلكتروني غير مفعّل.';

  @override
  String get signupGenericError => 'حدث خطأ غير متوقع.';

  @override
  String get signupGoogleError => 'حدث خطأ أثناء إنشاء الحساب باستخدام Google.';

  @override
  String signupFirebaseError(String message) {
    return 'خطأ في Firebase: $message';
  }

  @override
  String get pricingTitle => 'الاشتراكات';

  @override
  String get pricingIndividuals => 'الأفراد';

  @override
  String get pricingProfessionals => 'المهنيون';

  @override
  String get pricingInstitutions => 'المؤسسات';

  @override
  String get pricingPartners => 'الشركاء';

  @override
  String get pricingChoosePlan => 'اختَر الخطة التي تناسبك';

  @override
  String get pricingFreePlan => 'الخطة المجانية';

  @override
  String get pricingFreeDescription => 'ميزات محدودة لاكتشاف التطبيق';

  @override
  String get pricingBasicEstimate => 'تقدير أساسي للمشروع';

  @override
  String get pricingLimitedMaterials => 'توصيات محدودة لمواد البناء';

  @override
  String get pricingPremium => 'بريميوم';

  @override
  String get pricingPremiumDescription =>
      'مثالية للأشخاص النشطين في البناء والتجديد';

  @override
  String get pricingUnlimitedProjects => 'مشاريع غير محدودة';

  @override
  String get pricingAdvancedAnalysis => 'تحليلات ومقارنات متقدمة';

  @override
  String get pricingProjectHistory => 'سجل كامل لمشاريعك';

  @override
  String get pricingPerMonth => '/شهرياً';

  @override
  String get pricingSubscribeNow => 'اشترك الآن';

  @override
  String get pricingDetailedReport => 'تقرير مفصل';

  @override
  String get pricingOneProject => 'لمشروع واحد دون اشتراك';

  @override
  String get pricingBuyReport => 'شراء هذا التقرير';

  @override
  String get pricingForProfessionals => 'حلول مخصصة للمهنيين';

  @override
  String get pricingProfessional => 'مهني';

  @override
  String get pricingArchitects =>
      'المهندسون المعماريون ومكاتب الدراسات الهندسية';

  @override
  String get pricingSoilClimate => 'تحليلات متقدمة للتربة والمناخ';

  @override
  String get pricingExportReports => 'تصدير المخططات والتقارير المهنية';

  @override
  String get pricingPrioritySupport => 'دعم ذو أولوية';

  @override
  String get pricingSubscribe => 'اشتراك';

  @override
  String get pricingInstitutionLicences => 'تراخيص المؤسسات والمرقين العقاريين';

  @override
  String get pricingInstitutionLicence => 'ترخيص مؤسسة / مرقٍ عقاري';

  @override
  String get pricingLargeProjects => 'للمشاريع الكبرى';

  @override
  String get pricingUnlimitedData => 'وصول غير محدود إلى جميع البيانات';

  @override
  String get pricingDedicatedApi => 'واجهة API مخصصة لدمج البيانات';

  @override
  String get pricingAccountManager => 'مسؤول حساب مخصص';

  @override
  String get pricingPerContractYear => '/للعقد سنوياً';

  @override
  String get pricingRequestQuote => 'طلب عرض سعر';

  @override
  String get pricingQuoteEmailSubject => 'طلب عرض سعر - عقد مؤسساتي';

  @override
  String get pricingQuoteEmailBody =>
      'مرحباً،\n\nأرغب في طلب عرض سعر لترخيص مؤسساتي / ترخيص مرقٍ عقاري.\nيرجى التواصل معي لإرسال التفاصيل والشروط.\n\nمع خالص التحية،';

  @override
  String get pricingPartnerProgram => 'برنامج الشركاء';

  @override
  String get pricingPartner => 'شريك';

  @override
  String get pricingPartnerDescription =>
      'موردو مواد البناء والمشاتل ومقدمو الخدمات';

  @override
  String get pricingQualifiedLeads => 'توصيات مؤهلة للعملاء المحتملين';

  @override
  String get pricingSponsoredAds => 'إعلانات ممولة ضمن نتائج البحث';

  @override
  String get pricingSponsoredLabel => 'تُعرض دائماً بعلامة «ممول»';

  @override
  String get pricingSponsoredNotice =>
      'يتم تمييز المحتوى الممول بوضوح لضمان حيادية التوصيات.';

  @override
  String get pricingBecomePartner => 'كن شريكاً';

  @override
  String get pricingPartnerEmailSubject => 'طلب شراكة';

  @override
  String get pricingPartnerEmailBody =>
      'مرحباً،\n\nأرغب في الانضمام إلى برنامج الشركاء (مورد أو مشتل أو مقدم خدمات).\nيرجى التواصل معي لمناقشة شروط الشراكة.\n\nمع خالص التحية،';

  @override
  String get pricingEmailAppError => 'تعذر فتح تطبيق البريد الإلكتروني.';

  @override
  String get paymentTitle => 'الدفع';

  @override
  String get paymentCardHolder => 'اسم صاحب البطاقة';

  @override
  String get paymentCardHolderHint => 'اسم صاحب البطاقة';

  @override
  String get paymentCardNumber => 'رقم البطاقة';

  @override
  String get paymentCardNumberHint => '0000 0000 0000 0000';

  @override
  String get paymentExpiry => 'تاريخ الانتهاء';

  @override
  String get paymentExpiryHint => 'شهر/سنة';

  @override
  String get paymentCvv => 'رمز CVV';

  @override
  String get paymentCvvHint => '•••';

  @override
  String get paymentEnterCardHolder => 'أدخل الاسم المكتوب على البطاقة';

  @override
  String get paymentCardNumberLength => 'يجب أن يتكون رقم البطاقة من 16 رقماً';

  @override
  String get paymentCvvLength => '3 أرقام';

  @override
  String get paymentExpiryFormat => 'الصيغة شهر/سنة';

  @override
  String get paymentInvalidMonth => 'الشهر غير صالح';

  @override
  String get paymentCardExpired => 'انتهت صلاحية البطاقة';

  @override
  String paymentButton(String amount) {
    return 'دفع $amount DZD';
  }

  @override
  String get paymentSecureNotice => 'دفع آمن باستخدام بطاقة الذهبية';

  @override
  String get paymentSimulatedTitle => 'عملية دفع تجريبية';

  @override
  String paymentSimulatedMessage(String amount, String plan) {
    return 'النموذج صحيح. سيتم تفعيل دفع مبلغ $amount DZD مقابل «$plan» بعد ربط بوابة الدفع.';
  }

  @override
  String get paymentOk => 'حسناً';

  @override
  String get paymentOneTime => 'دفع لمرة واحدة';

  @override
  String get paymentMonth => 'شهرياً';

  @override
  String get paymentCardNamePlaceholder => 'اسم صاحب البطاقة';

  @override
  String get settings => 'الإعدادات';

  @override
  String get preferences => 'التفضيلات';

  @override
  String get language => 'اللغة';

  @override
  String get chooseLanguage => 'اختر اللغة';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get subscription => 'الاشتراك';

  @override
  String get goPremium => 'الترقية إلى Premium';

  @override
  String get viewPricing => 'عرض الأسعار';

  @override
  String get support => 'الدعم والمساعدة';

  @override
  String get helpSupport => 'المساعدة والدعم';

  @override
  String get aboutEcoBuild => 'حول Eco-Build';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutTitle => 'هل تريد تسجيل الخروج؟';

  @override
  String get logoutMessage =>
      'ستحتاج إلى تسجيل الدخول مرة أخرى للاطلاع على مشاريعك.';

  @override
  String get allowNotifications => 'السماح بالإشعارات';

  @override
  String get allowNotificationsDesc => 'تفعيل أو تعطيل جميع الإشعارات.';

  @override
  String get notificationTypes => 'أنواع الإشعارات';

  @override
  String get analysisResults => 'نتائج التحليل';

  @override
  String get analysisResultsDesc => 'عند اكتمال تحليل أرضك.';

  @override
  String get maintenanceReminders => 'تذكيرات الصيانة';

  @override
  String get maintenanceRemindersDesc => 'السقي والمهام الموسمية.';

  @override
  String get tipsAndNews => 'نصائح وأخبار';

  @override
  String get tipsAndNewsDesc => 'نصائح دورية لمشروعك.';

  @override
  String get faqPhotoQuestion => 'ما الصورة المناسبة لتحليل الأرض؟';

  @override
  String get faqPhotoAnswer =>
      'صورة واضحة ملتقطة في ضوء النهار، تُظهر المنطقة بأكملها. تجنّب الظلال القوية، وحاول تضمين الأفق في الصورة إن أمكن.';

  @override
  String get faqLocationQuestion => 'لماذا تحتاجون إلى موقعي الجغرافي؟';

  @override
  String get faqLocationAnswer =>
      'يختلف المناخ وهطول الأمطار ونوع التربة من منطقة إلى أخرى. يساعدنا موقعك على تقديم توصيات مناسبة لأرضك.';

  @override
  String get faqUsernameQuestion => 'هل يمكنني تغيير اسم المستخدم؟';

  @override
  String get faqUsernameAnswer =>
      'نعم. افتح الإعدادات، ثم اضغط على ملفك الشخصي واختر تعديل اسم المستخدم.';

  @override
  String get faqLogoutQuestion => 'كيف يمكنني تسجيل الخروج؟';

  @override
  String get faqLogoutAnswer =>
      'انتقل إلى الإعدادات، ثم اضغط على تسجيل الخروج في أسفل الصفحة.';

  @override
  String get frequentlyAskedQuestions => 'الأسئلة الشائعة';

  @override
  String get needMoreHelp => 'هل ما زلت بحاجة إلى المساعدة؟';

  @override
  String get contactOurTeam => 'تواصل مع فريقنا';

  @override
  String get contactTeamDesc =>
      'أرسل لنا رسالة وسنرد عليك عبر البريد الإلكتروني.';

  @override
  String get supportEmailCopied => 'تم نسخ البريد الإلكتروني للدعم';

  @override
  String get aboutEcoBuildDescription =>
      'يساعدك Eco-Build على فهم أرضك بشكل أفضل وتحويلها إلى حديقة أو بستان أو مشروع زراعي مستدام. شارك صورة وموقعاً وهدف مشروعك، ثم احصل على توصيات واضحة وعملية وسهلة الفهم.';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get defaultUsername => 'مستخدم';

  @override
  String get connectedWithGoogle => 'متصل باستخدام Google';

  @override
  String get emailAccount => 'حساب بالبريد الإلكتروني';

  @override
  String get accountInformation => 'معلومات الحساب';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get loginMethod => 'طريقة تسجيل الدخول';

  @override
  String get emailAndPassword => 'البريد الإلكتروني وكلمة المرور';

  @override
  String get memberSince => 'عضو منذ';

  @override
  String get editUsername => 'تعديل اسم المستخدم';

  @override
  String get usernameRequired => 'اسم المستخدم مطلوب';

  @override
  String get usernameSaved => 'تم حفظ اسم المستخدم بنجاح';

  @override
  String get usernameSaveError =>
      'تعذر حفظ اسم المستخدم. تحقق من اتصالك بالإنترنت وحاول مجدداً.';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get monthJan => 'جانفي';

  @override
  String get monthFeb => 'فيفري';

  @override
  String get monthMar => 'مارس';

  @override
  String get monthApr => 'أفريل';

  @override
  String get monthMay => 'ماي';

  @override
  String get monthJun => 'جوان';

  @override
  String get monthJul => 'جويلية';

  @override
  String get monthAug => 'أوت';

  @override
  String get monthSep => 'سبتمبر';

  @override
  String get monthOct => 'أكتوبر';

  @override
  String get monthNov => 'نوفمبر';

  @override
  String get monthDec => 'ديسمبر';

  @override
  String get store => 'المتجر';

  @override
  String get noMaterials => 'لا توجد مواد متاحة حالياً.';

  @override
  String get searchMaterial => 'ابحث عن مادة';

  @override
  String get allMaterials => 'الكل';

  @override
  String get recommended => 'موصى به';

  @override
  String get noResults => 'لم يتم العثور على نتائج.';

  @override
  String get priceNotPublished => 'السعر غير منشور';

  @override
  String get ecoAffordable => 'صديق للبيئة واقتصادي';

  @override
  String get sustainability => 'الاستدامة';

  @override
  String get unit => 'وحدة';

  @override
  String get usage => 'الاستخدام';

  @override
  String get origin => 'المصدر';

  @override
  String get priceRange => 'نطاق السعر';

  @override
  String get priceStatus => 'حالة السعر';

  @override
  String get confidence => 'مستوى الثقة';

  @override
  String get thermalConductivity => 'الموصلية الحرارية λ';

  @override
  String get embodiedCO2 => 'انبعاثات ثاني أكسيد الكربون المضمنة';

  @override
  String get annabaNotes => 'ملاحظات خاصة بعنابة';

  @override
  String get conversations => 'المحادثات';

  @override
  String get assistantEcoBuild => 'مساعد EcoBuild';

  @override
  String get parcels => 'قطع أراضٍ';

  @override
  String get loadingData => 'جارٍ تحميل البيانات…';

  @override
  String get newConversation => 'محادثة جديدة';

  @override
  String get suggestionAnalyzeParcel =>
      'حلّل الحي 1، القطعة 25، المرجع العقاري 77';

  @override
  String get suggestionFoundations => 'ما نوع الأساسات المناسب للتربة الطينية؟';

  @override
  String get apiKeyMissing =>
      'مفتاح API غير موجود. أضيفي ECOBUILD_CHAT_KEY إلى ملف env.json، ثم أعيدي تشغيل التطبيق باستخدام --dart-define-from-file=env.json.';

  @override
  String get serviceUnavailable =>
      'لم يستجب مزوّد الخدمة. حاولي مرة أخرى بعد قليل.';

  @override
  String get connectionError =>
      'تعذّر الاتصال. تحققي من اتصال الإنترنت ثم حاولي مجدداً.';

  @override
  String get askAboutParcel => 'اطرحي سؤالاً حول قطعة أرض';

  @override
  String get emptyChatDescription =>
      'أدخلي رقم الحي والقطعة والمرجع العقاري (مثال: 1 25 77)، أو اسم الشارع. أعتمد على قاعدة البيانات وأكمل المعلومات بمعرفتي بالبناء عندما لا تكون البيانات كافية.';

  @override
  String get chatInputHint =>
      'الحي، القطعة والمرجع العقاري (1 25 77)، اسم الشارع أو سؤالك…';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get noPastConversations => 'ستظهر محادثاتك السابقة هنا.';

  @override
  String get islet => 'الحي';

  @override
  String get takePhoto => 'التقاط صورة';

  @override
  String get chooseFromGallery => 'اختيار من المعرض';

  @override
  String get removePhoto => 'حذف الصورة';

  @override
  String get whatWouldYouLikeToBuild => 'ماذا تريدين أن تبني؟';

  @override
  String get alreadyBuiltParcel => 'قطعة أرض مبنية بالفعل';

  @override
  String get levelsNotSpecified => 'عدد الطوابق غير محدد';

  @override
  String alreadyBuiltParcelMessage(String levels) {
    return 'تحتوي هذه القطعة على مبنى بالفعل ($levels). هل تريدين هدمه وإعادة البناء، أم الاحتفاظ به وتوسيعه؟';
  }

  @override
  String get demolish => 'هدم المبنى';

  @override
  String get keepAndExtend => 'الاحتفاظ به وتوسيعه';

  @override
  String get presentYourLand => 'عرّفينا بأرضك';

  @override
  String get analysePageDescription =>
      'اختاري القطعة الأرضية (الجزيرة + رقم القطعة)، ونوع المشروع، ويمكنك إضافة صورة إن أردتِ.';

  @override
  String get chooseYourParcel => 'اختاري القطعة الأرضية (الجزيرة + الرقم)';

  @override
  String get soilLabel => 'التربة';

  @override
  String get chooseConstructionType => 'اختاري نوع البناء المطلوب';

  @override
  String get addLandPhoto => 'إضافة صورة لأرضك (اختياري)';

  @override
  String get landPhotoDescription => 'صورة من الشارع تُظهر العرض الكامل للأرض';

  @override
  String get editPhoto => 'تعديل';

  @override
  String get selectParcelAndConstruction =>
      'اختاري قطعة أرض ونوع البناء للمتابعة.';

  @override
  String get goalVilla => 'فيلا فردية';

  @override
  String get goalFamilyConstruction => 'بناء عائلي ذاتي (طابق + 1 أو طابق + 2)';

  @override
  String get goalApartment => 'عمارة سكنية (3 طوابق فأكثر)';

  @override
  String get goalCommercialHousing => 'محل تجاري مع سكن';

  @override
  String get goalRuralHouse => 'منزل ريفي أو جبلي';

  @override
  String get goalSaharanHouse => 'منزل صحراوي (بفناء داخلي)';

  @override
  String get goalExtension => 'توسعة أو إضافة طابق';

  @override
  String get goalAgriculturalHangar => 'مستودع زراعي أو ورشة';

  @override
  String get download => 'تحميل';

  @override
  String get recommendationsUnavailable =>
      'توصيات مواد البناء والحديقة غير متاحة.';

  @override
  String get graphicalRepresentations => 'التمثيلات البيانية';

  @override
  String get dataUsed => 'البيانات المستخدمة';

  @override
  String get ourRecommendations => 'توصياتنا';

  @override
  String get verdict => 'النتيجة';

  @override
  String verdictLine(Object status) {
    return 'النتيجة: قابلية الإنجاز $status';
  }

  @override
  String get analysisDisclaimer =>
      'هذا تحليل أولي استرشادي، ولا يعوض الدراسة الجيوتقنية أو شهادة التعمير أو تدخل مهندس معماري أو مكتب دراسات مختص.';

  @override
  String get parcelPlanTitle => 'مخطط القطعة الأرضية (رسم ثنائي الأبعاد)';

  @override
  String get parcelPlanCaption =>
      'المنطقة البرتقالية تمثل الارتدادات، والخطوط المتقطعة تمثل المساحة القابلة للبناء.';

  @override
  String get sunSectionTitle => 'المقطع الشمسي: حماية الواجهة';

  @override
  String get sunSectionCaption =>
      'تسمح البروزات بدخول شمس الشتاء وتحد من أشعة شمس الصيف.';

  @override
  String get sunSummer => 'الصيف 77°';

  @override
  String get sunWinter => 'الشتاء 30°';

  @override
  String get sunGroundFloor => 'الطابق الأرضي';

  @override
  String get sunUpperFloor => 'طابق +';

  @override
  String sunFacadeDescription(Object direction) {
    return 'الواجهة $direction · نافذة 2 متر · بروز 0.50 متر';
  }

  @override
  String get window2m => 'نافذة 2 متر · بروز 0.50 متر';

  @override
  String get footprintChartTitle => 'المساحة المبنية على الأرض';

  @override
  String get floorAreaChartTitle => 'مساحة الطوابق';

  @override
  String get floorAreaChartCaption => 'يشغل كل طابق كامل المساحة المبنية.';

  @override
  String get parcelArea => 'مساحة القطعة الأرضية';

  @override
  String get maxFootprint => 'أقصى مساحة بناء (CES)';

  @override
  String get buildableFootprint => 'المساحة القابلة للبناء';

  @override
  String get existingFootprint => 'المساحة المبنية الحالية';

  @override
  String get maxFloorArea => 'أقصى مساحة للطوابق (COS)';

  @override
  String projectLevels(Object levels) {
    return 'المشروع $levels';
  }

  @override
  String get synthesis => 'الملخص';
}
