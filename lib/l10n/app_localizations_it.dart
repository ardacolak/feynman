// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get back => 'Indietro';

  @override
  String get cancel => 'Annulla';

  @override
  String get close => 'Chiudi';

  @override
  String get restore => 'Ripristina';

  @override
  String get undo => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get start => 'Inizia';

  @override
  String get pause => 'Pausa';

  @override
  String get review => 'Ripassa';

  @override
  String get today => 'Oggi';

  @override
  String get overdue => 'In ritardo';

  @override
  String get free => 'Gratis';

  @override
  String get premium => 'Premium';

  @override
  String get connected => 'Connesso';

  @override
  String get englishOnlyNotice =>
      'Questo testo legale è attualmente disponibile solo in inglese.';

  @override
  String get openInBrowser => 'Apri nel browser';

  @override
  String hiName(Object name) {
    return 'Ciao, $name!';
  }

  @override
  String get guestUser => 'Utente ospite';

  @override
  String get backToSchool => 'Ritorno a scuola';

  @override
  String get sale50Off => 'Sconto 50%';

  @override
  String get getNow => 'Ottieni ora';

  @override
  String get startLearning => 'Inizia\na imparare';

  @override
  String get createNotes => 'Crea note';

  @override
  String get createNotesDescription =>
      'Crea note, quiz, flashcard e altro per aiutarti a imparare più velocemente.';

  @override
  String get createQuiz => 'Crea quiz';

  @override
  String get createQuizStarted => 'Creazione del quiz avviata';

  @override
  String get backToHome => 'Torna alla home';

  @override
  String get myLibrary => 'La mia libreria';

  @override
  String get allNotes => 'Tutte le note';

  @override
  String get settings => 'Impostazioni';

  @override
  String get changeLanguage => 'Cambia lingua';

  @override
  String get changeLanguageHelper => 'Cambia la lingua usata nell\'app';

  @override
  String get homeTab => 'Home';

  @override
  String get libraryTab => 'Libreria';

  @override
  String get progressTab => 'Progressi';

  @override
  String get profileTab => 'Profilo';

  @override
  String get welcomeTo => 'Benvenuto in';

  @override
  String get appTaglineTitle => '\"La tecnica di Feynman\"';

  @override
  String get appTaglineSubtitle => '\"Spiega tutto come se avessi 5 anni\"';

  @override
  String get signInWithGoogle => 'Accedi con Google';

  @override
  String get skipForNow => 'Salta per ora';

  @override
  String get accountSecure => 'Il tuo account è al sicuro';

  @override
  String get byContinuingAgree => 'Continuando, accetti la nostra';

  @override
  String get andWord => 'e';

  @override
  String get googleSignInCancelled =>
      'L\'accesso con Google è stato annullato.';

  @override
  String googleSignInFailed(Object error) {
    return 'Accesso con Google non riuscito: $error';
  }

  @override
  String get googleSignOutFailed => 'Disconnessione non riuscita. Riprova.';

  @override
  String get connecting => 'Connessione in corso...';

  @override
  String get syncYourProfileHint =>
      'Accedi con Google per sincronizzare il tuo profilo';

  @override
  String get logoutQuestion => 'Disconnettersi?';

  @override
  String get logoutPrompt => 'Dovrai accedere di nuovo.';

  @override
  String get logout => 'Disconnetti';

  @override
  String get joinDateUnavailable => 'Data di iscrizione non disponibile';

  @override
  String joinedOn(Object date) {
    return 'Iscritto il $date';
  }

  @override
  String get firebaseConfigHint =>
      'Firebase non è ancora configurato. Aggiungi google-services.json a android/app.';

  @override
  String get accountStatus => 'Stato dell\'account';

  @override
  String get version => 'Versione';

  @override
  String get goalsAndStreak => 'Obiettivi e serie';

  @override
  String get rateFeynmanAi => 'Valuta Feynman AI con 5 stelle';

  @override
  String get shareFeynmanAi => 'Condividi Feynman AI';

  @override
  String get getHelp => 'Ottieni aiuto';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get termsOfService => 'Termini di servizio';

  @override
  String get superDangerZone => 'Zona di super pericolo';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get searchNotesHint => 'Cerca note, riassunti o fonti...';

  @override
  String deletedNoteSnackbar(Object title) {
    return '\"$title\" eliminata';
  }

  @override
  String get noMatchesFound => 'Nessun risultato trovato';

  @override
  String get noNotesYet => 'Ancora nessuna nota';

  @override
  String differentKeywordForQuery(Object query) {
    return 'Prova una parola chiave diversa per \"$query\".';
  }

  @override
  String get createNotesFromPlusHint =>
      'Crea note dal pulsante + per vederle qui.';

  @override
  String get note => 'Nota';

  @override
  String get backToLibrary => 'Torna alla libreria';

  @override
  String get notePreviewPlaceholder =>
      'Questa è l\'area di anteprima della tua nota. Puoi collegare questa schermata al tuo modello di contenuti generati nel passaggio successivo.';

  @override
  String get progressTitle => 'Progressi';

  @override
  String get last7Days => 'Ultimi 7 giorni';

  @override
  String get streakLabel => 'Serie';

  @override
  String get studyTimeLabel => 'Tempo di studio';

  @override
  String get notesCreatedLabel => 'Note create';

  @override
  String get avgQuizScoreLabel => 'Media quiz';

  @override
  String get metricTime => 'Tempo';

  @override
  String get metricNotes => 'Note';

  @override
  String get metricQuizzes => 'Quiz';

  @override
  String get metricFlashcards => 'Flashcard';

  @override
  String get metricStudyTimeLegend => 'Tempo di studio';

  @override
  String get metricNotesLegend => 'Note create';

  @override
  String get metricQuizzesLegend => 'Quiz completati';

  @override
  String get metricFlashcardsLegend => 'Flashcard ripassate';

  @override
  String totalMetric(Object total, Object unit) {
    return 'Totale: $total $unit';
  }

  @override
  String get weeklyActivity => 'Attività settimanale';

  @override
  String get less => 'Meno';

  @override
  String get more => 'Più';

  @override
  String get topics => 'Argomenti';

  @override
  String get topicsEmpty =>
      'Gli argomenti principali appariranno dopo aver creato note e completato alcune revisioni.';

  @override
  String get todaysReview => 'Ripasso di oggi';

  @override
  String get allCaughtUpToday => 'Per oggi è tutto fatto. Ottimo lavoro!';

  @override
  String get insights => 'Approfondimenti';

  @override
  String get insightsEmpty =>
      'Gli approfondimenti si aggiorneranno quando creerai note, farai quiz e ripasserai le carte.';

  @override
  String get dayStreak => 'giorni di fila';

  @override
  String get openStreakDetails => 'Apri dettagli della serie';

  @override
  String get quickAddMinutes => 'Aggiungi minuti rapidamente';

  @override
  String get todaySection => 'Oggi';

  @override
  String get weeklyGoal => 'Obiettivo settimanale';

  @override
  String get activeDays => 'Giorni attivi';

  @override
  String get weeklyTarget => 'Traguardo settimanale';

  @override
  String get weeklyGoalCompletedMessage =>
      'Obiettivo settimanale completato. Continua ad accumulare giorni attivi.';

  @override
  String weeklyGoalRemainingDaysMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# giorni questa settimana per raggiungere il tuo obiettivo.',
      one: '# giorno questa settimana per raggiungere il tuo obiettivo.',
    );
    return 'Studia ancora $_temp0';
  }

  @override
  String get goalSettings => 'Impostazioni obiettivi';

  @override
  String get dailyGoal => 'Obiettivo giornaliero';

  @override
  String get weeklyGoalSetting => 'Obiettivo settimanale';

  @override
  String get saveGoals => 'Salva obiettivi';

  @override
  String get badges => 'Badge';

  @override
  String get reminder => 'Promemoria';

  @override
  String reminderTime(Object time) {
    return 'Orario promemoria: $time';
  }

  @override
  String get keepYourStreakAlive =>
      'Completa l\'obiettivo di oggi per mantenere viva la tua serie.';

  @override
  String get startStudySession => 'Avvia sessione di studio';

  @override
  String get addMinutes => 'Aggiungi minuti';

  @override
  String get bestStreak => 'Migliore serie';

  @override
  String get focusSession => 'Sessione di concentrazione';

  @override
  String get stopAndSave => 'Ferma e salva';

  @override
  String streakExtendedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# ore',
      one: '# ora',
    );
    return 'Hai esteso la tua serie con $_temp0 rimaste nella giornata. Ottimo lavoro!';
  }

  @override
  String streakExtendedHoursCompact(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# ore',
      one: '# ora',
    );
    return 'Mancano ancora $_temp0 oggi.';
  }

  @override
  String streakStudyMoreMinutes(int count) {
    return 'Studia ancora $count min oggi per mantenere viva la tua serie.';
  }

  @override
  String streakStudyMoreMinutesCompact(int count) {
    return 'Ancora $count min per continuare.';
  }

  @override
  String streakProtectMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# giorni',
      one: '# giorno',
    );
    return 'Inizia oggi per proteggere la tua serie di $_temp0.';
  }

  @override
  String get streakStartNewMessage =>
      'Completa l\'obiettivo di oggi per iniziare una nuova serie.';

  @override
  String todayMinutesGoal(int today, int goal) {
    return '$today / $goal min';
  }

  @override
  String dailyProgressToday(int today, int goal) {
    return '$today / $goal min oggi';
  }

  @override
  String get restoringPurchases => 'Ripristino acquisti';

  @override
  String get processingPurchase => 'Elaborazione acquisto';

  @override
  String get loadingOffers => 'Caricamento offerte';

  @override
  String get premiumActiveLabel => 'Premium attivo';

  @override
  String get previewPremium => 'Anteprima Premium';

  @override
  String get startPremium => 'Attiva Premium';

  @override
  String selectedOfferPreference(Object label) {
    return 'Preferenza offerta selezionata: $label';
  }

  @override
  String billingIntegrationStatus(Object label) {
    return 'Integrazione fatturazione: $label';
  }

  @override
  String get subscriptionStatusTitle => 'Stato abbonamento';

  @override
  String activeProductLabel(Object id) {
    return 'Prodotto attivo: $id';
  }

  @override
  String paywallIssueLabel(Object issue) {
    return 'Problema paywall: $issue';
  }

  @override
  String get billingPreviewModeMessage =>
      'La modalità anteprima di Adapty è attiva. Aggiungi ADAPTY_PUBLIC_SDK_KEY per passare questa schermata agli acquisti live dello store.';

  @override
  String get billingLoadingMessage =>
      'Adapty è connesso. I prodotti dello store sono in caricamento per questo placement.';

  @override
  String get billingErrorMessage =>
      'Adapty è connesso ma il placement del paywall non ha potuto essere caricato. Mantieni questa schermata in anteprima finché la configurazione del dashboard non viene corretta.';

  @override
  String get billingReadyMessage =>
      'Adapty è connesso. Prezzi, flusso di acquisto e ripristino ora usano i prodotti dello store del placement corrente.';

  @override
  String get weeklyPlanTitle => 'Settimanale';

  @override
  String get weeklyPlanSubtitle =>
      'Accesso flessibile per periodi di esami intensi';

  @override
  String get yearlyPlanTitle => 'Annuale';

  @override
  String get yearlyPlanSubtitle =>
      'Miglior valore per uno studio quotidiano costante';

  @override
  String get monthlyPlanTitle => 'Mensile';

  @override
  String get monthlyPlanSubtitle =>
      'Opzione equilibrata per cicli di studio più brevi';

  @override
  String get previewOnly => 'Solo anteprima';

  @override
  String get bestOffer => 'MIGLIORE OFFERTA';

  @override
  String get popular => 'POPOLARE';

  @override
  String get purchasesRestored => 'Acquisti ripristinati correttamente.';

  @override
  String get noActivePurchasesToRestore =>
      'Nessun acquisto attivo trovato da ripristinare.';

  @override
  String get purchaseCancelled => 'Acquisto annullato.';

  @override
  String get purchasePending => 'L\'acquisto è in attesa di conferma.';

  @override
  String get premiumAccessUpdated =>
      'Accesso Premium aggiornato correttamente.';

  @override
  String purchaseFailed(Object error) {
    return 'Acquisto non riuscito: $error';
  }

  @override
  String restoreFailed(Object error) {
    return 'Ripristino non riuscito: $error';
  }

  @override
  String get adaptyNotConfigured => 'Adapty non configurato';

  @override
  String get adaptyConnectedPaywallUnavailable =>
      'Adapty connesso, paywall non disponibile';

  @override
  String get syncingStoreProducts => 'Sincronizzazione prodotti store';

  @override
  String get adaptyConnected => 'Adapty connesso';

  @override
  String get adaptyConnectedNoProducts =>
      'Adapty connesso, nessun prodotto caricato';

  @override
  String get pricingNotOpenedYet => 'I prezzi non sono ancora stati aperti';

  @override
  String lastCheckoutVisitLabel(Object value) {
    return 'Ultima visita al checkout: $value';
  }

  @override
  String get noRestoreRequestYet =>
      'Nessuna richiesta di ripristino inviata finora';

  @override
  String lastRestoreRequestLabel(Object value) {
    return 'Ultima richiesta di ripristino: $value';
  }

  @override
  String get noPremiumEntitlement => 'Nessun diritto Premium attivo';

  @override
  String premiumActiveUntilLabel(Object date) {
    return 'Premium attivo fino al $date';
  }

  @override
  String get premiumActiveSummary =>
      'Premium attivo. Tutte le modalità di generazione sono sbloccate.';

  @override
  String freePlanGenerationSummary(int limit) {
    return 'Il piano gratuito include $limit generazioni di note da testo/immagine al giorno. La generazione da audio, YouTube e PDF richiede Premium.';
  }

  @override
  String get unlimitedGenerationAvailable =>
      'La generazione illimitata di note è disponibile per questo account.';

  @override
  String generationPremiumTitle(Object label) {
    return '$label è Premium';
  }

  @override
  String generationPremiumMessage(Object label) {
    return '$label è disponibile con Premium. Passa a Premium per sbloccare la generazione di note da PDF, YouTube e audio.';
  }

  @override
  String get dailyFreeLimitReachedTitle =>
      'Limite giornaliero gratuito raggiunto';

  @override
  String get dailyFreeLimitReachedMessage =>
      'Il piano gratuito include 2 generazioni di note da testo/immagine al giorno. Passa a Premium per continuare senza limiti.';

  @override
  String get generationAvailableTitle => 'Generazione disponibile';

  @override
  String generationAvailableMessage(int count) {
    return 'Il piano gratuito ha ancora $count generazioni da testo/immagine disponibili oggi.';
  }

  @override
  String freePlanSummaryLabel(int remaining, int limit) {
    return 'Piano gratuito: restano $remaining generazioni da testo/immagine su $limit per oggi.';
  }

  @override
  String get createSheetTitle => 'Crea nota/gioco/apprendimento';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get recordAudio => 'Registra audio';

  @override
  String get recordAudioSubtitle =>
      'Genera una nota da qualsiasi registrazione audio';

  @override
  String get uploadAudio => 'Carica audio';

  @override
  String get uploadAudioSubtitle =>
      'Carica un file audio per generare un argomento';

  @override
  String get captureTextOrImage => 'Acquisisci testo o immagine';

  @override
  String get captureTextOrImageSubtitle =>
      'Acquisisci qualsiasi contenuto per generare un argomento';

  @override
  String get youtubeVideo => 'Video YouTube';

  @override
  String get youtubeSubtitle =>
      'Inserisci il link di un video YouTube per generare un argomento';

  @override
  String get pdfBookOrDocument => 'Libro o documento PDF';

  @override
  String get pdfSubtitle => 'Carica un documento PDF per generare un argomento';

  @override
  String get customText => 'Testo personalizzato';

  @override
  String get customTextSubtitle =>
      'Inserisci testo personalizzato per generare un argomento';

  @override
  String get topicGenerateLanguage => 'Lingua di generazione dell\'argomento';

  @override
  String get autoDetectLanguage => 'Rilevamento automatico';

  @override
  String get generateTopic => 'Genera argomento';

  @override
  String get generating => 'Generazione in corso...';

  @override
  String get generatingNotes => 'Generazione note in corso...';

  @override
  String get generatedTopic => 'Argomento generato';

  @override
  String get keyPoints => 'Punti chiave';

  @override
  String get sourceMetadata => 'Metadati della fonte';

  @override
  String get sourceReferences => 'Riferimenti della fonte';

  @override
  String get clipboardEmpty => 'Gli appunti sono vuoti';

  @override
  String get pasteText => 'Incolla testo';

  @override
  String get enterYourText => 'Inserisci il tuo testo';

  @override
  String get typeOrPasteTextHere => 'Scrivi o incolla qui il tuo testo...';

  @override
  String atLeastCharactersError(int min, int current) {
    return 'Inserisci almeno $min caratteri ($current/$min)';
  }

  @override
  String get pressToUploadPdf => 'Premi per caricare un PDF';

  @override
  String get supportedPdfFormats =>
      '(Formati supportati: pdf, dimensione massima 30 MB)';

  @override
  String get changeFile => 'Cambia file';

  @override
  String get validPdfFileError => 'Seleziona un file PDF valido';

  @override
  String get pdfTooLargeError => 'Il PDF deve essere di 30 MB o meno';

  @override
  String get pressToUploadAudio => 'Premi per caricare un audio';

  @override
  String get uploading => 'Caricamento in corso...';

  @override
  String get supportedAudioFormats =>
      '(Formati supportati: mp3, wav, m4a, ogg, flac)';

  @override
  String get audioUploaded => 'Audio caricato';

  @override
  String get preview => 'Anteprima';

  @override
  String durationLabel(Object value) {
    return 'Durata: $value';
  }

  @override
  String get transcriptionTitle => 'Trascrizione';

  @override
  String get uploadAudioStatusIdle =>
      'Carica un file audio per trascriverlo in note.';

  @override
  String get audioSelectedReady =>
      'File audio selezionato. Pronto per la trascrizione.';

  @override
  String get widgetTestAudioSelected => 'Audio di test widget selezionato.';

  @override
  String get audioUploadFailed => 'Caricamento audio non riuscito. Riprova.';

  @override
  String get downloadingSpeechModel =>
      'Download del modello vocale on-device in corso...';

  @override
  String get transcribingAudioOnDevice =>
      'Trascrizione dell\'audio su questo dispositivo...';

  @override
  String get transcriptionReady => 'Trascrizione pronta.';

  @override
  String get transcribingAudio => 'Trascrizione audio in corso...';

  @override
  String get generateFromYoutube => 'Genera da YouTube';

  @override
  String get youtubeDescription =>
      'Incolla l\'URL di una lezione, tutorial o breve video e genera un riassunto pronto per le note.';

  @override
  String get enterYoutubeUrl => 'Inserisci URL di YouTube';

  @override
  String get pasteLink => 'Incolla link';

  @override
  String get openYoutubeApp => 'Apri app YouTube';

  @override
  String get validYoutubeUrlError => 'Inserisci un URL YouTube valido';

  @override
  String get transcriptUnavailableForVideo =>
      'Trascrizione non disponibile per questo video.';

  @override
  String get videoAnalysisFailed => 'Analisi del video non riuscita. Riprova.';

  @override
  String get analyzingVideo => 'Analisi video in corso...';

  @override
  String get relativeJustNow => 'proprio ora';

  @override
  String relativeMinutesAgo(int count) {
    return '$count min fa';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count h fa';
  }

  @override
  String get relativeOneDayAgo => '1 giorno fa';

  @override
  String relativeDaysAgo(int count) {
    return '$count giorni fa';
  }

  @override
  String lastUpdated(Object date) {
    return 'Ultimo aggiornamento: $date';
  }

  @override
  String get daysShortUnit => 'g';

  @override
  String get minutesShortUnit => 'min';

  @override
  String get notesUnit => 'note';

  @override
  String get quizzesUnit => 'quiz';

  @override
  String get cardsUnit => 'carte';

  @override
  String dayCountLabel(int count) {
    return '$count giorni';
  }

  @override
  String minuteCountLabel(int count) {
    return '$count min';
  }

  @override
  String characterCount(int count) {
    return '$count caratteri';
  }

  @override
  String get notNow => 'Non ora';

  @override
  String get viewPremium => 'Vedi Premium';

  @override
  String get recordTapMicToStart =>
      'Tocca il microfono per iniziare la registrazione';

  @override
  String get speechRecognitionUnavailableDevice =>
      'Il riconoscimento vocale non è disponibile su questo dispositivo.';

  @override
  String get microphoneAccessInitFailed =>
      'Impossibile inizializzare l\'accesso al microfono.';

  @override
  String get speechRecognitionUnavailable =>
      'Il riconoscimento vocale non è disponibile.';

  @override
  String get listening => 'In ascolto...';

  @override
  String get transcriptReadyToGenerate => 'Trascrizione pronta da generare.';

  @override
  String get couldNotStartSpeechRecognition =>
      'Impossibile avviare il riconoscimento vocale.';

  @override
  String get recording => 'Registrazione in corso...';

  @override
  String get recordingStoppedNoSpeech =>
      'Registrazione interrotta. Nessun parlato rilevato finora.';

  @override
  String get recordSpeechFirst =>
      'Registra prima un po\' di parlato così potremo trascriverlo.';

  @override
  String get noteGenerationFailed =>
      'Generazione della nota non riuscita. Riprova.';

  @override
  String get liveTranscriptPlaceholder =>
      'La trascrizione in tempo reale apparirà qui mentre parli.';

  @override
  String get generateNote => 'Genera nota';

  @override
  String get widgetTestFallbackImageCaptured =>
      'Immagine fallback di test widget acquisita.';

  @override
  String get widgetTestImageCaptured => 'Immagine di test widget acquisita';

  @override
  String get imageCapturedNoOcr =>
      'Immagine acquisita. L\'OCR non ha ancora rilevato testo.';

  @override
  String get imageCapturedExtracted =>
      'Immagine acquisita e testo estratto correttamente.';

  @override
  String get noTextDetectedManualEntry =>
      'Nessun testo rilevato. Puoi scrivere o incollare il testo manualmente.';

  @override
  String get textExtractedFromImage => 'Testo estratto dall\'immagine.';

  @override
  String get imageCaptureFailed =>
      'Acquisizione immagine o OCR non riusciti. Riprova.';

  @override
  String get sampleTextPasted => 'Testo di esempio incollato';

  @override
  String get captureOrEnterTextFirst =>
      'Acquisisci un\'immagine o inserisci prima del testo';

  @override
  String get scanning => 'Scansione in corso...';

  @override
  String get captureImage => 'Acquisisci immagine';

  @override
  String get capturedImage => 'Immagine acquisita';

  @override
  String get pasteOrTypeTextHere => 'Incolla o scrivi qui il testo...';

  @override
  String get pdfSelected => 'PDF selezionato';

  @override
  String get choosePdfFirst => 'Scegli prima un PDF';

  @override
  String get choosePdf => 'Scegli PDF';

  @override
  String get noPdfSelected => 'Nessun PDF selezionato';

  @override
  String estimatedPages(int count) {
    return 'Pagine stimate: $count';
  }

  @override
  String get masteryLockedIn => 'Consolidata';

  @override
  String get masteryOnTrack => 'In linea';

  @override
  String get masteryInProgress => 'In corso';

  @override
  String get masteryNeedsFocus => 'Richiede attenzione';

  @override
  String topicOverdueCardsSlowingRetention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'carte in ritardo stanno rallentando',
      one: 'carta in ritardo sta rallentando',
    );
    return '$count $_temp0 la memorizzazione.';
  }

  @override
  String topicMomentumUp(int points) {
    return 'Lo slancio è salito di $points pt nell\'ultima settimana.';
  }

  @override
  String topicMasterySlipped(int points) {
    return 'La padronanza è scesa di $points pt questa settimana.';
  }

  @override
  String topicCardsDueTodayKeepStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'carte sono in scadenza',
      one: 'carta è in scadenza',
    );
    return '$count $_temp0 oggi. Mantieni viva la serie.';
  }

  @override
  String topicQuizAndRecall(int quiz, int recall) {
    return 'Media quiz $quiz% e richiamo $recall%.';
  }

  @override
  String topicQuizAverageRecent(int score) {
    return 'Media quiz $score% nei tentativi recenti.';
  }

  @override
  String topicRecallRateMastery(int recall, int mastery) {
    return 'Tasso di richiamo $recall% con $mastery% di padronanza.';
  }

  @override
  String get topicNewBuildFirstReview =>
      'Nuovo argomento. Costruisci il primo ciclo di ripasso.';

  @override
  String get insightStartHere => 'Inizia qui';

  @override
  String get insightCreateFirstNote => 'Crea la tua prima nota';

  @override
  String get insightUnlockAfterFirstSession =>
      'Gli approfondimenti si sbloccano dopo la prima sessione di studio.';

  @override
  String get insightBestDay => 'Giorno migliore';

  @override
  String get insightPeakTime => 'Orario migliore';

  @override
  String get insightStrongestTopic => 'Argomento più forte';

  @override
  String get insightFocusNext => 'Focus successivo';

  @override
  String insightBestDayAverage(int minutes, Object day) {
    return 'Media di $minutes min quando studi il $day.';
  }

  @override
  String insightBestDayConsistent(Object day) {
    return 'Sei più costante il $day.';
  }

  @override
  String insightPeakTimeMinutes(int minutes) {
    return '$minutes min registrati nella tua fascia più forte.';
  }

  @override
  String get insightPeakTimeActions =>
      'La maggior parte delle tue azioni di studio avviene in questa fascia.';

  @override
  String insightStrongestTopicNoOverdue(int mastery) {
    return '$mastery% di padronanza senza carte in ritardo.';
  }

  @override
  String insightStrongestTopicWithOverdue(int mastery, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'carte in ritardo',
      one: 'carta in ritardo',
    );
    return '$mastery% di padronanza, ma restano $count $_temp0.';
  }

  @override
  String get insightStayConsistent => 'Rimani costante';

  @override
  String get insightNoUrgentReviewPressure =>
      'Nessuna pressione urgente di ripasso in questo momento.';

  @override
  String insightFocusOverdueBlocking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'carte in ritardo stanno bloccando',
      one: 'carta in ritardo sta bloccando',
    );
    return '$count $_temp0 la memorizzazione.';
  }

  @override
  String insightFocusDueAndMastery(int count, int mastery) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'carte sono in scadenza',
      one: 'carta è in scadenza',
    );
    return '$count $_temp0 e la padronanza è al $mastery%.';
  }

  @override
  String get timeWindowMorning => 'Mattina';

  @override
  String get timeWindowAfternoon => 'Pomeriggio';

  @override
  String get timeWindowEvening => 'Sera';

  @override
  String get timeWindowLateNight => 'Tarda notte';

  @override
  String get badgeUnlocked => 'Sbloccato';

  @override
  String badgeDaysToUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'giorni',
      one: 'giorno',
    );
    return '$count $_temp0 per sbloccarlo';
  }

  @override
  String badgeWeeksToUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'settimane',
      one: 'settimana',
    );
    return '$count $_temp0 per sbloccarlo';
  }

  @override
  String get badgeTitleStreak3 => 'Fiamma di 3 giorni';

  @override
  String get badgeRuleStreak3 => 'Raggiungi una serie di 3 giorni';

  @override
  String get badgeTitleStreak7 => 'Fiamma di 7 giorni';

  @override
  String get badgeRuleStreak7 => 'Raggiungi una serie di 7 giorni';

  @override
  String get badgeTitleStreak14 => 'Fiamma di 14 giorni';

  @override
  String get badgeRuleStreak14 => 'Raggiungi una serie di 14 giorni';

  @override
  String get badgeTitleStreak30 => 'Fiamma di 30 giorni';

  @override
  String get badgeRuleStreak30 => 'Raggiungi una serie di 30 giorni';

  @override
  String get badgeTitleStreak60 => 'Fiamma di 60 giorni';

  @override
  String get badgeRuleStreak60 => 'Raggiungi una serie di 60 giorni';

  @override
  String get badgeTitleStreak100 => 'Fiamma di 100 giorni';

  @override
  String get badgeRuleStreak100 => 'Raggiungi una serie di 100 giorni';

  @override
  String get badgeTitleWeekly1 => 'Vincitore settimanale';

  @override
  String get badgeRuleWeekly1 =>
      'Raggiungi una volta il tuo obiettivo settimanale';

  @override
  String get badgeTitleWeekly4 => 'Slancio mensile';

  @override
  String get badgeRuleWeekly4 =>
      'Raggiungi il tuo obiettivo settimanale per 4 settimane';

  @override
  String get badgeTitleDaily7 => 'Giornaliero 7';

  @override
  String get badgeRuleDaily7 => 'Raggiungi l\'obiettivo giornaliero 7 volte';

  @override
  String get badgeTitleDaily30 => 'Giornaliero 30';

  @override
  String get badgeRuleDaily30 => 'Raggiungi l\'obiettivo giornaliero 30 volte';

  @override
  String get storeProductManagedByAdapty =>
      'Prodotto dello store gestito dal placement Adapty';

  @override
  String get adaptyConfigurePurchasesMessage =>
      'Adapty non è configurato. Passa ADAPTY_PUBLIC_SDK_KEY per abilitare gli acquisti.';

  @override
  String get offerUnavailableMessage =>
      'Questa offerta non è disponibile in Adapty per l\'app corrente.';

  @override
  String get adaptyConfigureRestoreMessage =>
      'Adapty non è configurato. Passa ADAPTY_PUBLIC_SDK_KEY per abilitare il ripristino.';

  @override
  String get oneTimePurchase => 'Acquisto una tantum';

  @override
  String renewsEvery(Object period) {
    return 'Si rinnova ogni $period';
  }

  @override
  String freeTrialLabel(Object periods, Object period) {
    return 'Prova gratuita: $periods $period';
  }

  @override
  String get freeTrialAvailable => 'Prova gratuita disponibile';

  @override
  String introOfferFrom(Object price) {
    return 'Offerta introduttiva da $price';
  }

  @override
  String get introOfferAvailable => 'Offerta introduttiva disponibile';

  @override
  String get specialOfferAvailable => 'Offerta speciale disponibile';

  @override
  String get periodDay => 'giorno';

  @override
  String get periodWeek => 'settimana';

  @override
  String get periodMonth => 'mese';

  @override
  String get periodYear => 'anno';

  @override
  String get periodOther => 'periodo';

  @override
  String get currentPlan => 'Piano attuale';

  @override
  String get billingStatus => 'Stato fatturazione';

  @override
  String get selectedOffer => 'Offerta selezionata';

  @override
  String get checkout => 'Checkout';

  @override
  String get storeSync => 'Sincronizzazione store';

  @override
  String get product => 'Prodotto';

  @override
  String get profileId => 'ID profilo';

  @override
  String get customerId => 'ID cliente';

  @override
  String get currentProductValue => 'Valore prodotto attuale';

  @override
  String get accountBenefitGeneration =>
      'Genera note da testo, PDF, immagini, audio e fonti YouTube';

  @override
  String get accountBenefitReview =>
      'Ripassa con flashcard, quiz e una coda di ripetizione dilazionata';

  @override
  String get accountBenefitProgress =>
      'Tieni traccia di attività di studio, serie e progressi per argomento';

  @override
  String get accountBenefitOrganize =>
      'Organizza le note in cartelle e modificale in seguito';

  @override
  String get openPremiumPlans => 'Apri piani Premium';

  @override
  String get restorePurchasesCta => 'Ripristina acquisti';

  @override
  String get faqCreateNoteQuestion => 'Come creo una nuova nota?';

  @override
  String get faqCreateNoteAnswer =>
      'Usa il pulsante + nella barra inferiore e scegli Crea note.';

  @override
  String get faqRestoreQuestion => 'Come posso ripristinare gli acquisti?';

  @override
  String get faqRestoreAnswer =>
      'Apri Stato dell\'account e tocca Ripristina acquisti per sincronizzare il tuo piano.';

  @override
  String get faqChangeLanguageQuestion => 'Posso cambiare la lingua dell\'app?';

  @override
  String get faqChangeLanguageAnswer =>
      'Sì. Vai su Profilo > Impostazioni > Cambia lingua e salva.';

  @override
  String get faqContactSupportQuestion => 'Come contatto il supporto?';

  @override
  String get faqContactSupportAnswer =>
      'Usa la scheda Contatta il supporto qui sotto per inviarci un\'email.';

  @override
  String get contactSupport => 'Contatta il supporto';

  @override
  String get sendEmail => 'Invia email';

  @override
  String get reportBug => 'Segnala un bug';

  @override
  String get bugDescriptionHint => 'Descrivi cosa è successo...';

  @override
  String get bugReportDraftOpened => 'Bozza segnalazione bug aperta';

  @override
  String get submit => 'Invia';

  @override
  String get shareAppDescription =>
      'Impara più velocemente con note, quiz e strumenti di apprendimento basati sull\'IA.';

  @override
  String get linkCopied => 'Link copiato';

  @override
  String get copyLink => 'Copia link';

  @override
  String get share => 'Condividi';

  @override
  String get rateExperienceQuestion => 'Com\'è stata la tua esperienza?';

  @override
  String get rateExperienceHelper =>
      'La tua valutazione ci aiuta a migliorare e a raggiungere più studenti.';

  @override
  String get tapToRate => 'Tocca per valutare';

  @override
  String ratingSelected(int rating) {
    return '$rating / 5 selezionato';
  }

  @override
  String get rateOnStore => 'Valuta sullo store';

  @override
  String get sendFeedback => 'Invia feedback';

  @override
  String feedbackSubject(Object rating) {
    return 'Feedback Feynman AI ($rating)';
  }

  @override
  String get feedbackBody => 'Vorrei condividere un feedback su Feynman AI.';

  @override
  String get cannotBeUndone => 'Questa azione non può essere annullata';

  @override
  String get deleteAccountWarning =>
      'Le tue note, i tuoi progressi e i dati dell\'account verranno rimossi in modo permanente.';

  @override
  String get delete => 'Elimina';

  @override
  String get deletionRequestDraftOpened =>
      'Bozza email richiesta eliminazione aperta';

  @override
  String get dangerZone => 'Zona di pericolo';

  @override
  String get deletingRemovesTitle =>
      'Eliminando il tuo account verranno rimossi in modo permanente:';

  @override
  String get dangerItemNotes => 'Tutte le note e i contenuti creati';

  @override
  String get dangerItemProgress => 'Cronologia di apprendimento e progressi';

  @override
  String get dangerItemSubscription => 'Abbonamento e preferenze profilo';

  @override
  String get typeDeleteToContinue => 'Digita DELETE per continuare';

  @override
  String get appVersion => 'Versione app';

  @override
  String get buildNumber => 'Numero build';

  @override
  String get releaseChannel => 'Canale di rilascio';

  @override
  String get stable => 'Stabile';

  @override
  String get changelogPreview => 'Anteprima changelog';

  @override
  String get changelogLineOne => 'Nuova esperienza delle impostazioni profilo';

  @override
  String get changelogLineTwo => 'Transizioni del paywall migliorate';

  @override
  String get changelogLineThree =>
      'Correzioni prestazionali e rifiniture visive';

  @override
  String get noUpdatesAvailable => 'Nessun aggiornamento disponibile';

  @override
  String get checkForUpdates => 'Controlla aggiornamenti';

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
      'Scorri a sinistra o a destra per cambiare. Usa mostra per controllare la risposta.';

  @override
  String get studyPrevious => 'Precedente';

  @override
  String get studyNext => 'Successiva';

  @override
  String get studyShowAnswer => 'Mostra risposta';

  @override
  String get studyHideAnswer => 'Nascondi risposta';

  @override
  String get studyPromptLabel => 'Domanda';

  @override
  String get studyAnswerLabel => 'Risposta';

  @override
  String get studyHintLabel => 'Suggerimento';

  @override
  String get studySourceSnippetLabel => 'Estratto della fonte';

  @override
  String get studyThinkFirst => 'Prima pensa';

  @override
  String get studyRecallComplete => 'Richiamo completato';

  @override
  String get flashcardsLoadErrorTitle => 'Impossibile caricare le flashcard';

  @override
  String get flashcardsEmptyTitle => 'Ancora nessuna flashcard';

  @override
  String get flashcardsEmptyMessage =>
      'Crea o arricchisci prima una nota, poi torna per ripassarla come flashcard.';

  @override
  String studyCardProgress(int current, int total) {
    return 'Scheda $current / $total';
  }

  @override
  String studyQuestionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# domande',
      one: '# domanda',
    );
    return '$_temp0';
  }

  @override
  String studyCorrectCount(int count) {
    return '$count corrette';
  }

  @override
  String get quizLoadErrorTitle => 'Impossibile caricare il quiz';

  @override
  String get quizEmptyTitle => 'Ancora nessuna domanda del quiz';

  @override
  String get quizEmptyMessage =>
      'Crea o arricchisci prima una nota, poi torna per ripassarla come quiz.';

  @override
  String get studyCurrentStatus => 'Attuale';

  @override
  String get studyCompletedStatus => 'Completata';

  @override
  String get studyUpNextStatus => 'Prossima';

  @override
  String get studyCorrectStatus => 'Corretta';

  @override
  String get studyReviewStatus => 'Ripassa';

  @override
  String get studyContinue => 'Continua';

  @override
  String get studyFinish => 'Fine';

  @override
  String studyQuestionNumber(int number) {
    return 'Domanda $number';
  }

  @override
  String studyQuestionProgress(int current, int total) {
    return 'Domanda $current di $total';
  }

  @override
  String quizHeroSubtitle(int total, int correct) {
    return '$total domande pronte, $correct corrette finora.';
  }

  @override
  String quizCompletionSummary(int percentage, Object title) {
    return '$percentage% corrette su $title';
  }

  @override
  String get quizCompletionFootnote =>
      'Questo punteggio si basa su domande quiz generate localmente dalla nota salvata.';
}
