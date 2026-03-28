// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get back => 'رجوع';

  @override
  String get cancel => 'يلغي';

  @override
  String get close => 'يغلق';

  @override
  String get restore => 'يعيد';

  @override
  String get undo => 'تراجع';

  @override
  String get save => 'يحفظ';

  @override
  String get start => 'يبدأ';

  @override
  String get pause => 'يوقف';

  @override
  String get review => 'مراجعة';

  @override
  String get today => 'اليوم';

  @override
  String get overdue => 'تأخرت';

  @override
  String get free => 'حر';

  @override
  String get premium => 'Premium';

  @override
  String get connected => 'متصل';

  @override
  String get englishOnlyNotice =>
      'هذا النص القانوني متاح حاليًا باللغة الإنجليزية فقط.';

  @override
  String get openInBrowser => 'فتح في المتصفح';

  @override
  String hiName(Object name) {
    return 'مرحبًا، $name!';
  }

  @override
  String get guestUser => 'مستخدم ضيف';

  @override
  String get backToSchool => 'العودة إلى المدرسة';

  @override
  String get sale50Off => 'بيع خصم 50%';

  @override
  String get getNow => 'احصل الآن';

  @override
  String get startLearning => 'ابدأ\nالتعلم';

  @override
  String get createNotes => 'إنشاء ملاحظات';

  @override
  String get createNotesDescription =>
      'أنشئ ملاحظات واختبارات وبطاقات تعليمية والمزيد لمساعدتك على التعلم بشكل أسرع.';

  @override
  String get createQuiz => 'إنشاء اختبار';

  @override
  String get createQuizStarted => 'بدأ إنشاء اختبار';

  @override
  String get backToHome => 'العودة إلى المنزل';

  @override
  String get myLibrary => 'مكتبتي';

  @override
  String get allNotes => 'جميع الملاحظات';

  @override
  String get settings => 'إعدادات';

  @override
  String get changeLanguage => 'تغيير اللغة';

  @override
  String get changeLanguageHelper => 'تغيير اللغة المستخدمة في التطبيق';

  @override
  String get homeTab => 'بيت';

  @override
  String get libraryTab => 'مكتبة';

  @override
  String get progressTab => 'تقدم';

  @override
  String get profileTab => 'حساب تعريفي';

  @override
  String get welcomeTo => 'مرحبا بكم في';

  @override
  String get appTaglineTitle => '\"تقنية فاينمان\"';

  @override
  String get appTaglineSubtitle => '\"اشرح أي شيء وكأنني في الخامسة من عمري\"';

  @override
  String get signInWithGoogle => 'قم بتسجيل الدخول باستخدام جوجل';

  @override
  String get skipForNow => 'تخطي الآن';

  @override
  String get accountSecure => 'حسابك آمن';

  @override
  String get byContinuingAgree => 'من خلال الاستمرار، فإنك توافق على لدينا';

  @override
  String get andWord => 'و';

  @override
  String get googleSignInCancelled => 'تم إلغاء تسجيل الدخول إلى Google.';

  @override
  String googleSignInFailed(Object error) {
    return 'فشل تسجيل الدخول إلى Google: $error';
  }

  @override
  String get googleSignOutFailed => 'فشل تسجيل الخروج. يرجى المحاولة مرة أخرى.';

  @override
  String get connecting => 'جارٍ الاتصال...';

  @override
  String get syncYourProfileHint =>
      'قم بتسجيل الدخول باستخدام Google لمزامنة ملفك الشخصي';

  @override
  String get logoutQuestion => 'تسجيل الخروج؟';

  @override
  String get logoutPrompt => 'سوف تحتاج إلى تسجيل الدخول مرة أخرى.';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get joinDateUnavailable => 'تاريخ الانضمام غير متاح';

  @override
  String joinedOn(Object date) {
    return 'انضم $date';
  }

  @override
  String get firebaseConfigHint =>
      'لم يتم تكوين Firebase بعد. أضف google-services.json إلى android/app.';

  @override
  String get accountStatus => 'حالة الحساب';

  @override
  String get version => 'إصدار';

  @override
  String get goalsAndStreak => 'الأهداف والخط';

  @override
  String get rateFeynmanAi => 'قيم Feynman AI بـ 5 نجوم';

  @override
  String get shareFeynmanAi => 'شارك فاينمان الذكاء الاصطناعي';

  @override
  String get getHelp => 'احصل على المساعدة';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get termsOfService => 'شروط الخدمة';

  @override
  String get superDangerZone => 'منطقة الخطر الفائقة';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get searchNotesHint => 'البحث في الملاحظات أو الملخصات أو المصادر...';

  @override
  String deletedNoteSnackbar(Object title) {
    return 'تم حذف \"$title\".';
  }

  @override
  String get noMatchesFound => 'لم يتم العثور على أي تطابقات';

  @override
  String get noNotesYet => 'لا توجد ملاحظات حتى الآن';

  @override
  String differentKeywordForQuery(Object query) {
    return 'جرّب كلمة رئيسية مختلفة لـ \"$query\".';
  }

  @override
  String get createNotesFromPlusHint => 'أنشئ ملاحظات من الزر + لرؤيتها هنا.';

  @override
  String get note => 'ملحوظة';

  @override
  String get backToLibrary => 'العودة إلى المكتبة';

  @override
  String get notePreviewPlaceholder =>
      'هذه هي منطقة معاينة الملاحظة الخاصة بك. يمكنك توصيل هذه الشاشة بنموذج المحتوى الذي تم إنشاؤه بعد ذلك.';

  @override
  String get progressTitle => 'تقدم';

  @override
  String get last7Days => 'آخر 7 أيام';

  @override
  String get streakLabel => 'أثَر';

  @override
  String get studyTimeLabel => 'وقت الدراسة';

  @override
  String get notesCreatedLabel => 'الملاحظات التي تم إنشاؤها';

  @override
  String get avgQuizScoreLabel => 'متوسط ​​نقاط الاختبار';

  @override
  String get metricTime => 'وقت';

  @override
  String get metricNotes => 'ملحوظات';

  @override
  String get metricQuizzes => 'مسابقات';

  @override
  String get metricFlashcards => 'البطاقات التعليمية';

  @override
  String get metricStudyTimeLegend => 'وقت الدراسة';

  @override
  String get metricNotesLegend => 'تم إنشاء الملاحظات';

  @override
  String get metricQuizzesLegend => 'اكتملت الاختبارات';

  @override
  String get metricFlashcardsLegend => 'تمت مراجعة البطاقات التعليمية';

  @override
  String totalMetric(Object total, Object unit) {
    return 'الإجمالي: $total $unit';
  }

  @override
  String get weeklyActivity => 'النشاط الأسبوعي';

  @override
  String get less => 'أقل';

  @override
  String get more => 'أكثر';

  @override
  String get topics => 'المواضيع';

  @override
  String get topicsEmpty =>
      'تظهر أهم المواضيع بعد إنشاء الملاحظات وإكمال بعض المراجعات.';

  @override
  String get todaysReview => 'مراجعة اليوم';

  @override
  String get allCaughtUpToday => 'جميع المحاصرين لهذا اليوم. عمل عظيم!';

  @override
  String get insights => 'رؤى';

  @override
  String get insightsEmpty =>
      'سيتم تحديث الرؤى بمجرد إنشاء الملاحظات وإجراء الاختبارات ومراجعة البطاقات.';

  @override
  String get dayStreak => 'خط اليوم';

  @override
  String get openStreakDetails => 'تفاصيل الخط المفتوح';

  @override
  String get quickAddMinutes => 'إضافة دقائق سريعة';

  @override
  String get todaySection => 'اليوم';

  @override
  String get weeklyGoal => 'الهدف الأسبوعي';

  @override
  String get activeDays => 'أيام نشطة';

  @override
  String get weeklyTarget => 'الهدف الأسبوعي';

  @override
  String get weeklyGoalCompletedMessage =>
      'تم الانتهاء من الهدف الأسبوعي. استمر في تكديس الأيام النشطة.';

  @override
  String weeklyGoalRemainingDaysMessage(int count) {
    return 'ادرس $count يومًا إضافيًا هذا الأسبوع لتحقيق هدفك.';
  }

  @override
  String get goalSettings => 'إعدادات الأهداف';

  @override
  String get dailyGoal => 'الهدف اليومي';

  @override
  String get weeklyGoalSetting => 'الهدف الأسبوعي';

  @override
  String get saveGoals => 'حفظ الأهداف';

  @override
  String get badges => 'شارات';

  @override
  String get reminder => 'تذكير';

  @override
  String reminderTime(Object time) {
    return 'وقت التذكير: $time';
  }

  @override
  String get keepYourStreakAlive => 'أكمل هدف اليوم لتحافظ على خطك حيًا.';

  @override
  String get startStudySession => 'ابدأ جلسة الدراسة';

  @override
  String get addMinutes => 'أضف دقائق';

  @override
  String get bestStreak => 'أفضل خط';

  @override
  String get focusSession => 'جلسة التركيز';

  @override
  String get stopAndSave => 'توقف وحفظ';

  @override
  String streakExtendedHours(int count) {
    return 'مددتَ سلسلتك مع بقاء $count ساعة في هذا اليوم. عمل رائع!';
  }

  @override
  String streakExtendedHoursCompact(int count) {
    return 'تبقّى $count ساعة اليوم.';
  }

  @override
  String streakStudyMoreMinutes(int count) {
    return 'ادرس $count دقيقة إضافية اليوم لتحافظ على استمرارية خطك.';
  }

  @override
  String streakStudyMoreMinutesCompact(int count) {
    return '$count دقيقة إضافية لمواصلة العمل.';
  }

  @override
  String streakProtectMessage(int count) {
    return 'ابدأ اليوم للحفاظ على سلسلة $count يومًا الخاصة بك.';
  }

  @override
  String get streakStartNewMessage => 'أكمل هدفك اليوم لتبدأ سلسلة جديدة.';

  @override
  String todayMinutesGoal(int today, int goal) {
    return '$today / $goal دقيقة';
  }

  @override
  String dailyProgressToday(int today, int goal) {
    return '$today / $goal دقيقة اليوم';
  }

  @override
  String get restoringPurchases => 'استعادة المشتريات';

  @override
  String get processingPurchase => 'معالجة الشراء';

  @override
  String get loadingOffers => 'جاري تحميل العروض';

  @override
  String get premiumActiveLabel => 'Premium مفعل';

  @override
  String get previewPremium => 'معاينة Premium';

  @override
  String get startPremium => 'ابدأ Premium';

  @override
  String selectedOfferPreference(Object label) {
    return 'تفضيل العرض المحدد: $label';
  }

  @override
  String billingIntegrationStatus(Object label) {
    return 'تكامل الفوترة: $label';
  }

  @override
  String get subscriptionStatusTitle => 'حالة الاشتراك';

  @override
  String activeProductLabel(Object id) {
    return 'المنتج النشط: $id';
  }

  @override
  String paywallIssueLabel(Object issue) {
    return 'مشكلة نظام حظر الاشتراك غير المدفوع: $issue';
  }

  @override
  String get billingPreviewModeMessage =>
      'وضع المعاينة التكيفي نشط. أضف ADAPTY_PUBLIC_SDK_KEY لتبديل هذه الشاشة إلى عمليات الشراء المباشرة من المتجر.';

  @override
  String get billingLoadingMessage =>
      'التكيف متصل. يتم تحميل منتجات المتجر لهذا الموضع.';

  @override
  String get billingErrorMessage =>
      'تم توصيل Adapty ولكن تعذر تحميل موضع نظام حظر الاشتراك غير المدفوع. احتفظ بهذه الشاشة قيد المعاينة حتى يتم إصلاح تكوين لوحة المعلومات.';

  @override
  String get billingReadyMessage =>
      'التكيف متصل. تستخدم الأسعار وتدفق الشراء والاستعادة الآن منتجات المتجر من الموضع الحالي.';

  @override
  String get weeklyPlanTitle => 'أسبوعي';

  @override
  String get weeklyPlanSubtitle => 'وصول مرن لفترات الامتحانات النشطة';

  @override
  String get yearlyPlanTitle => 'سنوي';

  @override
  String get yearlyPlanSubtitle => 'أفضل قيمة للدراسة اليومية المتسقة';

  @override
  String get monthlyPlanTitle => 'شهريا';

  @override
  String get monthlyPlanSubtitle => 'خيار متوازن لدورات دراسية أقصر';

  @override
  String get previewOnly => 'معاينة فقط';

  @override
  String get bestOffer => 'أفضل عرض';

  @override
  String get popular => 'شائع';

  @override
  String get purchasesRestored => 'تمت استعادة المشتريات بنجاح.';

  @override
  String get noActivePurchasesToRestore =>
      'لم يتم العثور على مشتريات نشطة لاستعادتها.';

  @override
  String get purchaseCancelled => 'تم إلغاء الشراء.';

  @override
  String get purchasePending => 'الشراء في انتظار التأكيد.';

  @override
  String get premiumAccessUpdated => 'تم تحديث الوصول المميز بنجاح.';

  @override
  String purchaseFailed(Object error) {
    return 'فشل الشراء: $error';
  }

  @override
  String restoreFailed(Object error) {
    return 'فشلت الاستعادة: $error';
  }

  @override
  String get adaptyNotConfigured => 'لم يتم تكوين التكيف';

  @override
  String get adaptyConnectedPaywallUnavailable =>
      'التكيف متصل، نظام حظر الاشتراك غير المدفوع غير متوفر';

  @override
  String get syncingStoreProducts => 'مزامنة منتجات المتجر';

  @override
  String get adaptyConnected => 'التكيف متصل';

  @override
  String get adaptyConnectedNoProducts =>
      'تم توصيل التكيف، ولم يتم تحميل أي منتجات';

  @override
  String get pricingNotOpenedYet => 'لم يتم فتح التسعير بعد';

  @override
  String lastCheckoutVisitLabel(Object value) {
    return 'آخر زيارة للدفع: $value';
  }

  @override
  String get noRestoreRequestYet => 'لم يتم إرسال طلب الاستعادة حتى الآن';

  @override
  String lastRestoreRequestLabel(Object value) {
    return 'آخر طلب استعادة: $value';
  }

  @override
  String get noPremiumEntitlement => 'لا يوجد استحقاق Premium نشط';

  @override
  String premiumActiveUntilLabel(Object date) {
    return 'Premium فعال حتى $date';
  }

  @override
  String get premiumActiveSummary => 'Premium مفعل. جميع أوضاع الإنشاء مفتوحة.';

  @override
  String freePlanGenerationSummary(int limit) {
    return 'تتضمن الخطة المجانية $limit عملية إنشاء ملاحظات من النص/الصورة يوميًا. يتطلب الإنشاء من الصوت وYouTube وPDF اشتراك Premium.';
  }

  @override
  String get unlimitedGenerationAvailable =>
      'يتوفر إنشاء ملاحظات غير محدود لهذا الحساب.';

  @override
  String generationPremiumTitle(Object label) {
    return '$label ضمن Premium';
  }

  @override
  String generationPremiumMessage(Object label) {
    return '$label متاح ضمن Premium. قم بالترقية لفتح إنشاء الملاحظات من PDF وYouTube والصوت.';
  }

  @override
  String get dailyFreeLimitReachedTitle => 'تم الوصول إلى الحد المجاني اليومي';

  @override
  String get dailyFreeLimitReachedMessage =>
      'تتضمن الخطة المجانية عمليتي إنشاء ملاحظات من النص/الصورة يوميًا. قم بالترقية للمتابعة بلا حدود.';

  @override
  String get generationAvailableTitle => 'الإنشاء متاح';

  @override
  String generationAvailableMessage(int count) {
    return 'تبقّى $count من عمليات إنشاء النص/الصورة اليوم في الخطة المجانية.';
  }

  @override
  String freePlanSummaryLabel(int remaining, int limit) {
    return 'الخطة المجانية: تبقّى $remaining/$limit من عمليات إنشاء النص/الصورة اليوم.';
  }

  @override
  String get createSheetTitle => 'إنشاء ملاحظة/لعبة/تعلّم';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get recordAudio => 'سجل الصوت';

  @override
  String get recordAudioSubtitle => 'إنشاء ملاحظة من أي تسجيل صوتي';

  @override
  String get uploadAudio => 'تحميل الصوت';

  @override
  String get uploadAudioSubtitle => 'قم بتحميل ملف صوتي لإنشاء موضوع';

  @override
  String get captureTextOrImage => 'التقاط النص أو الصورة';

  @override
  String get captureTextOrImageSubtitle => 'التقاط أي شيء لإنشاء موضوع';

  @override
  String get youtubeVideo => 'فيديو يوتيوب';

  @override
  String get youtubeSubtitle => 'أدخل رابط فيديو YouTube لإنشاء موضوع';

  @override
  String get pdfBookOrDocument => 'كتاب أو وثيقة PDF';

  @override
  String get pdfSubtitle => 'قم بتحميل مستند PDF لإنشاء موضوع';

  @override
  String get customText => 'نص مخصص';

  @override
  String get customTextSubtitle => 'أدخل نصًا مخصصًا لإنشاء موضوع';

  @override
  String get topicGenerateLanguage => 'موضوع توليد اللغة';

  @override
  String get autoDetectLanguage => 'الكشف التلقائي';

  @override
  String get generateTopic => 'إنشاء الموضوع';

  @override
  String get generating => 'جارٍ الإنشاء...';

  @override
  String get generatingNotes => 'جارٍ إنشاء الملاحظات...';

  @override
  String get generatedTopic => 'الموضوع المولد';

  @override
  String get keyPoints => 'النقاط الرئيسية';

  @override
  String get sourceMetadata => 'البيانات الوصفية المصدر';

  @override
  String get sourceReferences => 'مراجع المصدر';

  @override
  String get clipboardEmpty => 'الحافظة فارغة';

  @override
  String get pasteText => 'لصق النص';

  @override
  String get enterYourText => 'أدخل النص الخاص بك';

  @override
  String get typeOrPasteTextHere => 'اكتب أو ألصق النص الخاص بك هنا...';

  @override
  String atLeastCharactersError(int min, int current) {
    return 'الرجاء إدخال $min حرفًا على الأقل ($current/$min)';
  }

  @override
  String get pressToUploadPdf => 'اضغط لتحميل PDF';

  @override
  String get supportedPdfFormats =>
      '(التنسيقات المدعومة: pdf بحد أقصى 30 ميجابايت)';

  @override
  String get changeFile => 'تغيير الملف';

  @override
  String get validPdfFileError => 'الرجاء تحديد ملف PDF صالح';

  @override
  String get pdfTooLargeError => 'يجب أن يكون حجم ملف PDF 30 ميجابايت أو أصغر';

  @override
  String get pressToUploadAudio => 'اضغط لتحميل الصوت';

  @override
  String get uploading => 'جارٍ التحميل...';

  @override
  String get supportedAudioFormats =>
      '(الصيغ المدعومة: mp3، wav، m4a، ogg، flac)';

  @override
  String get audioUploaded => 'تم تحميل الصوت';

  @override
  String get preview => 'معاينة';

  @override
  String durationLabel(Object value) {
    return 'المدة: $value';
  }

  @override
  String get transcriptionTitle => 'النسخ';

  @override
  String get uploadAudioStatusIdle => 'قم بتحميل ملف صوتي لتحويله إلى ملاحظات.';

  @override
  String get audioSelectedReady => 'تم تحديد ملف صوتي. جاهز للنسخ.';

  @override
  String get widgetTestAudioSelected => 'تم تحديد صوت اختبار القطعة.';

  @override
  String get audioUploadFailed => 'فشل تحميل الصوت. يرجى المحاولة مرة أخرى.';

  @override
  String get downloadingSpeechModel => 'جارٍ تنزيل نموذج الكلام على الجهاز...';

  @override
  String get transcribingAudioOnDevice =>
      'جارٍ تحويل الصوت إلى نص على هذا الجهاز...';

  @override
  String get transcriptionReady => 'النسخ جاهز.';

  @override
  String get transcribingAudio => 'جارٍ تحويل الصوت إلى نص...';

  @override
  String get generateFromYoutube => 'توليد من يوتيوب';

  @override
  String get youtubeDescription =>
      'الصق محاضرة أو برنامجًا تعليميًا أو عنوان URL لفيديو قصير وقم بإنشاء ملخص جاهز للملاحظة.';

  @override
  String get enterYoutubeUrl => 'أدخل عنوان URL لموقع YouTube';

  @override
  String get pasteLink => 'لصق الرابط';

  @override
  String get openYoutubeApp => 'افتح تطبيق يوتيوب';

  @override
  String get validYoutubeUrlError => 'الرجاء إدخال عنوان URL صالح على YouTube';

  @override
  String get transcriptUnavailableForVideo => 'النص غير متوفر لهذا الفيديو.';

  @override
  String get videoAnalysisFailed =>
      'فشل تحليل الفيديو. يرجى المحاولة مرة أخرى.';

  @override
  String get analyzingVideo => 'جارٍ تحليل الفيديو...';

  @override
  String get relativeJustNow => 'الآن';

  @override
  String relativeMinutesAgo(int count) {
    return '$count قبل دقيقة';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count منذ ساعة';
  }

  @override
  String get relativeOneDayAgo => 'منذ يوم واحد';

  @override
  String relativeDaysAgo(int count) {
    return '$count منذ أيام';
  }

  @override
  String lastUpdated(Object date) {
    return 'آخر تحديث: $date';
  }

  @override
  String get daysShortUnit => 'د';

  @override
  String get minutesShortUnit => 'م';

  @override
  String get notesUnit => 'ملحوظات';

  @override
  String get quizzesUnit => 'مسابقات';

  @override
  String get cardsUnit => 'بطاقات';

  @override
  String dayCountLabel(int count) {
    return '$count أيام';
  }

  @override
  String minuteCountLabel(int count) {
    return '$count دقيقة';
  }

  @override
  String characterCount(int count) {
    return '$count أحرف';
  }

  @override
  String get notNow => 'ليس الآن';

  @override
  String get viewPremium => 'عرض بريميوم';

  @override
  String get recordTapMicToStart => 'اضغط على الميكروفون لبدء التسجيل';

  @override
  String get speechRecognitionUnavailableDevice =>
      'التعرف على الكلام غير متوفر على هذا الجهاز.';

  @override
  String get microphoneAccessInitFailed => 'تعذر تهيئة الوصول إلى الميكروفون.';

  @override
  String get speechRecognitionUnavailable => 'التعرف على الكلام غير متوفر.';

  @override
  String get listening => 'جاري الاستماع...';

  @override
  String get transcriptReadyToGenerate => 'نسخة جاهزة للتوليد.';

  @override
  String get couldNotStartSpeechRecognition => 'تعذر بدء التعرف على الكلام.';

  @override
  String get recording => 'تسجيل...';

  @override
  String get recordingStoppedNoSpeech =>
      'توقف التسجيل. لم يتم اكتشاف أي كلام حتى الآن.';

  @override
  String get recordSpeechFirst => 'سجل بعض الكلام أولاً حتى نتمكن من نسخه.';

  @override
  String get noteGenerationFailed =>
      'فشل إنشاء الملاحظة. يرجى المحاولة مرة أخرى.';

  @override
  String get liveTranscriptPlaceholder =>
      'سيظهر النص المباشر هنا أثناء التحدث.';

  @override
  String get generateNote => 'إنشاء ملاحظة';

  @override
  String get widgetTestFallbackImageCaptured =>
      'تم التقاط الصورة الاحتياطية لاختبار القطعة.';

  @override
  String get widgetTestImageCaptured => 'تم التقاط صورة اختبار القطعة';

  @override
  String get imageCapturedNoOcr =>
      'تم التقاط الصورة. لم يتمكن التعرف الضوئي على الحروف (OCR) من اكتشاف النص حتى الآن.';

  @override
  String get imageCapturedExtracted => 'تم التقاط الصورة واستخراج النص بنجاح.';

  @override
  String get noTextDetectedManualEntry =>
      'لم يتم اكتشاف أي نص. يمكنك كتابة النص أو لصقه يدويًا.';

  @override
  String get textExtractedFromImage => 'النص المستخرج من الصورة.';

  @override
  String get imageCaptureFailed =>
      'فشل التقاط الصورة أو التعرف الضوئي على الحروف. يرجى المحاولة مرة أخرى.';

  @override
  String get sampleTextPasted => 'تم لصق نموذج النص';

  @override
  String get captureOrEnterTextFirst => 'التقط صورة أو أدخل النص أولاً';

  @override
  String get scanning => 'مسح...';

  @override
  String get captureImage => 'التقاط الصورة';

  @override
  String get capturedImage => 'الصورة الملتقطة';

  @override
  String get pasteOrTypeTextHere => 'الصق أو اكتب النص هنا...';

  @override
  String get pdfSelected => 'تم تحديد ملف PDF';

  @override
  String get choosePdfFirst => 'يرجى اختيار ملف PDF أولاً';

  @override
  String get choosePdf => 'اختر قوات الدفاع الشعبي';

  @override
  String get noPdfSelected => 'لم يتم تحديد ملف PDF';

  @override
  String estimatedPages(int count) {
    return 'الصفحات المقدرة: $count';
  }

  @override
  String get masteryLockedIn => 'مغلق';

  @override
  String get masteryOnTrack => 'على المسار الصحيح';

  @override
  String get masteryInProgress => 'في تَقَدم';

  @override
  String get masteryNeedsFocus => 'يحتاج إلى التركيز';

  @override
  String topicOverdueCardsSlowingRetention(int count) {
    return '$count بطاقة متأخرة تقلل من الاحتفاظ بالمعلومة.';
  }

  @override
  String topicMomentumUp(int points) {
    return 'ارتفع الزخم بمقدار $points نقطة خلال الأسبوع الماضي.';
  }

  @override
  String topicMasterySlipped(int points) {
    return 'تراجع فريق Mastery $points من النقاط هذا الأسبوع.';
  }

  @override
  String topicCardsDueTodayKeepStreak(int count) {
    return 'هناك $count بطاقة مستحقة اليوم. حافظ على استمرار السلسلة.';
  }

  @override
  String topicQuizAndRecall(int quiz, int recall) {
    return 'متوسط ​​الاختبار $quiz% واستدعاء $recall%.';
  }

  @override
  String topicQuizAverageRecent(int score) {
    return 'متوسط ​​الاختبار $score% عبر المحاولات الأخيرة.';
  }

  @override
  String topicRecallRateMastery(int recall, int mastery) {
    return 'معدل الاستدعاء $recall% مع $mastery% إتقان.';
  }

  @override
  String get topicNewBuildFirstReview =>
      'موضوع جديد. بناء دورة المراجعة الأولى.';

  @override
  String get insightStartHere => 'ابدأ هنا';

  @override
  String get insightCreateFirstNote => 'قم بإنشاء ملاحظتك الأولى';

  @override
  String get insightUnlockAfterFirstSession =>
      'يتم فتح الرؤى بعد جلسة الدراسة الأولى.';

  @override
  String get insightBestDay => 'أفضل يوم';

  @override
  String get insightPeakTime => 'وقت الذروة';

  @override
  String get insightStrongestTopic => 'أقوى موضوع';

  @override
  String get insightFocusNext => 'التركيز بعد ذلك';

  @override
  String insightBestDayAverage(int minutes, Object day) {
    return 'متوسط ​​$minutes دقيقة عند الدراسة على $day.';
  }

  @override
  String insightBestDayConsistent(Object day) {
    return 'أنت تظهر باستمرار على $day.';
  }

  @override
  String insightPeakTimeMinutes(int minutes) {
    return '$minutes تم تسجيل الدخول إلى أقوى نافذة لديك.';
  }

  @override
  String get insightPeakTimeActions =>
      'تحدث معظم إجراءات دراستك في هذه النافذة.';

  @override
  String insightStrongestTopicNoOverdue(int mastery) {
    return '$mastery% إتقان بدون بطاقات متأخرة.';
  }

  @override
  String insightStrongestTopicWithOverdue(int mastery, int count) {
    return 'إتقان بنسبة $mastery%، لكن ما زال هناك $count بطاقة متأخرة.';
  }

  @override
  String get insightStayConsistent => 'ابق متسقًا';

  @override
  String get insightNoUrgentReviewPressure =>
      'لا يوجد ضغط مراجعة عاجلة في الوقت الحالي.';

  @override
  String insightFocusOverdueBlocking(int count) {
    return '$count بطاقة متأخرة تعيق الاحتفاظ بالمعلومة.';
  }

  @override
  String insightFocusDueAndMastery(int count, int mastery) {
    return 'هناك $count بطاقة مستحقة ومستوى الإتقان $mastery%.';
  }

  @override
  String get timeWindowMorning => 'صباح';

  @override
  String get timeWindowAfternoon => 'بعد الظهر';

  @override
  String get timeWindowEvening => 'مساء';

  @override
  String get timeWindowLateNight => 'في وقت متأخر من الليل';

  @override
  String get badgeUnlocked => 'مفتوح';

  @override
  String badgeDaysToUnlock(int count) {
    return 'يتبقى $count يومًا لفتحها';
  }

  @override
  String badgeWeeksToUnlock(int count) {
    return 'يتبقى $count أسبوعًا لفتحها';
  }

  @override
  String get badgeTitleStreak3 => '3-يوم اللهب';

  @override
  String get badgeRuleStreak3 => 'الوصول إلى خط 3 أيام';

  @override
  String get badgeTitleStreak7 => 'لهب 7 أيام';

  @override
  String get badgeRuleStreak7 => 'الوصول إلى خط 7 أيام';

  @override
  String get badgeTitleStreak14 => '14 يومًا من اللهب';

  @override
  String get badgeRuleStreak14 => 'الوصول إلى خط 14 يومًا';

  @override
  String get badgeTitleStreak30 => 'لهب 30 يومًا';

  @override
  String get badgeRuleStreak30 => 'الوصول إلى خط 30 يومًا';

  @override
  String get badgeTitleStreak60 => 'لهب 60 يومًا';

  @override
  String get badgeRuleStreak60 => 'الوصول إلى خط 60 يومًا';

  @override
  String get badgeTitleStreak100 => '100 يوم لهب';

  @override
  String get badgeRuleStreak100 => 'الوصول إلى خط 100 يوم';

  @override
  String get badgeTitleWeekly1 => 'الفائز الأسبوعي';

  @override
  String get badgeRuleWeekly1 => 'حقق هدفك الأسبوعي مرة واحدة';

  @override
  String get badgeTitleWeekly4 => 'زخم الشهر';

  @override
  String get badgeRuleWeekly4 => 'حقق هدفك الأسبوعي لمدة 4 أسابيع';

  @override
  String get badgeTitleDaily7 => 'يوميا 7';

  @override
  String get badgeRuleDaily7 => 'ضرب الهدف اليومي 7 مرات';

  @override
  String get badgeTitleDaily30 => 'يوميا 30';

  @override
  String get badgeRuleDaily30 => 'ضرب الهدف اليومي 30 مرة';

  @override
  String get storeProductManagedByAdapty =>
      'يتم إدارة منتج المتجر عن طريق وضع Adapty';

  @override
  String get adaptyConfigurePurchasesMessage =>
      'لم يتم تكوين التكيف. قم بتمرير ADAPTY_PUBLIC_SDK_KEY لتمكين عمليات الشراء.';

  @override
  String get offerUnavailableMessage =>
      'هذا العرض غير متوفر في Adapty للتطبيق الحالي.';

  @override
  String get adaptyConfigureRestoreMessage =>
      'لم يتم تكوين التكيف. قم بتمرير ADAPTY_PUBLIC_SDK_KEY لتمكين الاستعادة.';

  @override
  String get oneTimePurchase => 'شراء لمرة واحدة';

  @override
  String renewsEvery(Object period) {
    return 'يتجدد كل $period';
  }

  @override
  String freeTrialLabel(Object periods, Object period) {
    return 'النسخة التجريبية المجانية: $periods $period';
  }

  @override
  String get freeTrialAvailable => 'النسخة التجريبية المجانية متاحة';

  @override
  String introOfferFrom(Object price) {
    return 'عرض تمهيدي من $price';
  }

  @override
  String get introOfferAvailable => 'العرض التمهيدي متاح';

  @override
  String get specialOfferAvailable => 'عرض خاص متاح';

  @override
  String get periodDay => 'يوم';

  @override
  String get periodWeek => 'أسبوع';

  @override
  String get periodMonth => 'شهر';

  @override
  String get periodYear => 'سنة';

  @override
  String get periodOther => 'فترة';

  @override
  String get currentPlan => 'الخطة الحالية';

  @override
  String get billingStatus => 'حالة الفواتير';

  @override
  String get selectedOffer => 'العرض المختار';

  @override
  String get checkout => 'الدفع';

  @override
  String get storeSync => 'مزامنة المتجر';

  @override
  String get product => 'منتج';

  @override
  String get profileId => 'معرف الملف الشخصي';

  @override
  String get customerId => 'معرف العميل';

  @override
  String get currentProductValue => 'قيمة المنتج الحالية';

  @override
  String get accountBenefitGeneration =>
      'أنشئ ملاحظات من مصادر نصية وPDF وصور وصوتية ويوتيوب';

  @override
  String get accountBenefitReview =>
      'قم بالمراجعة باستخدام البطاقات التعليمية والاختبارات وقائمة انتظار التكرار المتباعد';

  @override
  String get accountBenefitProgress =>
      'تتبع نشاط الدراسة والشرائط والتقدم في الموضوع';

  @override
  String get accountBenefitOrganize =>
      'تنظيم الملاحظات في مجلدات وتحريرها لاحقًا';

  @override
  String get openPremiumPlans => 'افتح خطط بريميوم';

  @override
  String get restorePurchasesCta => 'استعادة المشتريات';

  @override
  String get faqCreateNoteQuestion => 'كيف أقوم بإنشاء ملاحظة جديدة؟';

  @override
  String get faqCreateNoteAnswer =>
      'استخدم الزر + في الرصيف السفلي واختر إنشاء ملاحظات.';

  @override
  String get faqRestoreQuestion => 'كيف يمكنني استعادة المشتريات؟';

  @override
  String get faqRestoreAnswer =>
      'افتح حالة الحساب، ثم انقر فوق استعادة المشتريات لمزامنة خطتك.';

  @override
  String get faqChangeLanguageQuestion => 'هل يمكنني تغيير لغة التطبيق؟';

  @override
  String get faqChangeLanguageAnswer =>
      'نعم. انتقل إلى ملف التعريف > الإعدادات > تغيير اللغة واحفظه.';

  @override
  String get faqContactSupportQuestion => 'كيف يمكنني الاتصال بالدعم؟';

  @override
  String get faqContactSupportAnswer =>
      'استخدم بطاقة الاتصال بالدعم أدناه لإرسال بريد إلكتروني إلينا.';

  @override
  String get contactSupport => 'اتصل بالدعم';

  @override
  String get sendEmail => 'إرسال البريد الإلكتروني';

  @override
  String get reportBug => 'الإبلاغ عن خطأ';

  @override
  String get bugDescriptionHint => 'اوصفي ما حدث...';

  @override
  String get bugReportDraftOpened => 'تم فتح مسودة تقرير الخطأ';

  @override
  String get submit => 'يُقدِّم';

  @override
  String get shareAppDescription =>
      'تعلم بشكل أسرع باستخدام الملاحظات والاختبارات وأدوات التعلم المدعومة بالذكاء الاصطناعي.';

  @override
  String get linkCopied => 'تم نسخ الرابط';

  @override
  String get copyLink => 'نسخ الوصلة';

  @override
  String get share => 'يشارك';

  @override
  String get rateExperienceQuestion => 'كيف كانت تجربتك؟';

  @override
  String get rateExperienceHelper =>
      'يساعدنا تقييمك على التحسن والوصول إلى المزيد من الطلاب.';

  @override
  String get tapToRate => 'انقر للتقييم';

  @override
  String ratingSelected(int rating) {
    return '$rating / 5 محدد';
  }

  @override
  String get rateOnStore => 'قيّم على المتجر';

  @override
  String get sendFeedback => 'إرسال ردود الفعل';

  @override
  String feedbackSubject(Object rating) {
    return 'تعليقات فاينمان حول الذكاء الاصطناعي ($rating)';
  }

  @override
  String get feedbackBody => 'أرغب في مشاركة تعليقاتي حول Feynman AI.';

  @override
  String get cannotBeUndone => 'لا يمكن التراجع عن هذا';

  @override
  String get deleteAccountWarning =>
      'ستتم إزالة ملاحظاتك وتقدمك وبيانات حسابك نهائيًا.';

  @override
  String get delete => 'يمسح';

  @override
  String get deletionRequestDraftOpened =>
      'تم فتح مسودة البريد الإلكتروني لطلب الحذف';

  @override
  String get dangerZone => 'منطقة الخطر';

  @override
  String get deletingRemovesTitle => 'سيؤدي حذف حسابك إلى إزالة:';

  @override
  String get dangerItemNotes => 'جميع الملاحظات والمحتوى الذي تم إنشاؤه';

  @override
  String get dangerItemProgress => 'تعلم التاريخ والتقدم';

  @override
  String get dangerItemSubscription => 'الاشتراك وتفضيلات الملف الشخصي';

  @override
  String get typeDeleteToContinue => 'اكتب DELETE للمتابعة';

  @override
  String get appVersion => 'إصدار التطبيق';

  @override
  String get buildNumber => 'رقم البناء';

  @override
  String get releaseChannel => 'الافراج عن القناة';

  @override
  String get stable => 'مستقر';

  @override
  String get changelogPreview => 'معاينة سجل التغيير';

  @override
  String get changelogLineOne => 'تجربة إعدادات الملف الشخصي الجديدة';

  @override
  String get changelogLineTwo => 'تحسين التحولات paywall';

  @override
  String get changelogLineThree => 'إصلاحات الأداء والتلميع البصري';

  @override
  String get noUpdatesAvailable => 'لا توجد تحديثات متاحة';

  @override
  String get checkForUpdates => 'التحقق من وجود تحديثات';

  @override
  String premiumFeatureTitle(Object feature) {
    return '$feature is Premium';
  }

  @override
  String premiumFeatureMessage(Object feature) {
    return '$feature is available on Premium. Upgrade to unlock it in your library workflow.';
  }

  @override
  String get askAiFeatureLabel => 'Ask AI';

  @override
  String get translateFeatureLabel => 'Translate';

  @override
  String folderCountTitle(int count) {
    return 'Folders ($count)';
  }

  @override
  String folderNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# notes',
      one: '# note',
    );
    return '$_temp0';
  }

  @override
  String get createFolderCta => 'Create Folder';

  @override
  String get folderNameLabel => 'Folder Name';

  @override
  String get enterFolderName => 'Enter folder name';

  @override
  String get folderNameRequired => 'Folder name is required';

  @override
  String get folderNameTooLong => 'Folder name must be 25 characters or less';

  @override
  String get folderNameReserved => 'All Notes is reserved';

  @override
  String get folderNameExists => 'Folder name already exists';

  @override
  String get renameFolderTitle => 'Rename Folder';

  @override
  String get deleteFolderTitle => 'Delete Folder';

  @override
  String deleteFolderMessage(Object name) {
    return 'Delete \"$name\" folder? Notes inside will move to All Notes.';
  }

  @override
  String get memoryPracticeSection => 'Memory Practice';

  @override
  String get flashcardsFeature => 'Flashcards';

  @override
  String get quizFeature => 'Quiz';

  @override
  String get visualSection => 'Visual';

  @override
  String get mindMapFeature => 'Mind Map';

  @override
  String get transcriptFeature => 'Transcript';

  @override
  String get actionsSection => 'Actions';

  @override
  String get editNotesAction => 'Edit notes';

  @override
  String get moveToFolderAction => 'Move to folder';

  @override
  String deleteNoteMessage(Object title) {
    return 'Delete \"$title\"?';
  }

  @override
  String addToFolderLabel(Object folder) {
    return 'Add to ($folder)';
  }

  @override
  String get smartNotesSectionTitle => 'Smart Notes';

  @override
  String get keyPointsSectionTitle => 'Key Points';

  @override
  String get noteKeyPointsEmptyState =>
      'Create a richer note or edit this one to highlight the main takeaways.';

  @override
  String get noteBodySectionTitle => 'Note Body';

  @override
  String get noteBodyEmptyState =>
      'This note does not have editable content yet.';

  @override
  String get sourceMetadataSectionTitle => 'Source Metadata';

  @override
  String get sourceReferencesSectionTitle => 'Source References';

  @override
  String get transcriptPreviewSectionTitle => 'Transcript Preview';

  @override
  String get feynmanModeLabel => 'Feynman';

  @override
  String get askAiPromptHint => 'Ask about this note...';

  @override
  String get sendPromptLabel => 'Send';

  @override
  String get noteSummaryEmptyState => 'No summary generated for this note yet.';

  @override
  String get translationLanguageLabel => 'Translation language';

  @override
  String get translationGeneratingLabel => 'Generating translation...';

  @override
  String get translationGeneratePreviewLabel => 'Generate Preview';

  @override
  String get translationPreviewTitle => 'Translation Preview';

  @override
  String get saveTranslatedCopyLabel => 'Save translated copy';

  @override
  String get savingTranslatedCopyLabel => 'Saving copy...';

  @override
  String get translatedCopySourceLabel => 'AI Translation';

  @override
  String get translationSourceNoteMetadataLabel => 'Translated from note';

  @override
  String get translationTargetLanguageMetadataLabel => 'Target language';

  @override
  String translationSavedSnackbar(Object title) {
    return '\"$title\" saved to your library';
  }

  @override
  String get flashcardsSwipeHint =>
      '???? ?????? ?? ?????? ??????. ?????? ????? ?????? ?? ???????.';

  @override
  String get studyPrevious => '??????';

  @override
  String get studyNext => '??????';

  @override
  String get studyShowAnswer => '????? ???????';

  @override
  String get studyHideAnswer => '????? ???????';

  @override
  String get studyPromptLabel => '??????';

  @override
  String get studyAnswerLabel => '???????';

  @override
  String get studyHintLabel => '?????';

  @override
  String get studySourceSnippetLabel => '????? ?? ??????';

  @override
  String get studyThinkFirst => '??? ?????';

  @override
  String get studyRecallComplete => '????? ??????';

  @override
  String get flashcardsLoadErrorTitle => '???? ????? ???????? ?????????';

  @override
  String get flashcardsEmptyTitle => '?? ???? ?????? ???';

  @override
  String get flashcardsEmptyMessage =>
      '???? ?? ???? ?????? ?????? ?? ?? ????????? ???????.';

  @override
  String studyCardProgress(int current, int total) {
    return '??????? $current / $total';
  }

  @override
  String studyQuestionsCount(int count) {
    return '$count ????';
  }

  @override
  String studyCorrectCount(int count) {
    return '$count ?????';
  }

  @override
  String get quizLoadErrorTitle => '???? ????? ????????';

  @override
  String get quizEmptyTitle => '?? ???? ????? ?????? ???';

  @override
  String get quizEmptyMessage =>
      '???? ?? ???? ?????? ?????? ?? ?? ????????? ???????.';

  @override
  String get studyCurrentStatus => '??????';

  @override
  String get studyCompletedStatus => '?????';

  @override
  String get studyUpNextStatus => '??????';

  @override
  String get studyCorrectStatus => '????';

  @override
  String get studyReviewStatus => '????';

  @override
  String get studyContinue => '??????';

  @override
  String get studyFinish => '?????';

  @override
  String studyQuestionNumber(int number) {
    return '?????? $number';
  }

  @override
  String studyQuestionProgress(int current, int total) {
    return '?????? $current ?? $total';
  }

  @override
  String quizHeroSubtitle(int total, int correct) {
    return '?? ????? $total ??????? ????? ?????? ??? $correct ??? ????.';
  }

  @override
  String quizCompletionSummary(int percentage, Object title) {
    return '???? ?????? $percentage% ?? $title';
  }

  @override
  String get quizCompletionFootnote =>
      '????? ??? ??????? ??? ????? ?????? ????? ?????? ?? ??????? ????????.';
}
