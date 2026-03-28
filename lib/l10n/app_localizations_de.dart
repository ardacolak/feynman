// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get back => 'Zurück';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get close => 'Schließen';

  @override
  String get restore => 'Wiederherstellen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get save => 'Speichern';

  @override
  String get start => 'Starten';

  @override
  String get pause => 'Pausieren';

  @override
  String get review => 'Wiederholen';

  @override
  String get today => 'Heute';

  @override
  String get overdue => 'Überfällig';

  @override
  String get free => 'Kostenlos';

  @override
  String get premium => 'Premium';

  @override
  String get connected => 'Verbunden';

  @override
  String get englishOnlyNotice =>
      'Dieser Rechtstext ist derzeit nur auf Englisch verfügbar.';

  @override
  String get openInBrowser => 'Im Browser öffnen';

  @override
  String hiName(Object name) {
    return 'Hallo, $name!';
  }

  @override
  String get guestUser => 'Gastnutzer';

  @override
  String get backToSchool => 'Zurück zur Schule';

  @override
  String get sale50Off => '50 % Rabatt';

  @override
  String get getNow => 'Jetzt holen';

  @override
  String get startLearning => 'Lernen\nstarten';

  @override
  String get createNotes => 'Notizen erstellen';

  @override
  String get createNotesDescription =>
      'Erstelle Notizen, Quizze, Lernkarten und mehr, damit du schneller lernst.';

  @override
  String get createQuiz => 'Quiz erstellen';

  @override
  String get createQuizStarted => 'Quiz-Erstellung gestartet';

  @override
  String get backToHome => 'Zur Startseite';

  @override
  String get myLibrary => 'Meine Bibliothek';

  @override
  String get allNotes => 'Alle Notizen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get changeLanguage => 'Sprache ändern';

  @override
  String get changeLanguageHelper => 'Ändere die in der App verwendete Sprache';

  @override
  String get homeTab => 'Start';

  @override
  String get libraryTab => 'Bibliothek';

  @override
  String get progressTab => 'Fortschritt';

  @override
  String get profileTab => 'Profil';

  @override
  String get welcomeTo => 'Willkommen bei';

  @override
  String get appTaglineTitle => '\"Die Feynman-Technik\"';

  @override
  String get appTaglineSubtitle => '\"Erkläre alles so, als wäre ich 5\"';

  @override
  String get signInWithGoogle => 'Mit Google anmelden';

  @override
  String get skipForNow => 'Vorerst überspringen';

  @override
  String get accountSecure => 'Dein Konto ist sicher';

  @override
  String get byContinuingAgree => 'Wenn du fortfährst, stimmst du unserer';

  @override
  String get andWord => 'und';

  @override
  String get googleSignInCancelled => 'Google-Anmeldung wurde abgebrochen.';

  @override
  String googleSignInFailed(Object error) {
    return 'Google-Anmeldung fehlgeschlagen: $error';
  }

  @override
  String get googleSignOutFailed =>
      'Abmeldung fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get connecting => 'Verbindung wird hergestellt...';

  @override
  String get syncYourProfileHint =>
      'Melde dich mit Google an, um dein Profil zu synchronisieren';

  @override
  String get logoutQuestion => 'Abmelden?';

  @override
  String get logoutPrompt => 'Du musst dich danach erneut anmelden.';

  @override
  String get logout => 'Abmelden';

  @override
  String get joinDateUnavailable => 'Beitrittsdatum nicht verfügbar';

  @override
  String joinedOn(Object date) {
    return 'Beigetreten am $date';
  }

  @override
  String get firebaseConfigHint =>
      'Firebase ist noch nicht konfiguriert. Füge google-services.json zu android/app hinzu.';

  @override
  String get accountStatus => 'Kontostatus';

  @override
  String get version => 'Version';

  @override
  String get goalsAndStreak => 'Ziele & Serie';

  @override
  String get rateFeynmanAi => 'Feynman AI mit 5 Sternen bewerten';

  @override
  String get shareFeynmanAi => 'Feynman AI teilen';

  @override
  String get getHelp => 'Hilfe erhalten';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get termsOfService => 'Nutzungsbedingungen';

  @override
  String get superDangerZone => 'Super-Gefahrenzone';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get searchNotesHint =>
      'Notizen, Zusammenfassungen oder Quellen suchen...';

  @override
  String deletedNoteSnackbar(Object title) {
    return '\"$title\" gelöscht';
  }

  @override
  String get noMatchesFound => 'Keine Treffer gefunden';

  @override
  String get noNotesYet => 'Noch keine Notizen';

  @override
  String differentKeywordForQuery(Object query) {
    return 'Versuche ein anderes Stichwort für \"$query\".';
  }

  @override
  String get createNotesFromPlusHint =>
      'Erstelle Notizen über die + Schaltfläche, damit sie hier erscheinen.';

  @override
  String get note => 'Notiz';

  @override
  String get backToLibrary => 'Zurück zur Bibliothek';

  @override
  String get notePreviewPlaceholder =>
      'Hier siehst du die Vorschau deiner Notiz. Als Nächstes kannst du diesen Bildschirm mit deinem generierten Inhaltsmodell verbinden.';

  @override
  String get progressTitle => 'Fortschritt';

  @override
  String get last7Days => 'Letzte 7 Tage';

  @override
  String get streakLabel => 'Serie';

  @override
  String get studyTimeLabel => 'Lernzeit';

  @override
  String get notesCreatedLabel => 'Erstellte Notizen';

  @override
  String get avgQuizScoreLabel => 'Ø Quiz-Punktzahl';

  @override
  String get metricTime => 'Zeit';

  @override
  String get metricNotes => 'Notizen';

  @override
  String get metricQuizzes => 'Quizze';

  @override
  String get metricFlashcards => 'Lernkarten';

  @override
  String get metricStudyTimeLegend => 'Lernzeit';

  @override
  String get metricNotesLegend => 'Erstellte Notizen';

  @override
  String get metricQuizzesLegend => 'Abgeschlossene Quizze';

  @override
  String get metricFlashcardsLegend => 'Wiederholte Lernkarten';

  @override
  String totalMetric(Object total, Object unit) {
    return 'Gesamt: $total $unit';
  }

  @override
  String get weeklyActivity => 'Wöchentliche Aktivität';

  @override
  String get less => 'Weniger';

  @override
  String get more => 'Mehr';

  @override
  String get topics => 'Themen';

  @override
  String get topicsEmpty =>
      'Die wichtigsten Themen erscheinen, nachdem du Notizen erstellt und einige Wiederholungen abgeschlossen hast.';

  @override
  String get todaysReview => 'Heutige Wiederholung';

  @override
  String get allCaughtUpToday => 'Für heute ist alles erledigt. Gute Arbeit!';

  @override
  String get insights => 'Einblicke';

  @override
  String get insightsEmpty =>
      'Einblicke werden aktualisiert, sobald du Notizen erstellst, Quizze machst und Karten wiederholst.';

  @override
  String get dayStreak => 'Tage Serie';

  @override
  String get openStreakDetails => 'Seriendetails öffnen';

  @override
  String get quickAddMinutes => 'Schnell Minuten hinzufügen';

  @override
  String get todaySection => 'Heute';

  @override
  String get weeklyGoal => 'Wochenziel';

  @override
  String get activeDays => 'Aktive Tage';

  @override
  String get weeklyTarget => 'Wöchentliches Ziel';

  @override
  String get weeklyGoalCompletedMessage =>
      'Wochenziel abgeschlossen. Sammle weiter aktive Tage.';

  @override
  String weeklyGoalRemainingDaysMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Tage, um dein Ziel zu erreichen.',
      one: '# Tag, um dein Ziel zu erreichen.',
    );
    return 'Lerne diese Woche noch $_temp0';
  }

  @override
  String get goalSettings => 'Zieleinstellungen';

  @override
  String get dailyGoal => 'Tagesziel';

  @override
  String get weeklyGoalSetting => 'Wochenziel';

  @override
  String get saveGoals => 'Ziele speichern';

  @override
  String get badges => 'Abzeichen';

  @override
  String get reminder => 'Erinnerung';

  @override
  String reminderTime(Object time) {
    return 'Erinnerungszeit: $time';
  }

  @override
  String get keepYourStreakAlive =>
      'Erreiche dein heutiges Ziel, um deine Serie am Leben zu halten.';

  @override
  String get startStudySession => 'Lernsitzung starten';

  @override
  String get addMinutes => 'Minuten hinzufügen';

  @override
  String get bestStreak => 'Beste Serie';

  @override
  String get focusSession => 'Fokussitzung';

  @override
  String get stopAndSave => 'Stoppen & speichern';

  @override
  String streakExtendedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Stunden',
      one: '# Stunde',
    );
    return 'Du hast deine Serie verlängert, obwohl im Tag noch $_temp0 übrig waren. Gute Arbeit!';
  }

  @override
  String streakExtendedHoursCompact(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Stunden',
      one: '# Stunde',
    );
    return '$_temp0 heute übrig.';
  }

  @override
  String streakStudyMoreMinutes(int count) {
    return 'Lerne heute noch $count Min., um deine Serie zu halten.';
  }

  @override
  String streakStudyMoreMinutesCompact(int count) {
    return 'Noch $count Min., damit sie weiterläuft.';
  }

  @override
  String streakProtectMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Tagen',
      one: '# Tag',
    );
    return 'Starte heute, um deine Serie von $_temp0 zu schützen.';
  }

  @override
  String get streakStartNewMessage =>
      'Erreiche heute dein Ziel, um eine neue Serie zu beginnen.';

  @override
  String todayMinutesGoal(int today, int goal) {
    return '$today / $goal min';
  }

  @override
  String dailyProgressToday(int today, int goal) {
    return '$today / $goal Min. heute';
  }

  @override
  String get restoringPurchases => 'Käufe werden wiederhergestellt';

  @override
  String get processingPurchase => 'Kauf wird verarbeitet';

  @override
  String get loadingOffers => 'Angebote werden geladen';

  @override
  String get premiumActiveLabel => 'Premium aktiv';

  @override
  String get previewPremium => 'Premium-Vorschau';

  @override
  String get startPremium => 'Premium starten';

  @override
  String selectedOfferPreference(Object label) {
    return 'Ausgewählte Angebotspräferenz: $label';
  }

  @override
  String billingIntegrationStatus(Object label) {
    return 'Abrechnungsintegration: $label';
  }

  @override
  String get subscriptionStatusTitle => 'Abonnementstatus';

  @override
  String activeProductLabel(Object id) {
    return 'Aktives Produkt: $id';
  }

  @override
  String paywallIssueLabel(Object issue) {
    return 'Paywall-Problem: $issue';
  }

  @override
  String get billingPreviewModeMessage =>
      'Der Adapty-Vorschaumodus ist aktiv. Füge ADAPTY_PUBLIC_SDK_KEY hinzu, um diesen Bildschirm auf echte Store-Käufe umzustellen.';

  @override
  String get billingLoadingMessage =>
      'Adapty ist verbunden. Store-Produkte werden für diese Platzierung geladen.';

  @override
  String get billingErrorMessage =>
      'Adapty ist verbunden, aber die Paywall-Platzierung konnte nicht geladen werden. Nutze diesen Bildschirm weiter im Vorschaumodus, bis die Dashboard-Konfiguration korrigiert ist.';

  @override
  String get billingReadyMessage =>
      'Adapty ist verbunden. Preise, Kaufablauf und Wiederherstellung verwenden jetzt Store-Produkte aus der aktuellen Platzierung.';

  @override
  String get weeklyPlanTitle => 'Wöchentlich';

  @override
  String get weeklyPlanSubtitle => 'Flexibler Zugang für aktive Prüfungsphasen';

  @override
  String get yearlyPlanTitle => 'Jährlich';

  @override
  String get yearlyPlanSubtitle =>
      'Bestes Preis-Leistungs-Verhältnis für tägliches Lernen';

  @override
  String get monthlyPlanTitle => 'Monatlich';

  @override
  String get monthlyPlanSubtitle => 'Ausgewogene Option für kürzere Lernphasen';

  @override
  String get previewOnly => 'Nur Vorschau';

  @override
  String get bestOffer => 'BESTES ANGEBOT';

  @override
  String get popular => 'BELIEBT';

  @override
  String get purchasesRestored => 'Käufe erfolgreich wiederhergestellt.';

  @override
  String get noActivePurchasesToRestore =>
      'Es wurden keine aktiven Käufe zur Wiederherstellung gefunden.';

  @override
  String get purchaseCancelled => 'Der Kauf wurde abgebrochen.';

  @override
  String get purchasePending => 'Der Kauf wartet auf Bestätigung.';

  @override
  String get premiumAccessUpdated =>
      'Der Premium-Zugang wurde erfolgreich aktualisiert.';

  @override
  String purchaseFailed(Object error) {
    return 'Kauf fehlgeschlagen: $error';
  }

  @override
  String restoreFailed(Object error) {
    return 'Wiederherstellung fehlgeschlagen: $error';
  }

  @override
  String get adaptyNotConfigured => 'Adapty nicht konfiguriert';

  @override
  String get adaptyConnectedPaywallUnavailable =>
      'Adapty verbunden, Paywall nicht verfügbar';

  @override
  String get syncingStoreProducts => 'Store-Produkte werden synchronisiert';

  @override
  String get adaptyConnected => 'Adapty verbunden';

  @override
  String get adaptyConnectedNoProducts =>
      'Adapty verbunden, keine Produkte geladen';

  @override
  String get pricingNotOpenedYet =>
      'Die Preisansicht wurde noch nicht geöffnet';

  @override
  String lastCheckoutVisitLabel(Object value) {
    return 'Letzter Checkout-Besuch: $value';
  }

  @override
  String get noRestoreRequestYet =>
      'Noch keine Wiederherstellungsanfrage gesendet';

  @override
  String lastRestoreRequestLabel(Object value) {
    return 'Letzte Wiederherstellungsanfrage: $value';
  }

  @override
  String get noPremiumEntitlement => 'Kein aktiver Premium-Anspruch';

  @override
  String premiumActiveUntilLabel(Object date) {
    return 'Premium aktiv bis $date';
  }

  @override
  String get premiumActiveSummary =>
      'Premium ist aktiv. Alle Generierungsmodi sind freigeschaltet.';

  @override
  String freePlanGenerationSummary(int limit) {
    return 'Der kostenlose Plan enthält $limit Text-/Bild-Generierungen pro Tag. Audio-, YouTube- und PDF-Generierung erfordern Premium.';
  }

  @override
  String get unlimitedGenerationAvailable =>
      'Für dieses Konto ist unbegrenzte Notizgenerierung verfügbar.';

  @override
  String generationPremiumTitle(Object label) {
    return '$label ist Premium';
  }

  @override
  String generationPremiumMessage(Object label) {
    return '$label ist in Premium verfügbar. Upgrade, um PDF-, YouTube- und Audio-Notizgenerierung freizuschalten.';
  }

  @override
  String get dailyFreeLimitReachedTitle => 'Tägliches Gratislimit erreicht';

  @override
  String get dailyFreeLimitReachedMessage =>
      'Der kostenlose Plan enthält 2 tägliche Text-/Bild-Notizgenerierungen. Upgrade, um ohne Limits fortzufahren.';

  @override
  String get generationAvailableTitle => 'Generierung verfügbar';

  @override
  String generationAvailableMessage(int count) {
    return 'Im kostenlosen Plan verbleiben heute noch $count Text-/Bild-Generierungen.';
  }

  @override
  String freePlanSummaryLabel(int remaining, int limit) {
    return 'Kostenloser Plan: Heute noch $remaining von $limit Text-/Bild-Generierungen übrig.';
  }

  @override
  String get createSheetTitle => 'Notiz/Spiel/Lernen erstellen';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get recordAudio => 'Audio aufnehmen';

  @override
  String get recordAudioSubtitle =>
      'Erstelle eine Notiz aus einer beliebigen Audioaufnahme';

  @override
  String get uploadAudio => 'Audio hochladen';

  @override
  String get uploadAudioSubtitle =>
      'Lade eine Audiodatei hoch, um ein Thema zu generieren';

  @override
  String get captureTextOrImage => 'Text oder Bild erfassen';

  @override
  String get captureTextOrImageSubtitle =>
      'Erfasse beliebige Inhalte, um ein Thema zu generieren';

  @override
  String get youtubeVideo => 'YouTube-Video';

  @override
  String get youtubeSubtitle =>
      'Gib einen YouTube-Videolink ein, um ein Thema zu generieren';

  @override
  String get pdfBookOrDocument => 'PDF-Buch oder Dokument';

  @override
  String get pdfSubtitle =>
      'Lade ein PDF-Dokument hoch, um ein Thema zu generieren';

  @override
  String get customText => 'Benutzerdefinierter Text';

  @override
  String get customTextSubtitle =>
      'Gib benutzerdefinierten Text ein, um ein Thema zu generieren';

  @override
  String get topicGenerateLanguage => 'Sprache für die Themengenerierung';

  @override
  String get autoDetectLanguage => 'Automatisch erkennen';

  @override
  String get generateTopic => 'Thema generieren';

  @override
  String get generating => 'Wird generiert...';

  @override
  String get generatingNotes => 'Notizen werden generiert...';

  @override
  String get generatedTopic => 'Generiertes Thema';

  @override
  String get keyPoints => 'Wichtige Punkte';

  @override
  String get sourceMetadata => 'Quellmetadaten';

  @override
  String get sourceReferences => 'Quellreferenzen';

  @override
  String get clipboardEmpty => 'Die Zwischenablage ist leer';

  @override
  String get pasteText => 'Text einfügen';

  @override
  String get enterYourText => 'Gib deinen Text ein';

  @override
  String get typeOrPasteTextHere => 'Tippe oder füge hier deinen Text ein...';

  @override
  String atLeastCharactersError(int min, int current) {
    return 'Bitte gib mindestens $min Zeichen ein ($current/$min)';
  }

  @override
  String get pressToUploadPdf => 'Tippen, um PDF hochzuladen';

  @override
  String get supportedPdfFormats =>
      '(Unterstützte Formate: pdf, max. Größe 30 MB)';

  @override
  String get changeFile => 'Datei ändern';

  @override
  String get validPdfFileError => 'Bitte wähle eine gültige PDF-Datei aus';

  @override
  String get pdfTooLargeError => 'Die PDF muss 30 MB oder kleiner sein';

  @override
  String get pressToUploadAudio => 'Tippen, um Audio hochzuladen';

  @override
  String get uploading => 'Wird hochgeladen...';

  @override
  String get supportedAudioFormats =>
      '(Unterstützte Formate: mp3, wav, m4a, ogg, flac)';

  @override
  String get audioUploaded => 'Audio hochgeladen';

  @override
  String get preview => 'Vorschau';

  @override
  String durationLabel(Object value) {
    return 'Dauer: $value';
  }

  @override
  String get transcriptionTitle => 'Transkription';

  @override
  String get uploadAudioStatusIdle =>
      'Lade eine Audiodatei hoch, um sie in Notizen zu transkribieren.';

  @override
  String get audioSelectedReady =>
      'Audiodatei ausgewählt. Bereit zur Transkription.';

  @override
  String get widgetTestAudioSelected => 'Widget-Test-Audio ausgewählt.';

  @override
  String get audioUploadFailed =>
      'Audio-Upload fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get downloadingSpeechModel =>
      'On-Device-Sprachmodell wird heruntergeladen...';

  @override
  String get transcribingAudioOnDevice =>
      'Audio wird auf diesem Gerät transkribiert...';

  @override
  String get transcriptionReady => 'Transkription bereit.';

  @override
  String get transcribingAudio => 'Audio wird transkribiert...';

  @override
  String get generateFromYoutube => 'Von YouTube generieren';

  @override
  String get youtubeDescription =>
      'Füge die URL einer Vorlesung, eines Tutorials oder eines kurzen Videos ein und erstelle eine notizfertige Zusammenfassung.';

  @override
  String get enterYoutubeUrl => 'YouTube-URL eingeben';

  @override
  String get pasteLink => 'Link einfügen';

  @override
  String get openYoutubeApp => 'YouTube-App öffnen';

  @override
  String get validYoutubeUrlError => 'Bitte gib eine gültige YouTube-URL ein';

  @override
  String get transcriptUnavailableForVideo =>
      'Für dieses Video ist kein Transkript verfügbar.';

  @override
  String get videoAnalysisFailed =>
      'Videoanalyse fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get analyzingVideo => 'Video wird analysiert...';

  @override
  String get relativeJustNow => 'gerade eben';

  @override
  String relativeMinutesAgo(int count) {
    return 'vor $count Min.';
  }

  @override
  String relativeHoursAgo(int count) {
    return 'vor $count Std.';
  }

  @override
  String get relativeOneDayAgo => 'vor 1 Tag';

  @override
  String relativeDaysAgo(int count) {
    return 'vor $count Tagen';
  }

  @override
  String lastUpdated(Object date) {
    return 'Zuletzt aktualisiert: $date';
  }

  @override
  String get daysShortUnit => 'T';

  @override
  String get minutesShortUnit => 'Min.';

  @override
  String get notesUnit => 'Notizen';

  @override
  String get quizzesUnit => 'Quizze';

  @override
  String get cardsUnit => 'Karten';

  @override
  String dayCountLabel(int count) {
    return '$count Tage';
  }

  @override
  String minuteCountLabel(int count) {
    return '$count Min.';
  }

  @override
  String characterCount(int count) {
    return '$count Zeichen';
  }

  @override
  String get notNow => 'Jetzt nicht';

  @override
  String get viewPremium => 'Premium ansehen';

  @override
  String get recordTapMicToStart =>
      'Tippe auf das Mikrofon, um die Aufnahme zu starten';

  @override
  String get speechRecognitionUnavailableDevice =>
      'Die Spracherkennung ist auf diesem Gerät nicht verfügbar.';

  @override
  String get microphoneAccessInitFailed =>
      'Der Mikrofonzugriff konnte nicht initialisiert werden.';

  @override
  String get speechRecognitionUnavailable =>
      'Die Spracherkennung ist nicht verfügbar.';

  @override
  String get listening => 'Hört zu...';

  @override
  String get transcriptReadyToGenerate => 'Transkript bereit zur Generierung.';

  @override
  String get couldNotStartSpeechRecognition =>
      'Die Spracherkennung konnte nicht gestartet werden.';

  @override
  String get recording => 'Aufnahme läuft...';

  @override
  String get recordingStoppedNoSpeech =>
      'Aufnahme gestoppt. Noch keine Sprache erkannt.';

  @override
  String get recordSpeechFirst =>
      'Nimm zuerst etwas Sprache auf, damit wir sie transkribieren können.';

  @override
  String get noteGenerationFailed =>
      'Die Notizgenerierung ist fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get liveTranscriptPlaceholder =>
      'Das Live-Transkript erscheint hier, während du sprichst.';

  @override
  String get generateNote => 'Notiz generieren';

  @override
  String get widgetTestFallbackImageCaptured =>
      'Fallback-Bild für Widget-Test aufgenommen.';

  @override
  String get widgetTestImageCaptured => 'Widget-Testbild aufgenommen';

  @override
  String get imageCapturedNoOcr =>
      'Bild aufgenommen. OCR konnte noch keinen Text erkennen.';

  @override
  String get imageCapturedExtracted =>
      'Bild aufgenommen und Text erfolgreich extrahiert.';

  @override
  String get noTextDetectedManualEntry =>
      'Kein Text erkannt. Du kannst Text manuell eingeben oder einfügen.';

  @override
  String get textExtractedFromImage => 'Text aus dem Bild extrahiert.';

  @override
  String get imageCaptureFailed =>
      'Bildaufnahme oder OCR fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get sampleTextPasted => 'Beispieltext eingefügt';

  @override
  String get captureOrEnterTextFirst =>
      'Erfasse zuerst ein Bild oder gib Text ein';

  @override
  String get scanning => 'Wird gescannt...';

  @override
  String get captureImage => 'Bild aufnehmen';

  @override
  String get capturedImage => 'Aufgenommenes Bild';

  @override
  String get pasteOrTypeTextHere => 'Text hier einfügen oder eingeben...';

  @override
  String get pdfSelected => 'PDF ausgewählt';

  @override
  String get choosePdfFirst => 'Bitte wähle zuerst ein PDF aus';

  @override
  String get choosePdf => 'PDF auswählen';

  @override
  String get noPdfSelected => 'Kein PDF ausgewählt';

  @override
  String estimatedPages(int count) {
    return 'Geschätzte Seiten: $count';
  }

  @override
  String get masteryLockedIn => 'Gefestigt';

  @override
  String get masteryOnTrack => 'Im Plan';

  @override
  String get masteryInProgress => 'In Arbeit';

  @override
  String get masteryNeedsFocus => 'Braucht Fokus';

  @override
  String topicOverdueCardsSlowingRetention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Karten verlangsamen',
      one: 'Karte verlangsamt',
    );
    return '$count überfällige $_temp0 die Behaltensleistung.';
  }

  @override
  String topicMomentumUp(int points) {
    return 'Die Dynamik ist in der letzten Woche um $points Punkte gestiegen.';
  }

  @override
  String topicMasterySlipped(int points) {
    return 'Die Beherrschung ist diese Woche um $points Punkte gesunken.';
  }

  @override
  String topicCardsDueTodayKeepStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Karten sind',
      one: 'Karte ist',
    );
    return '$count $_temp0 heute fällig. Halte die Serie am Laufen.';
  }

  @override
  String topicQuizAndRecall(int quiz, int recall) {
    return 'Quiz-Durchschnitt $quiz% und Erinnerungsquote $recall%.';
  }

  @override
  String topicQuizAverageRecent(int score) {
    return 'Quiz-Durchschnitt $score% über die letzten Versuche.';
  }

  @override
  String topicRecallRateMastery(int recall, int mastery) {
    return 'Erinnerungsquote $recall% bei $mastery% Beherrschung.';
  }

  @override
  String get topicNewBuildFirstReview =>
      'Neues Thema. Baue den ersten Wiederholungszyklus auf.';

  @override
  String get insightStartHere => 'Hier starten';

  @override
  String get insightCreateFirstNote => 'Erstelle deine erste Notiz';

  @override
  String get insightUnlockAfterFirstSession =>
      'Einblicke werden nach der ersten Lernsitzung freigeschaltet.';

  @override
  String get insightBestDay => 'Bester Tag';

  @override
  String get insightPeakTime => 'Spitzenzeit';

  @override
  String get insightStrongestTopic => 'Stärkstes Thema';

  @override
  String get insightFocusNext => 'Als Nächstes fokussieren';

  @override
  String insightBestDayAverage(int minutes, Object day) {
    return 'Im Schnitt $minutes Min., wenn du am $day lernst.';
  }

  @override
  String insightBestDayConsistent(Object day) {
    return 'Am $day bist du am konstantesten.';
  }

  @override
  String insightPeakTimeMinutes(int minutes) {
    return '$minutes Min. in deinem stärksten Zeitfenster erfasst.';
  }

  @override
  String get insightPeakTimeActions =>
      'Die meisten deiner Lernaktionen finden in diesem Zeitfenster statt.';

  @override
  String insightStrongestTopicNoOverdue(int mastery) {
    return '$mastery% Beherrschung ohne überfällige Karten.';
  }

  @override
  String insightStrongestTopicWithOverdue(int mastery, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'überfällige Karten',
      one: 'überfällige Karte',
    );
    return '$mastery% Beherrschung, aber noch $count $_temp0.';
  }

  @override
  String get insightStayConsistent => 'Bleib konstant';

  @override
  String get insightNoUrgentReviewPressure =>
      'Im Moment besteht kein akuter Wiederholungsdruck.';

  @override
  String insightFocusOverdueBlocking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Karten blockieren',
      one: 'Karte blockiert',
    );
    return '$count überfällige $_temp0 die Behaltensleistung.';
  }

  @override
  String insightFocusDueAndMastery(int count, int mastery) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Karten sind',
      one: 'Karte ist',
    );
    return '$count $_temp0 fällig und die Beherrschung liegt bei $mastery%.';
  }

  @override
  String get timeWindowMorning => 'Morgen';

  @override
  String get timeWindowAfternoon => 'Nachmittag';

  @override
  String get timeWindowEvening => 'Abend';

  @override
  String get timeWindowLateNight => 'Späte Nacht';

  @override
  String get badgeUnlocked => 'Freigeschaltet';

  @override
  String badgeDaysToUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$count $_temp0 bis zur Freischaltung';
  }

  @override
  String badgeWeeksToUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wochen',
      one: 'Woche',
    );
    return '$count $_temp0 bis zur Freischaltung';
  }

  @override
  String get badgeTitleStreak3 => '3-Tage-Flamme';

  @override
  String get badgeRuleStreak3 => 'Erreiche eine 3-Tage-Serie';

  @override
  String get badgeTitleStreak7 => '7-Tage-Flamme';

  @override
  String get badgeRuleStreak7 => 'Erreiche eine 7-Tage-Serie';

  @override
  String get badgeTitleStreak14 => '14-Tage-Flamme';

  @override
  String get badgeRuleStreak14 => 'Erreiche eine 14-Tage-Serie';

  @override
  String get badgeTitleStreak30 => '30-Tage-Flamme';

  @override
  String get badgeRuleStreak30 => 'Erreiche eine 30-Tage-Serie';

  @override
  String get badgeTitleStreak60 => '60-Tage-Flamme';

  @override
  String get badgeRuleStreak60 => 'Erreiche eine 60-Tage-Serie';

  @override
  String get badgeTitleStreak100 => '100-Tage-Flamme';

  @override
  String get badgeRuleStreak100 => 'Erreiche eine 100-Tage-Serie';

  @override
  String get badgeTitleWeekly1 => 'Wochensieger';

  @override
  String get badgeRuleWeekly1 => 'Erreiche dein Wochenziel einmal';

  @override
  String get badgeTitleWeekly4 => 'Monatsdynamik';

  @override
  String get badgeRuleWeekly4 => 'Erreiche dein Wochenziel 4 Wochen lang';

  @override
  String get badgeTitleDaily7 => 'Täglich 7';

  @override
  String get badgeRuleDaily7 => 'Erreiche das Tagesziel 7 Mal';

  @override
  String get badgeTitleDaily30 => 'Täglich 30';

  @override
  String get badgeRuleDaily30 => 'Erreiche das Tagesziel 30 Mal';

  @override
  String get storeProductManagedByAdapty =>
      'Store-Produkt wird durch die Adapty-Platzierung verwaltet';

  @override
  String get adaptyConfigurePurchasesMessage =>
      'Adapty ist nicht konfiguriert. Übergib ADAPTY_PUBLIC_SDK_KEY, um Käufe zu aktivieren.';

  @override
  String get offerUnavailableMessage =>
      'Dieses Angebot ist in Adapty für die aktuelle App nicht verfügbar.';

  @override
  String get adaptyConfigureRestoreMessage =>
      'Adapty ist nicht konfiguriert. Übergib ADAPTY_PUBLIC_SDK_KEY, um Wiederherstellung zu aktivieren.';

  @override
  String get oneTimePurchase => 'Einmalkauf';

  @override
  String renewsEvery(Object period) {
    return 'Verlängert sich alle $period';
  }

  @override
  String freeTrialLabel(Object periods, Object period) {
    return 'Kostenlose Testphase: $periods $period';
  }

  @override
  String get freeTrialAvailable => 'Kostenlose Testphase verfügbar';

  @override
  String introOfferFrom(Object price) {
    return 'Einführungsangebot ab $price';
  }

  @override
  String get introOfferAvailable => 'Einführungsangebot verfügbar';

  @override
  String get specialOfferAvailable => 'Sonderangebot verfügbar';

  @override
  String get periodDay => 'Tag';

  @override
  String get periodWeek => 'Woche';

  @override
  String get periodMonth => 'Monat';

  @override
  String get periodYear => 'Jahr';

  @override
  String get periodOther => 'Zeitraum';

  @override
  String get currentPlan => 'Aktueller Plan';

  @override
  String get billingStatus => 'Abrechnungsstatus';

  @override
  String get selectedOffer => 'Ausgewähltes Angebot';

  @override
  String get checkout => 'Checkout';

  @override
  String get storeSync => 'Store-Synchronisierung';

  @override
  String get product => 'Produkt';

  @override
  String get profileId => 'Profil-ID';

  @override
  String get customerId => 'Kunden-ID';

  @override
  String get currentProductValue => 'Aktueller Produktwert';

  @override
  String get accountBenefitGeneration =>
      'Erstelle Notizen aus Text-, PDF-, Bild-, Audio- und YouTube-Quellen';

  @override
  String get accountBenefitReview =>
      'Wiederhole mit Lernkarten, Quizzen und einer Warteschlange für verteilte Wiederholung';

  @override
  String get accountBenefitProgress =>
      'Verfolge Lernaktivität, Serien und Themenfortschritt';

  @override
  String get accountBenefitOrganize =>
      'Organisiere Notizen in Ordnern und bearbeite sie später';

  @override
  String get openPremiumPlans => 'Premium-Pläne öffnen';

  @override
  String get restorePurchasesCta => 'Käufe wiederherstellen';

  @override
  String get faqCreateNoteQuestion => 'Wie erstelle ich eine neue Notiz?';

  @override
  String get faqCreateNoteAnswer =>
      'Nutze die + Schaltfläche im unteren Dock und wähle Notizen erstellen.';

  @override
  String get faqRestoreQuestion => 'Wie kann ich Käufe wiederherstellen?';

  @override
  String get faqRestoreAnswer =>
      'Öffne den Kontostatus und tippe auf Käufe wiederherstellen, um deinen Plan zu synchronisieren.';

  @override
  String get faqChangeLanguageQuestion => 'Kann ich die App-Sprache ändern?';

  @override
  String get faqChangeLanguageAnswer =>
      'Ja. Gehe zu Profil > Einstellungen > Sprache ändern und speichere.';

  @override
  String get faqContactSupportQuestion => 'Wie kontaktiere ich den Support?';

  @override
  String get faqContactSupportAnswer =>
      'Nutze die Karte Support kontaktieren unten, um uns eine E-Mail zu senden.';

  @override
  String get contactSupport => 'Support kontaktieren';

  @override
  String get sendEmail => 'E-Mail senden';

  @override
  String get reportBug => 'Fehler melden';

  @override
  String get bugDescriptionHint => 'Beschreibe, was passiert ist...';

  @override
  String get bugReportDraftOpened => 'Entwurf für Fehlerbericht geöffnet';

  @override
  String get submit => 'Senden';

  @override
  String get shareAppDescription =>
      'Lerne schneller mit Notizen, Quizzen und KI-gestützten Lernwerkzeugen.';

  @override
  String get linkCopied => 'Link kopiert';

  @override
  String get copyLink => 'Link kopieren';

  @override
  String get share => 'Teilen';

  @override
  String get rateExperienceQuestion => 'Wie war deine Erfahrung?';

  @override
  String get rateExperienceHelper =>
      'Deine Bewertung hilft uns, besser zu werden und mehr Lernende zu erreichen.';

  @override
  String get tapToRate => 'Zum Bewerten tippen';

  @override
  String ratingSelected(int rating) {
    return '$rating / 5 ausgewählt';
  }

  @override
  String get rateOnStore => 'Im Store bewerten';

  @override
  String get sendFeedback => 'Feedback senden';

  @override
  String feedbackSubject(Object rating) {
    return 'Feynman AI Feedback ($rating)';
  }

  @override
  String get feedbackBody => 'Ich möchte Feedback zu Feynman AI teilen.';

  @override
  String get cannotBeUndone => 'Dies kann nicht rückgängig gemacht werden';

  @override
  String get deleteAccountWarning =>
      'Deine Notizen, Fortschritte und Kontodaten werden dauerhaft entfernt.';

  @override
  String get delete => 'Löschen';

  @override
  String get deletionRequestDraftOpened =>
      'E-Mail-Entwurf für Löschanfrage geöffnet';

  @override
  String get dangerZone => 'Gefahrenzone';

  @override
  String get deletingRemovesTitle =>
      'Wenn du dein Konto löschst, werden dauerhaft entfernt:';

  @override
  String get dangerItemNotes => 'Alle Notizen und erstellten Inhalte';

  @override
  String get dangerItemProgress => 'Lernverlauf und Fortschritt';

  @override
  String get dangerItemSubscription => 'Abonnement- und Profileinstellungen';

  @override
  String get typeDeleteToContinue => 'Gib DELETE ein, um fortzufahren';

  @override
  String get appVersion => 'App-Version';

  @override
  String get buildNumber => 'Build-Nummer';

  @override
  String get releaseChannel => 'Release-Kanal';

  @override
  String get stable => 'Stabil';

  @override
  String get changelogPreview => 'Vorschau der Änderungen';

  @override
  String get changelogLineOne => 'Neue Erfahrung für Profileinstellungen';

  @override
  String get changelogLineTwo => 'Verbesserte Paywall-Übergänge';

  @override
  String get changelogLineThree =>
      'Leistungsverbesserungen und visuelle Optimierungen';

  @override
  String get noUpdatesAvailable => 'Keine Updates verfügbar';

  @override
  String get checkForUpdates => 'Nach Updates suchen';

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
      'Wische nach links oder rechts, um zu wechseln. Nutze Anzeigen, um die Antwort zu pr?fen.';

  @override
  String get studyPrevious => 'Zur?ck';

  @override
  String get studyNext => 'Weiter';

  @override
  String get studyShowAnswer => 'Antwort anzeigen';

  @override
  String get studyHideAnswer => 'Antwort ausblenden';

  @override
  String get studyPromptLabel => 'Frage';

  @override
  String get studyAnswerLabel => 'Antwort';

  @override
  String get studyHintLabel => 'Hinweis';

  @override
  String get studySourceSnippetLabel => 'Quellausschnitt';

  @override
  String get studyThinkFirst => 'Erst nachdenken';

  @override
  String get studyRecallComplete => 'Abruf abgeschlossen';

  @override
  String get flashcardsLoadErrorTitle =>
      'Lernkarten konnten nicht geladen werden';

  @override
  String get flashcardsEmptyTitle => 'Noch keine Lernkarten';

  @override
  String get flashcardsEmptyMessage =>
      'Erstelle oder erweitere zuerst eine Notiz und komm dann zur?ck, um sie mit Lernkarten zu wiederholen.';

  @override
  String studyCardProgress(int current, int total) {
    return 'Karte $current / $total';
  }

  @override
  String studyQuestionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Fragen',
      one: '# Frage',
    );
    return '$_temp0';
  }

  @override
  String studyCorrectCount(int count) {
    return '$count richtig';
  }

  @override
  String get quizLoadErrorTitle => 'Quiz konnte nicht geladen werden';

  @override
  String get quizEmptyTitle => 'Noch keine Quizfragen';

  @override
  String get quizEmptyMessage =>
      'Erstelle oder erweitere zuerst eine Notiz und komm dann zur?ck, um sie als Quiz zu wiederholen.';

  @override
  String get studyCurrentStatus => 'Aktuell';

  @override
  String get studyCompletedStatus => 'Abgeschlossen';

  @override
  String get studyUpNextStatus => 'Als N?chstes';

  @override
  String get studyCorrectStatus => 'Richtig';

  @override
  String get studyReviewStatus => 'Wiederholen';

  @override
  String get studyContinue => 'Weiter';

  @override
  String get studyFinish => 'Fertig';

  @override
  String studyQuestionNumber(int number) {
    return 'Frage $number';
  }

  @override
  String studyQuestionProgress(int current, int total) {
    return 'Frage $current von $total';
  }

  @override
  String quizHeroSubtitle(int total, int correct) {
    return '$total Fragen bereit, bisher $correct richtig.';
  }

  @override
  String quizCompletionSummary(int percentage, Object title) {
    return '$percentage% richtig bei $title';
  }

  @override
  String get quizCompletionFootnote =>
      'Diese Punktzahl basiert auf lokal erzeugten Quizfragen aus deiner gespeicherten Notiz.';
}
