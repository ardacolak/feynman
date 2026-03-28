// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get restore => 'Restore';

  @override
  String get undo => 'Undo';

  @override
  String get save => 'Save';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get review => 'Review';

  @override
  String get today => 'Today';

  @override
  String get overdue => 'Overdue';

  @override
  String get free => 'Free';

  @override
  String get premium => 'Premium';

  @override
  String get connected => 'Connected';

  @override
  String get englishOnlyNotice =>
      'This legal text is currently available only in English.';

  @override
  String get openInBrowser => 'Open in browser';

  @override
  String hiName(Object name) {
    return 'Hi, $name!';
  }

  @override
  String get guestUser => 'Guest User';

  @override
  String get backToSchool => 'Back to school';

  @override
  String get sale50Off => 'Sale 50% off';

  @override
  String get getNow => 'Get Now';

  @override
  String get startLearning => 'Start\nLearning';

  @override
  String get createNotes => 'Create Notes';

  @override
  String get createNotesDescription =>
      'Create notes, quizzes, flashcards and more to help you learn faster.';

  @override
  String get createQuiz => 'Create Quiz';

  @override
  String get createQuizStarted => 'Create Quiz started';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get myLibrary => 'My Library';

  @override
  String get allNotes => 'All Notes';

  @override
  String get settings => 'Settings';

  @override
  String get changeLanguage => 'Change Language';

  @override
  String get changeLanguageHelper => 'Change the language used in the app';

  @override
  String get homeTab => 'Home';

  @override
  String get libraryTab => 'Library';

  @override
  String get progressTab => 'Progress';

  @override
  String get profileTab => 'Profile';

  @override
  String get welcomeTo => 'Welcome to';

  @override
  String get appTaglineTitle => '\"The Feynman Technique\"';

  @override
  String get appTaglineSubtitle => '\"Explain anything like I\'\'m 5\"';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get accountSecure => 'Your account is secure';

  @override
  String get byContinuingAgree => 'By continuing, you agree to our';

  @override
  String get andWord => 'and';

  @override
  String get googleSignInCancelled => 'Google sign-in was cancelled.';

  @override
  String googleSignInFailed(Object error) {
    return 'Google sign-in failed: $error';
  }

  @override
  String get googleSignOutFailed => 'Sign out failed. Please try again.';

  @override
  String get connecting => 'Connecting...';

  @override
  String get syncYourProfileHint => 'Sign in with Google to sync your profile';

  @override
  String get logoutQuestion => 'Logout?';

  @override
  String get logoutPrompt => 'You will need to sign in again.';

  @override
  String get logout => 'Logout';

  @override
  String get joinDateUnavailable => 'Join date unavailable';

  @override
  String joinedOn(Object date) {
    return 'Joined $date';
  }

  @override
  String get firebaseConfigHint =>
      'Firebase is not configured yet. Add google-services.json to android/app.';

  @override
  String get accountStatus => 'Account Status';

  @override
  String get version => 'Version';

  @override
  String get goalsAndStreak => 'Goals & Streak';

  @override
  String get rateFeynmanAi => 'Rate Feynman AI 5 stars';

  @override
  String get shareFeynmanAi => 'Share Feynman AI';

  @override
  String get getHelp => 'Get Help';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get superDangerZone => 'Super Danger Zone';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get searchNotesHint => 'Search notes, summaries, or sources...';

  @override
  String deletedNoteSnackbar(Object title) {
    return '\"$title\" deleted';
  }

  @override
  String get noMatchesFound => 'No matches found';

  @override
  String get noNotesYet => 'No notes yet';

  @override
  String differentKeywordForQuery(Object query) {
    return 'Try a different keyword for \"$query\".';
  }

  @override
  String get createNotesFromPlusHint =>
      'Create notes from the + button to see them here.';

  @override
  String get note => 'Note';

  @override
  String get backToLibrary => 'Back to Library';

  @override
  String get notePreviewPlaceholder =>
      'This is your note preview area. You can connect this screen to your generated content model next.';

  @override
  String get progressTitle => 'Progress';

  @override
  String get last7Days => 'Last 7 days';

  @override
  String get streakLabel => 'Streak';

  @override
  String get studyTimeLabel => 'Study Time';

  @override
  String get notesCreatedLabel => 'Notes Created';

  @override
  String get avgQuizScoreLabel => 'Avg Quiz Score';

  @override
  String get metricTime => 'Time';

  @override
  String get metricNotes => 'Notes';

  @override
  String get metricQuizzes => 'Quizzes';

  @override
  String get metricFlashcards => 'Flashcards';

  @override
  String get metricStudyTimeLegend => 'Study time';

  @override
  String get metricNotesLegend => 'Notes created';

  @override
  String get metricQuizzesLegend => 'Quizzes completed';

  @override
  String get metricFlashcardsLegend => 'Flashcards reviewed';

  @override
  String totalMetric(Object total, Object unit) {
    return 'Total: $total $unit';
  }

  @override
  String get weeklyActivity => 'Weekly Activity';

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get topics => 'Topics';

  @override
  String get topicsEmpty =>
      'Top topics appear after you create notes and complete a few reviews.';

  @override
  String get todaysReview => 'Today\'\'s review';

  @override
  String get allCaughtUpToday => 'All caught up for today. Great job!';

  @override
  String get insights => 'Insights';

  @override
  String get insightsEmpty =>
      'Insights will update once you create notes, take quizzes, and review cards.';

  @override
  String get dayStreak => 'day streak';

  @override
  String get openStreakDetails => 'Open streak details';

  @override
  String get quickAddMinutes => 'Quick Add Minutes';

  @override
  String get todaySection => 'Today';

  @override
  String get weeklyGoal => 'Weekly Goal';

  @override
  String get activeDays => 'Active days';

  @override
  String get weeklyTarget => 'Weekly target';

  @override
  String get weeklyGoalCompletedMessage =>
      'Weekly goal completed. Keep stacking active days.';

  @override
  String weeklyGoalRemainingDaysMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# more days this week to hit your target.',
      one: '# more day this week to hit your target.',
    );
    return 'Study $_temp0';
  }

  @override
  String get goalSettings => 'Goals Settings';

  @override
  String get dailyGoal => 'Daily Goal';

  @override
  String get weeklyGoalSetting => 'Weekly Goal';

  @override
  String get saveGoals => 'Save Goals';

  @override
  String get badges => 'Badges';

  @override
  String get reminder => 'Reminder';

  @override
  String reminderTime(Object time) {
    return 'Reminder Time: $time';
  }

  @override
  String get keepYourStreakAlive =>
      'Complete today\'\'s goal to keep your streak alive.';

  @override
  String get startStudySession => 'Start Study Session';

  @override
  String get addMinutes => 'Add Minutes';

  @override
  String get bestStreak => 'Best streak';

  @override
  String get focusSession => 'Focus Session';

  @override
  String get stopAndSave => 'Stop & Save';

  @override
  String streakExtendedHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# hours',
      one: '# hour',
    );
    return 'You extended your streak with $_temp0 left in the day. Nice work!';
  }

  @override
  String streakExtendedHoursCompact(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# hours',
      one: '# hour',
    );
    return '$_temp0 left today.';
  }

  @override
  String streakStudyMoreMinutes(int count) {
    return 'Study $count min more today to keep your streak alive.';
  }

  @override
  String streakStudyMoreMinutesCompact(int count) {
    return '$count min more to keep it going.';
  }

  @override
  String streakProtectMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# days',
      one: '# day',
    );
    return 'Start today to protect your $_temp0 streak.';
  }

  @override
  String get streakStartNewMessage =>
      'Complete your goal today to start a new streak.';

  @override
  String todayMinutesGoal(int today, int goal) {
    return '$today / $goal min';
  }

  @override
  String dailyProgressToday(int today, int goal) {
    return '$today / $goal min today';
  }

  @override
  String get restoringPurchases => 'Restoring Purchases';

  @override
  String get processingPurchase => 'Processing Purchase';

  @override
  String get loadingOffers => 'Loading Offers';

  @override
  String get premiumActiveLabel => 'Premium Active';

  @override
  String get previewPremium => 'Preview Premium';

  @override
  String get startPremium => 'Start Premium';

  @override
  String selectedOfferPreference(Object label) {
    return 'Selected offer preference: $label';
  }

  @override
  String billingIntegrationStatus(Object label) {
    return 'Billing integration: $label';
  }

  @override
  String get subscriptionStatusTitle => 'Subscription status';

  @override
  String activeProductLabel(Object id) {
    return 'Active product: $id';
  }

  @override
  String paywallIssueLabel(Object issue) {
    return 'Paywall issue: $issue';
  }

  @override
  String get billingPreviewModeMessage =>
      'Adapty preview mode is active. Add ADAPTY_PUBLIC_SDK_KEY to switch this screen to live store purchases.';

  @override
  String get billingLoadingMessage =>
      'Adapty is connected. Store products are loading for this placement.';

  @override
  String get billingErrorMessage =>
      'Adapty is connected but the paywall placement could not load. Keep this screen in preview until the dashboard configuration is fixed.';

  @override
  String get billingReadyMessage =>
      'Adapty is connected. Prices, purchase flow, and restore now use store products from the current placement.';

  @override
  String get weeklyPlanTitle => 'Weekly';

  @override
  String get weeklyPlanSubtitle => 'Flexible access for active exam periods';

  @override
  String get yearlyPlanTitle => 'Yearly';

  @override
  String get yearlyPlanSubtitle => 'Best value for consistent daily study';

  @override
  String get monthlyPlanTitle => 'Monthly';

  @override
  String get monthlyPlanSubtitle => 'Balanced option for shorter study cycles';

  @override
  String get previewOnly => 'Preview only';

  @override
  String get bestOffer => 'BEST OFFER';

  @override
  String get popular => 'POPULAR';

  @override
  String get purchasesRestored => 'Purchases restored successfully.';

  @override
  String get noActivePurchasesToRestore =>
      'No active purchases were found to restore.';

  @override
  String get purchaseCancelled => 'Purchase was cancelled.';

  @override
  String get purchasePending => 'Purchase is pending confirmation.';

  @override
  String get premiumAccessUpdated => 'Premium access updated successfully.';

  @override
  String purchaseFailed(Object error) {
    return 'Purchase failed: $error';
  }

  @override
  String restoreFailed(Object error) {
    return 'Restore failed: $error';
  }

  @override
  String get adaptyNotConfigured => 'Adapty not configured';

  @override
  String get adaptyConnectedPaywallUnavailable =>
      'Adapty connected, paywall unavailable';

  @override
  String get syncingStoreProducts => 'Syncing store products';

  @override
  String get adaptyConnected => 'Adapty connected';

  @override
  String get adaptyConnectedNoProducts =>
      'Adapty connected, no products loaded';

  @override
  String get pricingNotOpenedYet => 'Pricing has not been opened yet';

  @override
  String lastCheckoutVisitLabel(Object value) {
    return 'Last checkout visit: $value';
  }

  @override
  String get noRestoreRequestYet => 'No restore request sent yet';

  @override
  String lastRestoreRequestLabel(Object value) {
    return 'Last restore request: $value';
  }

  @override
  String get noPremiumEntitlement => 'No active premium entitlement';

  @override
  String premiumActiveUntilLabel(Object date) {
    return 'Premium active until $date';
  }

  @override
  String get premiumActiveSummary =>
      'Premium active. All generation modes are unlocked.';

  @override
  String freePlanGenerationSummary(int limit) {
    return 'Free plan includes $limit text/image generations per day. Audio, YouTube, and PDF generation require Premium.';
  }

  @override
  String get unlimitedGenerationAvailable =>
      'Unlimited note generation is available for this account.';

  @override
  String generationPremiumTitle(Object label) {
    return '$label is Premium';
  }

  @override
  String generationPremiumMessage(Object label) {
    return '$label is available on Premium. Upgrade to unlock PDF, YouTube, and audio note generation.';
  }

  @override
  String get dailyFreeLimitReachedTitle => 'Daily free limit reached';

  @override
  String get dailyFreeLimitReachedMessage =>
      'Free plan includes 2 text/image note generations per day. Upgrade to continue without limits.';

  @override
  String get generationAvailableTitle => 'Generation available';

  @override
  String generationAvailableMessage(int count) {
    return 'Free plan has $count text/image generations remaining today.';
  }

  @override
  String freePlanSummaryLabel(int remaining, int limit) {
    return 'Free plan: $remaining of $limit text/image generations left today.';
  }

  @override
  String get createSheetTitle => 'Create Note/Game/Learning';

  @override
  String get premiumBadge => 'PREMIUM';

  @override
  String get recordAudio => 'Record Audio';

  @override
  String get recordAudioSubtitle => 'Generate a note from any audio recording';

  @override
  String get uploadAudio => 'Upload Audio';

  @override
  String get uploadAudioSubtitle => 'Upload an audio file to generate a topic';

  @override
  String get captureTextOrImage => 'Capture Text or Image';

  @override
  String get captureTextOrImageSubtitle =>
      'Capture anything to generate a topic';

  @override
  String get youtubeVideo => 'YouTube Video';

  @override
  String get youtubeSubtitle =>
      'Enter a YouTube video link to generate a topic';

  @override
  String get pdfBookOrDocument => 'PDF book or document';

  @override
  String get pdfSubtitle => 'Upload a PDF document to generate a topic';

  @override
  String get customText => 'Custom text';

  @override
  String get customTextSubtitle => 'Enter custom text to generate a topic';

  @override
  String get topicGenerateLanguage => 'Topic generate language';

  @override
  String get autoDetectLanguage => 'Auto detect';

  @override
  String get generateTopic => 'Generate Topic';

  @override
  String get generating => 'Generating...';

  @override
  String get generatingNotes => 'Generating notes...';

  @override
  String get generatedTopic => 'Generated Topic';

  @override
  String get keyPoints => 'Key points';

  @override
  String get sourceMetadata => 'Source metadata';

  @override
  String get sourceReferences => 'Source references';

  @override
  String get clipboardEmpty => 'Clipboard is empty';

  @override
  String get pasteText => 'Paste text';

  @override
  String get enterYourText => 'Enter your text';

  @override
  String get typeOrPasteTextHere => 'Type or paste your text here...';

  @override
  String atLeastCharactersError(int min, int current) {
    return 'Please enter at least $min characters ($current/$min)';
  }

  @override
  String get pressToUploadPdf => 'Press to upload PDF';

  @override
  String get supportedPdfFormats => '(Supported formats: pdf max size 30MB)';

  @override
  String get changeFile => 'Change file';

  @override
  String get validPdfFileError => 'Please select a valid PDF file';

  @override
  String get pdfTooLargeError => 'PDF must be 30MB or smaller';

  @override
  String get pressToUploadAudio => 'Press to upload audio';

  @override
  String get uploading => 'Uploading...';

  @override
  String get supportedAudioFormats =>
      '(Supported formats: mp3, wav, m4a, ogg, flac)';

  @override
  String get audioUploaded => 'Audio uploaded';

  @override
  String get preview => 'Preview';

  @override
  String durationLabel(Object value) {
    return 'Duration: $value';
  }

  @override
  String get transcriptionTitle => 'Transcription';

  @override
  String get uploadAudioStatusIdle =>
      'Upload an audio file to transcribe it into notes.';

  @override
  String get audioSelectedReady =>
      'Audio file selected. Ready for transcription.';

  @override
  String get widgetTestAudioSelected => 'Widget test audio selected.';

  @override
  String get audioUploadFailed => 'Audio upload failed. Please try again.';

  @override
  String get downloadingSpeechModel => 'Downloading on-device speech model...';

  @override
  String get transcribingAudioOnDevice =>
      'Transcribing audio on this device...';

  @override
  String get transcriptionReady => 'Transcription ready.';

  @override
  String get transcribingAudio => 'Transcribing audio...';

  @override
  String get generateFromYoutube => 'Generate from YouTube';

  @override
  String get youtubeDescription =>
      'Paste a lecture, tutorial, or short video URL and generate a note-ready summary.';

  @override
  String get enterYoutubeUrl => 'Enter YouTube URL';

  @override
  String get pasteLink => 'Paste link';

  @override
  String get openYoutubeApp => 'Open YouTube App';

  @override
  String get validYoutubeUrlError => 'Please enter a valid YouTube URL';

  @override
  String get transcriptUnavailableForVideo =>
      'Transcript not available for this video.';

  @override
  String get videoAnalysisFailed => 'Video analysis failed. Please try again.';

  @override
  String get analyzingVideo => 'Analyzing video...';

  @override
  String get relativeJustNow => 'just now';

  @override
  String relativeMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String relativeHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String get relativeOneDayAgo => '1 day ago';

  @override
  String relativeDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String lastUpdated(Object date) {
    return 'Last updated: $date';
  }

  @override
  String get daysShortUnit => 'd';

  @override
  String get minutesShortUnit => 'm';

  @override
  String get notesUnit => 'notes';

  @override
  String get quizzesUnit => 'quizzes';

  @override
  String get cardsUnit => 'cards';

  @override
  String dayCountLabel(int count) {
    return '$count days';
  }

  @override
  String minuteCountLabel(int count) {
    return '$count min';
  }

  @override
  String characterCount(int count) {
    return '$count characters';
  }

  @override
  String get notNow => 'Not now';

  @override
  String get viewPremium => 'View Premium';

  @override
  String get recordTapMicToStart => 'Tap the mic to start recording';

  @override
  String get speechRecognitionUnavailableDevice =>
      'Speech recognition is unavailable on this device.';

  @override
  String get microphoneAccessInitFailed =>
      'Microphone access could not be initialized.';

  @override
  String get speechRecognitionUnavailable =>
      'Speech recognition is unavailable.';

  @override
  String get listening => 'Listening...';

  @override
  String get transcriptReadyToGenerate => 'Transcript ready to generate.';

  @override
  String get couldNotStartSpeechRecognition =>
      'Could not start speech recognition.';

  @override
  String get recording => 'Recording...';

  @override
  String get recordingStoppedNoSpeech =>
      'Recording stopped. No speech detected yet.';

  @override
  String get recordSpeechFirst =>
      'Record some speech first so we can transcribe it.';

  @override
  String get noteGenerationFailed =>
      'Note generation failed. Please try again.';

  @override
  String get liveTranscriptPlaceholder =>
      'Live transcript will appear here while you speak.';

  @override
  String get generateNote => 'Generate Note';

  @override
  String get widgetTestFallbackImageCaptured =>
      'Widget test fallback image captured.';

  @override
  String get widgetTestImageCaptured => 'Widget test image captured';

  @override
  String get imageCapturedNoOcr =>
      'Image captured. OCR could not detect text yet.';

  @override
  String get imageCapturedExtracted =>
      'Image captured and text extracted successfully.';

  @override
  String get noTextDetectedManualEntry =>
      'No text detected. You can type or paste text manually.';

  @override
  String get textExtractedFromImage => 'Text extracted from image.';

  @override
  String get imageCaptureFailed =>
      'Image capture or OCR failed. Please try again.';

  @override
  String get sampleTextPasted => 'Sample text pasted';

  @override
  String get captureOrEnterTextFirst => 'Capture an image or enter text first';

  @override
  String get scanning => 'Scanning...';

  @override
  String get captureImage => 'Capture Image';

  @override
  String get capturedImage => 'Captured image';

  @override
  String get pasteOrTypeTextHere => 'Paste or type text here...';

  @override
  String get pdfSelected => 'PDF selected';

  @override
  String get choosePdfFirst => 'Please choose a PDF first';

  @override
  String get choosePdf => 'Choose PDF';

  @override
  String get noPdfSelected => 'No PDF selected';

  @override
  String estimatedPages(int count) {
    return 'Estimated pages: $count';
  }

  @override
  String get masteryLockedIn => 'Locked in';

  @override
  String get masteryOnTrack => 'On track';

  @override
  String get masteryInProgress => 'In progress';

  @override
  String get masteryNeedsFocus => 'Needs focus';

  @override
  String topicOverdueCardsSlowingRetention(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cards are',
      one: 'card is',
    );
    return '$count overdue $_temp0 slowing retention.';
  }

  @override
  String topicMomentumUp(int points) {
    return 'Momentum is up $points pts over the last week.';
  }

  @override
  String topicMasterySlipped(int points) {
    return 'Mastery slipped $points pts this week.';
  }

  @override
  String topicCardsDueTodayKeepStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cards are',
      one: 'card is',
    );
    return '$count $_temp0 due today. Keep the streak moving.';
  }

  @override
  String topicQuizAndRecall(int quiz, int recall) {
    return 'Quiz avg $quiz% and recall $recall%.';
  }

  @override
  String topicQuizAverageRecent(int score) {
    return 'Quiz avg $score% across recent attempts.';
  }

  @override
  String topicRecallRateMastery(int recall, int mastery) {
    return 'Recall rate $recall% with $mastery% mastery.';
  }

  @override
  String get topicNewBuildFirstReview =>
      'New topic. Build the first review cycle.';

  @override
  String get insightStartHere => 'Start here';

  @override
  String get insightCreateFirstNote => 'Create your first note';

  @override
  String get insightUnlockAfterFirstSession =>
      'Insights unlock after the first study session.';

  @override
  String get insightBestDay => 'Best day';

  @override
  String get insightPeakTime => 'Peak time';

  @override
  String get insightStrongestTopic => 'Strongest topic';

  @override
  String get insightFocusNext => 'Focus next';

  @override
  String insightBestDayAverage(int minutes, Object day) {
    return 'Average $minutes min when you study on $day.';
  }

  @override
  String insightBestDayConsistent(Object day) {
    return 'You show up most consistently on $day.';
  }

  @override
  String insightPeakTimeMinutes(int minutes) {
    return '$minutes min logged in your strongest window.';
  }

  @override
  String get insightPeakTimeActions =>
      'Most of your study actions happen in this window.';

  @override
  String insightStrongestTopicNoOverdue(int mastery) {
    return '$mastery% mastery with no overdue cards.';
  }

  @override
  String insightStrongestTopicWithOverdue(int mastery, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cards remain',
      one: 'card remains',
    );
    return '$mastery% mastery, but $count overdue $_temp0.';
  }

  @override
  String get insightStayConsistent => 'Stay consistent';

  @override
  String get insightNoUrgentReviewPressure =>
      'No urgent review pressure right now.';

  @override
  String insightFocusOverdueBlocking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cards are',
      one: 'card is',
    );
    return '$count overdue $_temp0 blocking retention.';
  }

  @override
  String insightFocusDueAndMastery(int count, int mastery) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cards are',
      one: 'card is',
    );
    return '$count $_temp0 due and mastery is $mastery%.';
  }

  @override
  String get timeWindowMorning => 'Morning';

  @override
  String get timeWindowAfternoon => 'Afternoon';

  @override
  String get timeWindowEvening => 'Evening';

  @override
  String get timeWindowLateNight => 'Late night';

  @override
  String get badgeUnlocked => 'Unlocked';

  @override
  String badgeDaysToUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$count $_temp0 to unlock';
  }

  @override
  String badgeWeeksToUnlock(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'weeks',
      one: 'week',
    );
    return '$count $_temp0 to unlock';
  }

  @override
  String get badgeTitleStreak3 => '3-Day Flame';

  @override
  String get badgeRuleStreak3 => 'Reach a 3 day streak';

  @override
  String get badgeTitleStreak7 => '7-Day Flame';

  @override
  String get badgeRuleStreak7 => 'Reach a 7 day streak';

  @override
  String get badgeTitleStreak14 => '14-Day Flame';

  @override
  String get badgeRuleStreak14 => 'Reach a 14 day streak';

  @override
  String get badgeTitleStreak30 => '30-Day Flame';

  @override
  String get badgeRuleStreak30 => 'Reach a 30 day streak';

  @override
  String get badgeTitleStreak60 => '60-Day Flame';

  @override
  String get badgeRuleStreak60 => 'Reach a 60 day streak';

  @override
  String get badgeTitleStreak100 => '100-Day Flame';

  @override
  String get badgeRuleStreak100 => 'Reach a 100 day streak';

  @override
  String get badgeTitleWeekly1 => 'Weekly Winner';

  @override
  String get badgeRuleWeekly1 => 'Hit your weekly goal once';

  @override
  String get badgeTitleWeekly4 => 'Month Momentum';

  @override
  String get badgeRuleWeekly4 => 'Hit your weekly goal for 4 weeks';

  @override
  String get badgeTitleDaily7 => 'Daily 7';

  @override
  String get badgeRuleDaily7 => 'Hit daily goal 7 times';

  @override
  String get badgeTitleDaily30 => 'Daily 30';

  @override
  String get badgeRuleDaily30 => 'Hit daily goal 30 times';

  @override
  String get storeProductManagedByAdapty =>
      'Store product managed by Adapty placement';

  @override
  String get adaptyConfigurePurchasesMessage =>
      'Adapty is not configured. Pass ADAPTY_PUBLIC_SDK_KEY to enable purchases.';

  @override
  String get offerUnavailableMessage =>
      'This offer is not available in Adapty for the current app.';

  @override
  String get adaptyConfigureRestoreMessage =>
      'Adapty is not configured. Pass ADAPTY_PUBLIC_SDK_KEY to enable restore.';

  @override
  String get oneTimePurchase => 'One-time purchase';

  @override
  String renewsEvery(Object period) {
    return 'Renews every $period';
  }

  @override
  String freeTrialLabel(Object periods, Object period) {
    return 'Free trial: $periods $period';
  }

  @override
  String get freeTrialAvailable => 'Free trial available';

  @override
  String introOfferFrom(Object price) {
    return 'Intro offer from $price';
  }

  @override
  String get introOfferAvailable => 'Intro offer available';

  @override
  String get specialOfferAvailable => 'Special offer available';

  @override
  String get periodDay => 'day';

  @override
  String get periodWeek => 'week';

  @override
  String get periodMonth => 'month';

  @override
  String get periodYear => 'year';

  @override
  String get periodOther => 'period';

  @override
  String get currentPlan => 'Current Plan';

  @override
  String get billingStatus => 'Billing Status';

  @override
  String get selectedOffer => 'Selected offer';

  @override
  String get checkout => 'Checkout';

  @override
  String get storeSync => 'Store sync';

  @override
  String get product => 'Product';

  @override
  String get profileId => 'Profile ID';

  @override
  String get customerId => 'Customer ID';

  @override
  String get currentProductValue => 'Current Product Value';

  @override
  String get accountBenefitGeneration =>
      'Generate notes from text, PDF, image, audio, and YouTube sources';

  @override
  String get accountBenefitReview =>
      'Review with flashcards, quizzes, and a spaced repetition queue';

  @override
  String get accountBenefitProgress =>
      'Track study activity, streaks, and topic progress';

  @override
  String get accountBenefitOrganize =>
      'Organize notes into folders and edit them later';

  @override
  String get openPremiumPlans => 'Open Premium Plans';

  @override
  String get restorePurchasesCta => 'Restore Purchases';

  @override
  String get faqCreateNoteQuestion => 'How do I create a new note?';

  @override
  String get faqCreateNoteAnswer =>
      'Use the + button in the bottom dock and choose Create Notes.';

  @override
  String get faqRestoreQuestion => 'How can I restore purchases?';

  @override
  String get faqRestoreAnswer =>
      'Open Account Status and tap Restore Purchases to sync your plan.';

  @override
  String get faqChangeLanguageQuestion => 'Can I change app language?';

  @override
  String get faqChangeLanguageAnswer =>
      'Yes. Go to Profile > Settings > Change Language and save.';

  @override
  String get faqContactSupportQuestion => 'How do I contact support?';

  @override
  String get faqContactSupportAnswer =>
      'Use the Contact Support card below to send us an email.';

  @override
  String get contactSupport => 'Contact Support';

  @override
  String get sendEmail => 'Send Email';

  @override
  String get reportBug => 'Report a bug';

  @override
  String get bugDescriptionHint => 'Describe what happened...';

  @override
  String get bugReportDraftOpened => 'Bug report draft opened';

  @override
  String get submit => 'Submit';

  @override
  String get shareAppDescription =>
      'Learn faster with notes, quizzes, and AI powered learning tools.';

  @override
  String get linkCopied => 'Link copied';

  @override
  String get copyLink => 'Copy Link';

  @override
  String get share => 'Share';

  @override
  String get rateExperienceQuestion => 'How was your experience?';

  @override
  String get rateExperienceHelper =>
      'Your rating helps us improve and reach more students.';

  @override
  String get tapToRate => 'Tap to rate';

  @override
  String ratingSelected(int rating) {
    return '$rating / 5 selected';
  }

  @override
  String get rateOnStore => 'Rate on Store';

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String feedbackSubject(Object rating) {
    return 'Feynman AI Feedback ($rating)';
  }

  @override
  String get feedbackBody => 'I would like to share feedback about Feynman AI.';

  @override
  String get cannotBeUndone => 'This cannot be undone';

  @override
  String get deleteAccountWarning =>
      'Your notes, progress, and account data will be permanently removed.';

  @override
  String get delete => 'Delete';

  @override
  String get deletionRequestDraftOpened =>
      'Deletion request email draft opened';

  @override
  String get dangerZone => 'Danger Zone';

  @override
  String get deletingRemovesTitle =>
      'Deleting your account will permanently remove:';

  @override
  String get dangerItemNotes => 'All notes and created content';

  @override
  String get dangerItemProgress => 'Learning history and progress';

  @override
  String get dangerItemSubscription => 'Subscription and profile preferences';

  @override
  String get typeDeleteToContinue => 'Type DELETE to continue';

  @override
  String get appVersion => 'App Version';

  @override
  String get buildNumber => 'Build Number';

  @override
  String get releaseChannel => 'Release Channel';

  @override
  String get stable => 'Stable';

  @override
  String get changelogPreview => 'Changelog Preview';

  @override
  String get changelogLineOne => 'New profile settings experience';

  @override
  String get changelogLineTwo => 'Improved paywall transitions';

  @override
  String get changelogLineThree => 'Performance fixes and visual polish';

  @override
  String get noUpdatesAvailable => 'No updates available';

  @override
  String get checkForUpdates => 'Check for updates';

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
      'Swipe left or right to move. Use reveal to check the answer.';

  @override
  String get studyPrevious => 'Previous';

  @override
  String get studyNext => 'Next';

  @override
  String get studyShowAnswer => 'Show answer';

  @override
  String get studyHideAnswer => 'Hide answer';

  @override
  String get studyPromptLabel => 'Prompt';

  @override
  String get studyAnswerLabel => 'Answer';

  @override
  String get studyHintLabel => 'Hint';

  @override
  String get studySourceSnippetLabel => 'Source snippet';

  @override
  String get studyThinkFirst => 'Think first';

  @override
  String get studyRecallComplete => 'Recall complete';

  @override
  String get flashcardsLoadErrorTitle => 'Flashcards could not load';

  @override
  String get flashcardsEmptyTitle => 'No flashcards yet';

  @override
  String get flashcardsEmptyMessage =>
      'Create or enrich a note first, then come back to review it as cards.';

  @override
  String studyCardProgress(int current, int total) {
    return 'Card $current / $total';
  }

  @override
  String studyQuestionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# Questions',
      one: '# Question',
    );
    return '$_temp0';
  }

  @override
  String studyCorrectCount(int count) {
    return '$count Correct';
  }

  @override
  String get quizLoadErrorTitle => 'Quiz could not load';

  @override
  String get quizEmptyTitle => 'No quiz questions yet';

  @override
  String get quizEmptyMessage =>
      'Create or enrich a note first, then come back to review it as a quiz.';

  @override
  String get studyCurrentStatus => 'Current';

  @override
  String get studyCompletedStatus => 'Completed';

  @override
  String get studyUpNextStatus => 'Up next';

  @override
  String get studyCorrectStatus => 'Correct';

  @override
  String get studyReviewStatus => 'Review';

  @override
  String get studyContinue => 'Continue';

  @override
  String get studyFinish => 'Finish';

  @override
  String studyQuestionNumber(int number) {
    return 'Question $number';
  }

  @override
  String studyQuestionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String quizHeroSubtitle(int total, int correct) {
    return '$total questions ready, $correct correct so far.';
  }

  @override
  String quizCompletionSummary(int percentage, Object title) {
    return '$percentage% correct on $title';
  }

  @override
  String get quizCompletionFootnote =>
      'This score is based on locally generated quiz questions from your saved note.';
}
