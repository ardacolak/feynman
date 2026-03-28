// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get back => 'Geri';

  @override
  String get cancel => 'İptal';

  @override
  String get close => 'Kapat';

  @override
  String get restore => 'Geri Yükle';

  @override
  String get undo => 'Geri Al';

  @override
  String get save => 'Kaydet';

  @override
  String get start => 'Başlat';

  @override
  String get pause => 'Duraklat';

  @override
  String get review => 'Gözden Geçir';

  @override
  String get today => 'Bugün';

  @override
  String get overdue => 'Gecikmiş';

  @override
  String get free => 'Ücretsiz';

  @override
  String get premium => 'Premium';

  @override
  String get connected => 'Bağlı';

  @override
  String get englishOnlyNotice =>
      'Bu hukuki metin şu anda yalnızca İngilizce olarak sunuluyor.';

  @override
  String get openInBrowser => 'Tarayıcıda aç';

  @override
  String hiName(Object name) {
    return 'Merhaba, $name!';
  }

  @override
  String get guestUser => 'Misafir Kullanıcı';

  @override
  String get backToSchool => 'Okula Dönüş';

  @override
  String get sale50Off => '%50 indirim';

  @override
  String get getNow => 'Hemen Al';

  @override
  String get startLearning => 'Öğrenmeye\nBaşla';

  @override
  String get createNotes => 'Not Oluştur';

  @override
  String get createNotesDescription =>
      'Daha hızlı öğrenmek için notlar, testler, bilgi kartları ve daha fazlasını oluştur.';

  @override
  String get createQuiz => 'Quiz Oluştur';

  @override
  String get createQuizStarted => 'Quiz oluşturma başlatıldı';

  @override
  String get backToHome => 'Ana Sayfaya Dön';

  @override
  String get myLibrary => 'Kütüphanem';

  @override
  String get allNotes => 'Tüm Notlar';

  @override
  String get settings => 'Ayarlar';

  @override
  String get changeLanguage => 'Dili Değiştir';

  @override
  String get changeLanguageHelper => 'Uygulamada kullanılan dili değiştir';

  @override
  String get homeTab => 'Ana Sayfa';

  @override
  String get libraryTab => 'Kütüphane';

  @override
  String get progressTab => 'İlerleme';

  @override
  String get profileTab => 'Profil';

  @override
  String get welcomeTo => 'Hoş geldin';

  @override
  String get appTaglineTitle => '\"Feynman Tekniği\"';

  @override
  String get appTaglineSubtitle => '\"Her şeyi 5 yaşındaymışım gibi anlat\"';

  @override
  String get signInWithGoogle => 'Google ile giriş yap';

  @override
  String get skipForNow => 'Şimdilik geç';

  @override
  String get accountSecure => 'Hesabın güvende';

  @override
  String get byContinuingAgree => 'Devam ederek şunları kabul etmiş olursun:';

  @override
  String get andWord => 've';

  @override
  String get googleSignInCancelled => 'Google ile giriş iptal edildi.';

  @override
  String googleSignInFailed(Object error) {
    return 'Google ile giriş başarısız oldu: $error';
  }

  @override
  String get googleSignOutFailed => 'Çıkış yapılamadı. Lütfen tekrar dene.';

  @override
  String get connecting => 'Bağlanıyor...';

  @override
  String get syncYourProfileHint =>
      'Profilini senkronize etmek için Google ile giriş yap';

  @override
  String get logoutQuestion => 'Çıkış yapılsın mı?';

  @override
  String get logoutPrompt => 'Tekrar giriş yapman gerekecek.';

  @override
  String get logout => 'Çıkış Yap';

  @override
  String get joinDateUnavailable => 'Katılım tarihi yok';

  @override
  String joinedOn(Object date) {
    return 'Katıldı: $date';
  }

  @override
  String get firebaseConfigHint =>
      'Firebase henüz yapılandırılmadı. android/app klasörüne google-services.json ekleyin.';

  @override
  String get accountStatus => 'Hesap Durumu';

  @override
  String get version => 'Sürüm';

  @override
  String get goalsAndStreak => 'Hedefler ve Seri';

  @override
  String get rateFeynmanAi => 'Feynman AI\'ı 5 yıldızla değerlendir';

  @override
  String get shareFeynmanAi => 'Feynman AI\'ı paylaş';

  @override
  String get getHelp => 'Yardım Al';

  @override
  String get privacyPolicy => 'Gizlilik Politikası';

  @override
  String get termsOfService => 'Hizmet Şartları';

  @override
  String get superDangerZone => 'Süper Tehlikeli Bölge';

  @override
  String get deleteAccount => 'Hesabı Sil';

  @override
  String get searchNotesHint => 'Notlarda, özetlerde veya kaynaklarda ara...';

  @override
  String deletedNoteSnackbar(Object title) {
    return '\"$title\" silindi';
  }

  @override
  String get noMatchesFound => 'Eşleşme bulunamadı';

  @override
  String get noNotesYet => 'Henüz not yok';

  @override
  String differentKeywordForQuery(Object query) {
    return '\"$query\" için farklı bir anahtar kelime dene.';
  }

  @override
  String get createNotesFromPlusHint =>
      'Burada görmek için + düğmesinden not oluştur.';

  @override
  String get note => 'Not';

  @override
  String get backToLibrary => 'Kütüphaneye Dön';

  @override
  String get notePreviewPlaceholder =>
      'Bu alan not önizlemesi için ayrıldı. Sonraki adımda bunu oluşturduğun içerik modeliyle bağlayabilirsin.';

  @override
  String get progressTitle => 'İlerleme';

  @override
  String get last7Days => 'Son 7 gün';

  @override
  String get streakLabel => 'Seri';

  @override
  String get studyTimeLabel => 'Çalışma Süresi';

  @override
  String get notesCreatedLabel => 'Oluşturulan Not';

  @override
  String get avgQuizScoreLabel => 'Ortalama Quiz Puanı';

  @override
  String get metricTime => 'Süre';

  @override
  String get metricNotes => 'Notlar';

  @override
  String get metricQuizzes => 'Quizler';

  @override
  String get metricFlashcards => 'Bilgi Kartları';

  @override
  String get metricStudyTimeLegend => 'Çalışma süresi';

  @override
  String get metricNotesLegend => 'Oluşturulan notlar';

  @override
  String get metricQuizzesLegend => 'Tamamlanan quizler';

  @override
  String get metricFlashcardsLegend => 'Gözden geçirilen kartlar';

  @override
  String totalMetric(Object total, Object unit) {
    return 'Toplam: $total $unit';
  }

  @override
  String get weeklyActivity => 'Haftalık Aktivite';

  @override
  String get less => 'Az';

  @override
  String get more => 'Çok';

  @override
  String get topics => 'Konular';

  @override
  String get topicsEmpty =>
      'Öne çıkan konular, not oluşturup birkaç tekrar tamamladıktan sonra görünür.';

  @override
  String get todaysReview => 'Bugünkü tekrar';

  @override
  String get allCaughtUpToday => 'Bugünlük her şey tamam. Harika iş!';

  @override
  String get insights => 'İçgörüler';

  @override
  String get insightsEmpty =>
      'Not oluşturup quiz çözüp kartları gözden geçirdikçe içgörüler güncellenecek.';

  @override
  String get dayStreak => 'Günlük Seri';

  @override
  String get openStreakDetails => 'Seri Ayrıntılarını Aç';

  @override
  String get quickAddMinutes => 'Hızlı Dakika Ekle';

  @override
  String get todaySection => 'Bugün';

  @override
  String get weeklyGoal => 'Haftalık Hedef';

  @override
  String get activeDays => 'Aktif günler';

  @override
  String get weeklyTarget => 'Haftalık hedef';

  @override
  String get weeklyGoalCompletedMessage =>
      'Haftalık hedef tamamlandı. Aktif günlerini sürdürmeye devam et.';

  @override
  String weeklyGoalRemainingDaysMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# gün daha çalış.',
      one: '# gün daha çalış.',
    );
    return 'Hedefine ulaşmak için bu hafta $_temp0';
  }

  @override
  String get goalSettings => 'Hedef Ayarları';

  @override
  String get dailyGoal => 'Günlük Hedef';

  @override
  String get weeklyGoalSetting => 'Haftalık Hedef';

  @override
  String get saveGoals => 'Hedefleri Kaydet';

  @override
  String get badges => 'Rozetler';

  @override
  String get reminder => 'Hatırlatıcı';

  @override
  String reminderTime(Object time) {
    return 'Hatırlatma Saati: $time';
  }

  @override
  String get keepYourStreakAlive =>
      'Serini korumak için bugünkü hedefini tamamla.';

  @override
  String get startStudySession => 'Çalışma Oturumu Başlat';

  @override
  String get addMinutes => 'Dakika Ekle';

  @override
  String get bestStreak => 'En iyi seri';

  @override
  String get focusSession => 'Odak Oturumu';

  @override
  String get stopAndSave => 'Durdur ve Kaydet';

  @override
  String streakExtendedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# saat',
      one: '# saat',
    );
    return 'Serini uzattın. Gün içinde $_temp0 kaldı. Harika iş!';
  }

  @override
  String streakExtendedHoursCompact(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# saat',
      one: '# saat',
    );
    return 'Bugün $_temp0 kaldı.';
  }

  @override
  String streakStudyMoreMinutes(int count) {
    return 'Serini korumak için bugün $count dk daha çalış.';
  }

  @override
  String streakStudyMoreMinutesCompact(int count) {
    return 'Devam etmek için $count dk daha çalış.';
  }

  @override
  String streakProtectMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# günlük',
      one: '# günlük',
    );
    return '$_temp0 serini korumak için bugün başla.';
  }

  @override
  String get streakStartNewMessage =>
      'Yeni bir seri başlatmak için bugünkü hedefini tamamla.';

  @override
  String todayMinutesGoal(int today, int goal) {
    return '$today / $goal dk';
  }

  @override
  String dailyProgressToday(int today, int goal) {
    return 'Bugün $today / $goal dk';
  }

  @override
  String get restoringPurchases => 'Satın alımlar geri yükleniyor';

  @override
  String get processingPurchase => 'Satın alma işleniyor';

  @override
  String get loadingOffers => 'Teklifler yükleniyor';

  @override
  String get premiumActiveLabel => 'Premium Aktif';

  @override
  String get previewPremium => 'Premium Önizleme';

  @override
  String get startPremium => 'Premium\'u Başlat';

  @override
  String selectedOfferPreference(Object label) {
    return 'Seçilen teklif tercihi: $label';
  }

  @override
  String billingIntegrationStatus(Object label) {
    return 'Faturalandırma entegrasyonu: $label';
  }

  @override
  String get subscriptionStatusTitle => 'Abonelik durumu';

  @override
  String activeProductLabel(Object id) {
    return 'Aktif ürün: $id';
  }

  @override
  String paywallIssueLabel(Object issue) {
    return 'Ödeme duvarı sorunu: $issue';
  }

  @override
  String get billingPreviewModeMessage =>
      'Adapty önizleme modu aktif. Bu ekranı canlı mağaza satın alımlarına geçirmek için ADAPTY_PUBLIC_SDK_KEY ekleyin.';

  @override
  String get billingLoadingMessage =>
      'Adapty bağlı. Bu yerleşim için mağaza ürünleri yükleniyor.';

  @override
  String get billingErrorMessage =>
      'Adapty bağlı ancak ödeme duvarı yerleşimi yüklenemedi. Panel yapılandırması düzeltilene kadar bu ekranı önizleme modunda tutun.';

  @override
  String get billingReadyMessage =>
      'Adapty bağlı. Fiyatlar, satın alma akışı ve geri yükleme artık mevcut yerleşimdeki mağaza ürünlerini kullanıyor.';

  @override
  String get weeklyPlanTitle => 'Haftalık';

  @override
  String get weeklyPlanSubtitle => 'Yoğun sınav dönemleri için esnek erişim';

  @override
  String get yearlyPlanTitle => 'Yıllık';

  @override
  String get yearlyPlanSubtitle => 'Düzenli günlük çalışma için en iyi değer';

  @override
  String get monthlyPlanTitle => 'Aylık';

  @override
  String get monthlyPlanSubtitle =>
      'Daha kısa çalışma döngüleri için dengeli seçenek';

  @override
  String get previewOnly => 'Sadece önizleme';

  @override
  String get bestOffer => 'EN İYİ TEKLİF';

  @override
  String get popular => 'POPÜLER';

  @override
  String get purchasesRestored => 'Satın alımlar başarıyla geri yüklendi.';

  @override
  String get noActivePurchasesToRestore =>
      'Geri yüklenecek etkin bir satın alım bulunamadı.';

  @override
  String get purchaseCancelled => 'Satın alma iptal edildi.';

  @override
  String get purchasePending => 'Satın alma onay bekliyor.';

  @override
  String get premiumAccessUpdated => 'Premium erişim başarıyla güncellendi.';

  @override
  String purchaseFailed(Object error) {
    return 'Satın alma başarısız oldu: $error';
  }

  @override
  String restoreFailed(Object error) {
    return 'Geri yükleme başarısız oldu: $error';
  }

  @override
  String get adaptyNotConfigured => 'Adapty yapılandırılmadı';

  @override
  String get adaptyConnectedPaywallUnavailable =>
      'Adapty bağlı, ödeme duvarı kullanılamıyor';

  @override
  String get syncingStoreProducts => 'Mağaza ürünleri eşitleniyor';

  @override
  String get adaptyConnected => 'Adapty bağlı';

  @override
  String get adaptyConnectedNoProducts => 'Adapty bağlı, ürün yüklenmedi';

  @override
  String get pricingNotOpenedYet => 'Fiyatlandırma henüz açılmadı';

  @override
  String lastCheckoutVisitLabel(Object value) {
    return 'Son ödeme ekranı ziyareti: $value';
  }

  @override
  String get noRestoreRequestYet => 'Henüz geri yükleme isteği gönderilmedi';

  @override
  String lastRestoreRequestLabel(Object value) {
    return 'Son geri yükleme isteği: $value';
  }

  @override
  String get noPremiumEntitlement => 'Etkin premium hakkı yok';

  @override
  String premiumActiveUntilLabel(Object date) {
    return 'Premium şu tarihe kadar aktif: $date';
  }

  @override
  String get premiumActiveSummary =>
      'Premium aktif. Tüm içerik üretim modlarının kilidi açık.';

  @override
  String freePlanGenerationSummary(int limit) {
    return 'Ücretsiz plan günde $limit metin/görsel üretimi içerir. Ses, YouTube ve PDF üretimi Premium gerektirir.';
  }

  @override
  String get unlimitedGenerationAvailable =>
      'Bu hesap için sınırsız not üretimi kullanılabilir.';

  @override
  String generationPremiumTitle(Object label) {
    return '$label Premium özelliğidir';
  }

  @override
  String generationPremiumMessage(Object label) {
    return '$label Premium planla kullanılabilir. PDF, YouTube ve sesli not üretimini açmak için yükseltme yap.';
  }

  @override
  String get dailyFreeLimitReachedTitle => 'Günlük ücretsiz limit doldu';

  @override
  String get dailyFreeLimitReachedMessage =>
      'Ücretsiz plan günde 2 metin/görsel not üretimi içerir. Sınırsız devam etmek için yükseltme yap.';

  @override
  String get generationAvailableTitle => 'Üretim kullanılabilir';

  @override
  String generationAvailableMessage(int count) {
    return 'Ücretsiz planda bugün için $count metin/görsel üretim hakkı kaldı.';
  }

  @override
  String freePlanSummaryLabel(int remaining, int limit) {
    return 'Ücretsiz plan: bugün $limit hakkın $remaining tanesi kaldı.';
  }

  @override
  String get createSheetTitle => 'Not/Oyun/Öğrenme Oluştur';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get recordAudio => 'Ses Kaydet';

  @override
  String get recordAudioSubtitle => 'Herhangi bir ses kaydından not oluştur';

  @override
  String get uploadAudio => 'Ses Yükle';

  @override
  String get uploadAudioSubtitle =>
      'Konu oluşturmak için bir ses dosyası yükle';

  @override
  String get captureTextOrImage => 'Metin veya Görsel Yakala';

  @override
  String get captureTextOrImageSubtitle =>
      'Konu oluşturmak için istediğini yakala';

  @override
  String get youtubeVideo => 'YouTube Videosu';

  @override
  String get youtubeSubtitle =>
      'Konu oluşturmak için bir YouTube video bağlantısı gir';

  @override
  String get pdfBookOrDocument => 'PDF kitap veya belge';

  @override
  String get pdfSubtitle => 'Konu oluşturmak için bir PDF belge yükle';

  @override
  String get customText => 'Özel metin';

  @override
  String get customTextSubtitle => 'Konu oluşturmak için özel metin gir';

  @override
  String get topicGenerateLanguage => 'Konu üretim dili';

  @override
  String get autoDetectLanguage => 'Otomatik algıla';

  @override
  String get generateTopic => 'Konu Oluştur';

  @override
  String get generating => 'Oluşturuluyor...';

  @override
  String get generatingNotes => 'Notlar oluşturuluyor...';

  @override
  String get generatedTopic => 'Oluşturulan Konu';

  @override
  String get keyPoints => 'Ana noktalar';

  @override
  String get sourceMetadata => 'Kaynak meta verileri';

  @override
  String get sourceReferences => 'Kaynak referansları';

  @override
  String get clipboardEmpty => 'Pano boş';

  @override
  String get pasteText => 'Metni yapıştır';

  @override
  String get enterYourText => 'Metnini gir';

  @override
  String get typeOrPasteTextHere => 'Metnini buraya yaz veya yapıştır...';

  @override
  String atLeastCharactersError(int min, int current) {
    return 'Lütfen en az $min karakter gir ($current/$min)';
  }

  @override
  String get pressToUploadPdf => 'PDF yüklemek için dokun';

  @override
  String get supportedPdfFormats => '(Desteklenen format: pdf, en fazla 30MB)';

  @override
  String get changeFile => 'Dosyayı değiştir';

  @override
  String get validPdfFileError => 'Lütfen geçerli bir PDF dosyası seç';

  @override
  String get pdfTooLargeError => 'PDF en fazla 30MB olabilir';

  @override
  String get pressToUploadAudio => 'Ses yüklemek için dokun';

  @override
  String get uploading => 'Yükleniyor...';

  @override
  String get supportedAudioFormats =>
      '(Desteklenen formatlar: mp3, wav, m4a, ogg, flac)';

  @override
  String get audioUploaded => 'Ses yüklendi';

  @override
  String get preview => 'Önizle';

  @override
  String durationLabel(Object value) {
    return 'Süre: $value';
  }

  @override
  String get transcriptionTitle => 'Transkripsiyon';

  @override
  String get uploadAudioStatusIdle =>
      'Notlara dönüştürmek için bir ses dosyası yükle.';

  @override
  String get audioSelectedReady =>
      'Ses dosyası seçildi. Transkripsiyon için hazır.';

  @override
  String get widgetTestAudioSelected => 'Widget test ses dosyası seçildi.';

  @override
  String get audioUploadFailed =>
      'Ses yükleme başarısız oldu. Lütfen tekrar dene.';

  @override
  String get downloadingSpeechModel =>
      'Cihaz içi konuşma modeli indiriliyor...';

  @override
  String get transcribingAudioOnDevice => 'Ses bu cihazda çözümleniyor...';

  @override
  String get transcriptionReady => 'Transkripsiyon hazır.';

  @override
  String get transcribingAudio => 'Ses çözümleniyor...';

  @override
  String get generateFromYoutube => 'YouTube\'dan oluştur';

  @override
  String get youtubeDescription =>
      'Bir ders, eğitim veya kısa video bağlantısı yapıştır ve nota hazır bir özet oluştur.';

  @override
  String get enterYoutubeUrl => 'YouTube URL gir';

  @override
  String get pasteLink => 'Bağlantıyı yapıştır';

  @override
  String get openYoutubeApp => 'YouTube Uygulamasını Aç';

  @override
  String get validYoutubeUrlError => 'Lütfen geçerli bir YouTube URL\'si gir';

  @override
  String get transcriptUnavailableForVideo =>
      'Bu video için transkript mevcut değil.';

  @override
  String get videoAnalysisFailed =>
      'Video analizi başarısız oldu. Lütfen tekrar dene.';

  @override
  String get analyzingVideo => 'Video analiz ediliyor...';

  @override
  String get relativeJustNow => 'az önce';

  @override
  String relativeMinutesAgo(int count) {
    return '$count dk önce';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count sa önce';
  }

  @override
  String get relativeOneDayAgo => '1 gün önce';

  @override
  String relativeDaysAgo(int count) {
    return '$count gün önce';
  }

  @override
  String lastUpdated(Object date) {
    return 'Son güncelleme: $date';
  }

  @override
  String get daysShortUnit => 'g';

  @override
  String get minutesShortUnit => 'dk';

  @override
  String get notesUnit => 'not';

  @override
  String get quizzesUnit => 'quiz';

  @override
  String get cardsUnit => 'kart';

  @override
  String dayCountLabel(int count) {
    return '$count gün';
  }

  @override
  String minuteCountLabel(int count) {
    return '$count dk';
  }

  @override
  String characterCount(int count) {
    return '$count karakter';
  }

  @override
  String get notNow => 'Şimdi değil';

  @override
  String get viewPremium => 'Premium\'u Gör';

  @override
  String get recordTapMicToStart => 'Kaydı başlatmak için mikrofona dokun';

  @override
  String get speechRecognitionUnavailableDevice =>
      'Konuşma tanıma bu cihazda kullanılamıyor.';

  @override
  String get microphoneAccessInitFailed => 'Mikrofon erişimi başlatılamadı.';

  @override
  String get speechRecognitionUnavailable => 'Konuşma tanıma kullanılamıyor.';

  @override
  String get listening => 'Dinleniyor...';

  @override
  String get transcriptReadyToGenerate => 'Transkript oluşturmaya hazır.';

  @override
  String get couldNotStartSpeechRecognition => 'Konuşma tanıma başlatılamadı.';

  @override
  String get recording => 'Kaydediliyor...';

  @override
  String get recordingStoppedNoSpeech =>
      'Kayıt durdu. Henüz konuşma algılanmadı.';

  @override
  String get recordSpeechFirst =>
      'Önce biraz konuşma kaydet ki bunu notlara dönüştürebilelim.';

  @override
  String get noteGenerationFailed =>
      'Not oluşturma başarısız oldu. Lütfen tekrar dene.';

  @override
  String get liveTranscriptPlaceholder =>
      'Sen konuşurken canlı transkript burada görünecek.';

  @override
  String get generateNote => 'Not Oluştur';

  @override
  String get widgetTestFallbackImageCaptured =>
      'Widget test yedek görseli yakalandı.';

  @override
  String get widgetTestImageCaptured => 'Widget test görseli yakalandı';

  @override
  String get imageCapturedNoOcr =>
      'Görsel yakalandı. OCR henüz metin algılayamadı.';

  @override
  String get imageCapturedExtracted =>
      'Görsel yakalandı ve metin başarıyla çıkarıldı.';

  @override
  String get noTextDetectedManualEntry =>
      'Metin algılanmadı. Metni elle yazabilir veya yapıştırabilirsin.';

  @override
  String get textExtractedFromImage => 'Metin görselden çıkarıldı.';

  @override
  String get imageCaptureFailed =>
      'Görsel yakalama veya OCR başarısız oldu. Lütfen tekrar dene.';

  @override
  String get sampleTextPasted => 'Örnek metin yapıştırıldı';

  @override
  String get captureOrEnterTextFirst => 'Önce bir görsel yakala veya metin gir';

  @override
  String get scanning => 'Taranıyor...';

  @override
  String get captureImage => 'Görsel Yakala';

  @override
  String get capturedImage => 'Yakalanan görsel';

  @override
  String get pasteOrTypeTextHere => 'Metni buraya yapıştır veya yaz...';

  @override
  String get pdfSelected => 'PDF seçildi';

  @override
  String get choosePdfFirst => 'Lütfen önce bir PDF seç';

  @override
  String get choosePdf => 'PDF Seç';

  @override
  String get noPdfSelected => 'PDF seçilmedi';

  @override
  String estimatedPages(int count) {
    return 'Tahmini sayfa: $count';
  }

  @override
  String get masteryLockedIn => 'Sağlam';

  @override
  String get masteryOnTrack => 'Yolunda';

  @override
  String get masteryInProgress => 'İlerliyor';

  @override
  String get masteryNeedsFocus => 'Odaklanman gerek';

  @override
  String topicOverdueCardsSlowingRetention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kart',
      one: 'kart',
    );
    return '$count geciken $_temp0 kalıcılığı yavaşlatıyor.';
  }

  @override
  String topicMomentumUp(int points) {
    return 'Son bir haftada ivme $points puan arttı.';
  }

  @override
  String topicMasterySlipped(int points) {
    return 'Hakimiyet bu hafta $points puan düştü.';
  }

  @override
  String topicCardsDueTodayKeepStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kart',
      one: 'kart',
    );
    return 'Bugün $count $_temp0 zamanı geldi. Seriyi sürdür.';
  }

  @override
  String topicQuizAndRecall(int quiz, int recall) {
    return 'Quiz ortalaması %$quiz, hatırlama oranı %$recall.';
  }

  @override
  String topicQuizAverageRecent(int score) {
    return 'Son denemelerde quiz ortalaması %$score.';
  }

  @override
  String topicRecallRateMastery(int recall, int mastery) {
    return 'Hatırlama oranı %$recall, hakimiyet %$mastery.';
  }

  @override
  String get topicNewBuildFirstReview =>
      'Yeni konu. İlk tekrar döngüsünü oluştur.';

  @override
  String get insightStartHere => 'Buradan başla';

  @override
  String get insightCreateFirstNote => 'İlk notunu oluştur';

  @override
  String get insightUnlockAfterFirstSession =>
      'İçgörüler ilk çalışma oturumundan sonra açılır.';

  @override
  String get insightBestDay => 'En iyi gün';

  @override
  String get insightPeakTime => 'En verimli zaman';

  @override
  String get insightStrongestTopic => 'En güçlü konu';

  @override
  String get insightFocusNext => 'Sıradaki odak';

  @override
  String insightBestDayAverage(int minutes, Object day) {
    return '$day günü çalıştığında ortalama $minutes dk geçiriyorsun.';
  }

  @override
  String insightBestDayConsistent(Object day) {
    return 'En tutarlı şekilde $day günü çalışıyorsun.';
  }

  @override
  String insightPeakTimeMinutes(int minutes) {
    return 'En güçlü zaman aralığında $minutes dk kaydedildi.';
  }

  @override
  String get insightPeakTimeActions =>
      'Çalışma hareketlerinin çoğu bu zaman aralığında gerçekleşiyor.';

  @override
  String insightStrongestTopicNoOverdue(int mastery) {
    return '%$mastery hakimiyet ve geciken kart yok.';
  }

  @override
  String insightStrongestTopicWithOverdue(int mastery, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kart kaldı',
      one: 'kart kaldı',
    );
    return '%$mastery hakimiyet var ama $count geciken $_temp0.';
  }

  @override
  String get insightStayConsistent => 'Düzeni koru';

  @override
  String get insightNoUrgentReviewPressure =>
      'Şu anda acil tekrar baskısı yok.';

  @override
  String insightFocusOverdueBlocking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kart',
      one: 'kart',
    );
    return '$count geciken $_temp0 kalıcılığı engelliyor.';
  }

  @override
  String insightFocusDueAndMastery(int count, int mastery) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kartın',
      one: 'kartın',
    );
    return '$count $_temp0 zamanı geldi ve hakimiyet %$mastery.';
  }

  @override
  String get timeWindowMorning => 'Sabah';

  @override
  String get timeWindowAfternoon => 'Öğleden sonra';

  @override
  String get timeWindowEvening => 'Akşam';

  @override
  String get timeWindowLateNight => 'Gece geç saatler';

  @override
  String get badgeUnlocked => 'Açıldı';

  @override
  String badgeDaysToUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'gün',
      one: 'gün',
    );
    return 'Açmak için $count $_temp0 kaldı';
  }

  @override
  String badgeWeeksToUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hafta',
      one: 'hafta',
    );
    return 'Açmak için $count $_temp0 kaldı';
  }

  @override
  String get badgeTitleStreak3 => '3 Günlük Alev';

  @override
  String get badgeRuleStreak3 => '3 günlük seri yap';

  @override
  String get badgeTitleStreak7 => '7 Günlük Alev';

  @override
  String get badgeRuleStreak7 => '7 günlük seri yap';

  @override
  String get badgeTitleStreak14 => '14 Günlük Alev';

  @override
  String get badgeRuleStreak14 => '14 günlük seri yap';

  @override
  String get badgeTitleStreak30 => '30 Günlük Alev';

  @override
  String get badgeRuleStreak30 => '30 günlük seri yap';

  @override
  String get badgeTitleStreak60 => '60 Günlük Alev';

  @override
  String get badgeRuleStreak60 => '60 günlük seri yap';

  @override
  String get badgeTitleStreak100 => '100 Günlük Alev';

  @override
  String get badgeRuleStreak100 => '100 günlük seri yap';

  @override
  String get badgeTitleWeekly1 => 'Haftalık Kazanan';

  @override
  String get badgeRuleWeekly1 => 'Haftalık hedefine bir kez ulaş';

  @override
  String get badgeTitleWeekly4 => 'Aylık İvme';

  @override
  String get badgeRuleWeekly4 => '4 hafta boyunca haftalık hedefine ulaş';

  @override
  String get badgeTitleDaily7 => 'Günlük 7';

  @override
  String get badgeRuleDaily7 => 'Günlük hedefe 7 kez ulaş';

  @override
  String get badgeTitleDaily30 => 'Günlük 30';

  @override
  String get badgeRuleDaily30 => 'Günlük hedefe 30 kez ulaş';

  @override
  String get storeProductManagedByAdapty =>
      'Mağaza ürünü Adapty yerleşimi tarafından yönetiliyor';

  @override
  String get adaptyConfigurePurchasesMessage =>
      'Adapty yapılandırılmadı. Satın almayı açmak için ADAPTY_PUBLIC_SDK_KEY ekleyin.';

  @override
  String get offerUnavailableMessage =>
      'Bu teklif mevcut uygulama için Adapty içinde kullanılamıyor.';

  @override
  String get adaptyConfigureRestoreMessage =>
      'Adapty yapılandırılmadı. Geri yüklemeyi açmak için ADAPTY_PUBLIC_SDK_KEY ekleyin.';

  @override
  String get oneTimePurchase => 'Tek seferlik satın alma';

  @override
  String renewsEvery(Object period) {
    return 'Her $period yenilenir';
  }

  @override
  String freeTrialLabel(Object periods, Object period) {
    return 'Ücretsiz deneme: $periods $period';
  }

  @override
  String get freeTrialAvailable => 'Ücretsiz deneme mevcut';

  @override
  String introOfferFrom(Object price) {
    return 'Başlangıç teklifi $price itibarıyla';
  }

  @override
  String get introOfferAvailable => 'Başlangıç teklifi mevcut';

  @override
  String get specialOfferAvailable => 'Özel teklif mevcut';

  @override
  String get periodDay => 'gün';

  @override
  String get periodWeek => 'hafta';

  @override
  String get periodMonth => 'ay';

  @override
  String get periodYear => 'yıl';

  @override
  String get periodOther => 'dönem';

  @override
  String get currentPlan => 'Mevcut Plan';

  @override
  String get billingStatus => 'Faturalandırma Durumu';

  @override
  String get selectedOffer => 'Seçili teklif';

  @override
  String get checkout => 'Ödeme';

  @override
  String get storeSync => 'Mağaza senkronu';

  @override
  String get product => 'Ürün';

  @override
  String get profileId => 'Profil Kimliği';

  @override
  String get customerId => 'Müşteri Kimliği';

  @override
  String get currentProductValue => 'Mevcut Ürün Değeri';

  @override
  String get accountBenefitGeneration =>
      'Metin, PDF, görsel, ses ve YouTube kaynaklarından not oluştur';

  @override
  String get accountBenefitReview =>
      'Bilgi kartları, quizler ve aralıklı tekrar kuyruğuyla çalış';

  @override
  String get accountBenefitProgress =>
      'Çalışma etkinliğini, serileri ve konu ilerlemesini takip et';

  @override
  String get accountBenefitOrganize =>
      'Notları klasörlerde düzenle ve sonra düzenlemeye devam et';

  @override
  String get openPremiumPlans => 'Premium Planları Aç';

  @override
  String get restorePurchasesCta => 'Satın Alımları Geri Yükle';

  @override
  String get faqCreateNoteQuestion => 'Yeni bir not nasıl oluştururum?';

  @override
  String get faqCreateNoteAnswer =>
      '+ düğmesini kullan ve Not Oluştur seçeneğini seç.';

  @override
  String get faqRestoreQuestion => 'Satın alımlarımı nasıl geri yüklerim?';

  @override
  String get faqRestoreAnswer =>
      'Planını senkronize etmek için Hesap Durumu\'nu aç ve Satın Alımları Geri Yükle\'ye dokun.';

  @override
  String get faqChangeLanguageQuestion =>
      'Uygulama dilini değiştirebilir miyim?';

  @override
  String get faqChangeLanguageAnswer =>
      'Evet. Profil > Ayarlar > Dili Değiştir yoluna gidip kaydet.';

  @override
  String get faqContactSupportQuestion => 'Destek ekibine nasıl ulaşırım?';

  @override
  String get faqContactSupportAnswer =>
      'Bize e-posta göndermek için aşağıdaki Destekle İletişime Geç kartını kullan.';

  @override
  String get contactSupport => 'Destekle İletişime Geç';

  @override
  String get sendEmail => 'E-posta Gönder';

  @override
  String get reportBug => 'Hata bildir';

  @override
  String get bugDescriptionHint => 'Ne olduğunu anlat...';

  @override
  String get bugReportDraftOpened => 'Hata raporu taslağı açıldı';

  @override
  String get submit => 'Gönder';

  @override
  String get shareAppDescription =>
      'Notlar, quizler ve yapay zeka destekli öğrenme araçlarıyla daha hızlı öğren.';

  @override
  String get linkCopied => 'Bağlantı kopyalandı';

  @override
  String get copyLink => 'Bağlantıyı Kopyala';

  @override
  String get share => 'Paylaş';

  @override
  String get rateExperienceQuestion => 'Deneyimin nasıldı?';

  @override
  String get rateExperienceHelper =>
      'Puanın bizi geliştirmemize ve daha fazla öğrenciye ulaşmamıza yardımcı olur.';

  @override
  String get tapToRate => 'Puan vermek için dokun';

  @override
  String ratingSelected(int rating) {
    return '$rating / 5 seçildi';
  }

  @override
  String get rateOnStore => 'Mağazada Puanla';

  @override
  String get sendFeedback => 'Geri bildirim gönder';

  @override
  String feedbackSubject(Object rating) {
    return 'Feynman AI Geri Bildirim ($rating)';
  }

  @override
  String get feedbackBody =>
      'Feynman AI hakkında geri bildirim paylaşmak istiyorum.';

  @override
  String get cannotBeUndone => 'Bu işlem geri alınamaz';

  @override
  String get deleteAccountWarning =>
      'Notların, ilerlemen ve hesap verilerin kalıcı olarak silinecek.';

  @override
  String get delete => 'Sil';

  @override
  String get deletionRequestDraftOpened =>
      'Hesap silme isteği e-posta taslağı açıldı';

  @override
  String get dangerZone => 'Tehlikeli Bölge';

  @override
  String get deletingRemovesTitle =>
      'Hesabını silmek kalıcı olarak şunları kaldırır:';

  @override
  String get dangerItemNotes => 'Tüm notlar ve oluşturulan içerikler';

  @override
  String get dangerItemProgress => 'Öğrenme geçmişi ve ilerleme';

  @override
  String get dangerItemSubscription => 'Abonelik ve profil tercihleri';

  @override
  String get typeDeleteToContinue => 'Devam etmek için DELETE yaz';

  @override
  String get appVersion => 'Uygulama Sürümü';

  @override
  String get buildNumber => 'Yapı Numarası';

  @override
  String get releaseChannel => 'Yayın Kanalı';

  @override
  String get stable => 'Kararlı';

  @override
  String get changelogPreview => 'Değişiklik Özeti';

  @override
  String get changelogLineOne => 'Yeni profil ayarları deneyimi';

  @override
  String get changelogLineTwo => 'Geliştirilmiş paywall geçişleri';

  @override
  String get changelogLineThree =>
      'Performans düzeltmeleri ve görsel iyileştirmeler';

  @override
  String get noUpdatesAvailable => 'Güncelleme yok';

  @override
  String get checkForUpdates => 'Güncellemeleri Kontrol Et';

  @override
  String premiumFeatureTitle(Object feature) {
    return '$feature Premium özelliğidir';
  }

  @override
  String premiumFeatureMessage(Object feature) {
    return '$feature yalnızca Premium planda kullanılabilir. Kütüphane akışında kilidini açmak için yükselt.';
  }

  @override
  String get askAiFeatureLabel => 'Yapay Zekaya Sor';

  @override
  String get translateFeatureLabel => 'Çevir';

  @override
  String folderCountTitle(int count) {
    return 'Klasörler ($count)';
  }

  @override
  String folderNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# not',
      one: '# not',
    );
    return '$_temp0';
  }

  @override
  String get createFolderCta => 'Klasör Oluştur';

  @override
  String get folderNameLabel => 'Klasör Adı';

  @override
  String get enterFolderName => 'Klasör adı gir';

  @override
  String get folderNameRequired => 'Klasör adı gerekli';

  @override
  String get folderNameTooLong =>
      'Klasör adı 25 karakter veya daha kısa olmalı';

  @override
  String get folderNameReserved => 'Tüm Notlar ayrılmış bir addır';

  @override
  String get folderNameExists => 'Bu klasör adı zaten var';

  @override
  String get renameFolderTitle => 'Klasörü Yeniden Adlandır';

  @override
  String get deleteFolderTitle => 'Klasörü Sil';

  @override
  String deleteFolderMessage(Object name) {
    return '\"$name\" klasörü silinsin mi? İçindeki notlar Tüm Notlar\'a taşınacak.';
  }

  @override
  String get memoryPracticeSection => 'Hafıza Pratiği';

  @override
  String get flashcardsFeature => 'Bilgi Kartları';

  @override
  String get quizFeature => 'Quiz';

  @override
  String get visualSection => 'Görsel';

  @override
  String get mindMapFeature => 'Zihin Haritası';

  @override
  String get transcriptFeature => 'Transkript';

  @override
  String get actionsSection => 'İşlemler';

  @override
  String get editNotesAction => 'Notları düzenle';

  @override
  String get moveToFolderAction => 'Klasöre taşı';

  @override
  String deleteNoteMessage(Object title) {
    return '\"$title\" silinsin mi?';
  }

  @override
  String addToFolderLabel(Object folder) {
    return 'Ekle ($folder)';
  }

  @override
  String get smartNotesSectionTitle => 'Akıllı Notlar';

  @override
  String get keyPointsSectionTitle => 'Ana Noktalar';

  @override
  String get noteKeyPointsEmptyState =>
      'Ana çıkarımları görmek için daha zengin bir not oluştur ya da bunu düzenle.';

  @override
  String get noteBodySectionTitle => 'Not Gövdesi';

  @override
  String get noteBodyEmptyState => 'Bu notta henüz düzenlenebilir içerik yok.';

  @override
  String get sourceMetadataSectionTitle => 'Kaynak Meta Verileri';

  @override
  String get sourceReferencesSectionTitle => 'Kaynak Referansları';

  @override
  String get transcriptPreviewSectionTitle => 'Transkript Önizlemesi';

  @override
  String get feynmanModeLabel => 'Feynman';

  @override
  String get askAiPromptHint => 'Bu not hakkında sor...';

  @override
  String get sendPromptLabel => 'Gönder';

  @override
  String get noteSummaryEmptyState => 'Bu not için henüz özet oluşturulmamış.';

  @override
  String get translationLanguageLabel => 'Çeviri dili';

  @override
  String get translationGeneratingLabel => 'Çeviri oluşturuluyor...';

  @override
  String get translationGeneratePreviewLabel => 'Önizleme Oluştur';

  @override
  String get translationPreviewTitle => 'Çeviri Önizlemesi';

  @override
  String get saveTranslatedCopyLabel => 'Çevrilmiş kopyayı kaydet';

  @override
  String get savingTranslatedCopyLabel => 'Kopya kaydediliyor...';

  @override
  String get translatedCopySourceLabel => 'YZ Çevirisi';

  @override
  String get translationSourceNoteMetadataLabel => 'Çeviri kaynak notu';

  @override
  String get translationTargetLanguageMetadataLabel => 'Hedef dil';

  @override
  String translationSavedSnackbar(Object title) {
    return '\"$title\" kütüphanene kaydedildi';
  }

  @override
  String get flashcardsSwipeHint =>
      'Geçmek için sağa veya sola kaydır. Cevabı kontrol etmek için göster butonunu kullan.';

  @override
  String get studyPrevious => 'Önceki';

  @override
  String get studyNext => 'Sonraki';

  @override
  String get studyShowAnswer => 'Cevabı göster';

  @override
  String get studyHideAnswer => 'Cevabı gizle';

  @override
  String get studyPromptLabel => 'Soru';

  @override
  String get studyAnswerLabel => 'Cevap';

  @override
  String get studyHintLabel => 'İpucu';

  @override
  String get studySourceSnippetLabel => 'Kaynak parçası';

  @override
  String get studyThinkFirst => 'Önce düşün';

  @override
  String get studyRecallComplete => 'Hatırlama tamam';

  @override
  String get flashcardsLoadErrorTitle => 'Bilgi kartları yüklenemedi';

  @override
  String get flashcardsEmptyTitle => 'Henüz bilgi kartı yok';

  @override
  String get flashcardsEmptyMessage =>
      'Önce not oluştur ya da notu zenginleştir, sonra kart olarak tekrar gel.';

  @override
  String studyCardProgress(int current, int total) {
    return 'Kart $current / $total';
  }

  @override
  String studyQuestionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Soru',
      one: '# Soru',
    );
    return '$_temp0';
  }

  @override
  String studyCorrectCount(int count) {
    return '$count Doğru';
  }

  @override
  String get quizLoadErrorTitle => 'Quiz yüklenemedi';

  @override
  String get quizEmptyTitle => 'Henüz quiz sorusu yok';

  @override
  String get quizEmptyMessage =>
      'Önce not oluştur ya da notu zenginleştir, sonra quiz olarak tekrar gel.';

  @override
  String get studyCurrentStatus => 'Aktif';

  @override
  String get studyCompletedStatus => 'Tamamlandı';

  @override
  String get studyUpNextStatus => 'Sırada';

  @override
  String get studyCorrectStatus => 'Doğru';

  @override
  String get studyReviewStatus => 'Gözden geçir';

  @override
  String get studyContinue => 'Devam et';

  @override
  String get studyFinish => 'Bitir';

  @override
  String studyQuestionNumber(int number) {
    return 'Soru $number';
  }

  @override
  String studyQuestionProgress(int current, int total) {
    return '$total sorudan $current. soru';
  }

  @override
  String quizHeroSubtitle(int total, int correct) {
    return '$total soru hazır, şu ana kadar $correct doğru.';
  }

  @override
  String quizCompletionSummary(int percentage, Object title) {
    return '$title için %$percentage doğru';
  }

  @override
  String get quizCompletionFootnote =>
      'Bu puan, kaydedilen notundan yerel olarak üretilen quiz sorularına göre hesaplandı.';
}
